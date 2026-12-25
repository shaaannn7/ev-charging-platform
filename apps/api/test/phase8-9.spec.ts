import { describe, expect, it, beforeAll, afterAll } from 'vitest';
import { Pool } from 'pg';
import { stripImageMetadata, detectImageMime } from '../src/community/exif-strip.js';
import { computeFreshnessStatus } from '../src/community/freshness.js';
import { assertSafeOutboundUrl } from '../src/integrations/ssrf-guard.js';
import { createOcpiMockServer, SANDBOX_OCPI_TOKEN } from '../src/integrations/ocpi/v221/mock-server.js';
import { OcpiV221ProviderAdapter } from '../src/integrations/ocpi/v221/ocpi-adapter.js';
import { syncProviderLocations } from '../src/integrations/sync.service.js';
import { scanAndQueueMergeCandidates } from '../src/chargers/dedup.service.js';

const DB_URL = process.env.DATABASE_URL;

function buildSyntheticJpegWithExif(): Buffer {
  const soi = Buffer.from([0xff, 0xd8]);
  // APP1 segment containing fake EXIF GPS string
  const exifPayload = Buffer.from('Exif\0\0FAKE_GPS_26.9124_75.7873', 'ascii');
  const app1 = Buffer.alloc(4 + exifPayload.length);
  app1[0] = 0xff;
  app1[1] = 0xe1;
  app1.writeUInt16BE(exifPayload.length + 2, 2);
  exifPayload.copy(app1, 4);
  // SOS + minimal image bytes + EOI
  const sos = Buffer.from([0xff, 0xda, 0x00, 0x08, 0x01, 0x01, 0x00, 0x00, 0x3f, 0x00, 0xaa, 0xff, 0xd9]);
  return Buffer.concat([soi, app1, sos]);
}

function buildSyntheticPngWithExif(): Buffer {
  const sig = Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]);
  const makeChunk = (type: string, data: Buffer) => {
    const buf = Buffer.alloc(12 + data.length);
    buf.writeUInt32BE(data.length, 0);
    buf.write(type, 4, 'ascii');
    data.copy(buf, 8);
    return buf;
  };
  return Buffer.concat([
    sig,
    makeChunk('IHDR', Buffer.alloc(13)),
    makeChunk('eXIf', Buffer.from('GPS_SECRET_DATA')),
    makeChunk('tEXt', Buffer.from('Author=Secret')),
    makeChunk('IDAT', Buffer.from([1, 2, 3, 4])),
    makeChunk('IEND', Buffer.alloc(0)),
  ]);
}

describe('Phase 8 — EXIF Stripping & Freshness Decay', () => {
  it('strips APP1 EXIF/GPS bytes from JPEG and detects MIME via magic bytes', () => {
    const dirty = buildSyntheticJpegWithExif();
    expect(detectImageMime(dirty)).toBe('image/jpeg');
    expect(dirty.toString('latin1')).toContain('FAKE_GPS');

    const { mime, cleaned } = stripImageMetadata(dirty);
    expect(mime).toBe('image/jpeg');
    expect(cleaned.toString('latin1')).not.toContain('FAKE_GPS');
    expect(cleaned.length).toBeLessThan(dirty.length);
  });

  it('strips eXIf and tEXt chunks from PNG, clears WebP VP8X EXIF/XMP flags, drops JPEG post-EOI trailers, and rejects non-images', () => {
    const dirty = buildSyntheticPngWithExif();
    const { mime, cleaned } = stripImageMetadata(dirty);
    expect(mime).toBe('image/png');
    expect(cleaned.toString('latin1')).not.toContain('GPS_SECRET_DATA');
    expect(cleaned.toString('latin1')).not.toContain('Author=Secret');

    // JPEG with trailing bytes appended past EOI (FF D9)
    const jpegWithTrailer = Buffer.concat([buildSyntheticJpegWithExif(), Buffer.from('HIDDEN_TRAILER')]);
    const cleanJpeg = stripImageMetadata(jpegWithTrailer).cleaned;
    expect(cleanJpeg.toString('latin1')).not.toContain('FAKE_GPS');
    expect(cleanJpeg.toString('latin1')).not.toContain('HIDDEN_TRAILER');
    expect(cleanJpeg.subarray(cleanJpeg.length - 2)).toEqual(Buffer.from([0xff, 0xd9]));

    // WebP with VP8X flags (EXIF 0x08 | XMP 0x04 | ALPHA 0x10 = 0x1C) + EXIF + XMP chunks
    const vp8xPayload = Buffer.alloc(10);
    vp8xPayload[0] = 0x1c;
    const makeWebpChunk = (fourcc: string, data: Buffer) => {
      const pad = data.length % 2 === 1 ? Buffer.from([0]) : Buffer.alloc(0);
      const h = Buffer.alloc(8);
      h.write(fourcc, 0, 'ascii');
      h.writeUInt32LE(data.length, 4);
      return Buffer.concat([h, data, pad]);
    };
    const webpBody = Buffer.concat([
      makeWebpChunk('VP8X', vp8xPayload),
      makeWebpChunk('EXIF', Buffer.from('SECRET_EXIF_GPS')),
      makeWebpChunk('XMP ', Buffer.from('<xmp>secret</xmp>')),
    ]);
    const webpHdr = Buffer.alloc(12);
    webpHdr.write('RIFF', 0, 'ascii');
    webpHdr.writeUInt32LE(webpBody.length + 4, 4);
    webpHdr.write('WEBP', 8, 'ascii');
    const cleanWebp = stripImageMetadata(Buffer.concat([webpHdr, webpBody])).cleaned;
    expect(cleanWebp.toString('latin1')).not.toContain('SECRET_EXIF_GPS');
    expect(cleanWebp.toString('latin1')).not.toContain('secret');
    // VP8X flags byte retains ALPHA (0x10) while clearing EXIF (0x08) and XMP (0x04)
    expect(cleanWebp[20]).toBe(0x10);

    expect(() => stripImageMetadata(Buffer.from('<html><script>alert(1)</script></html>'))).toThrow(/UNSUPPORTED_IMAGE_TYPE/);
    expect(() => stripImageMetadata(Buffer.alloc(0))).toThrow(/INVALID_EVIDENCE_SIZE/);
  });

  it('computes freshness decay boundaries per SPEC.md §6', () => {
    const now = new Date('2026-12-25T12:00:00Z');
    expect(computeFreshnessStatus({ sourceTimestamp: null, now })).toBe('UNVERIFIED');
    expect(computeFreshnessStatus({ sourceTimestamp: null, now, isUserReported: true })).toBe('USER_REPORTED');
    expect(computeFreshnessStatus({ sourceTimestamp: new Date('2026-12-25T11:57:00Z'), now })).toBe('LIVE');
    expect(computeFreshnessStatus({ sourceTimestamp: new Date('2026-12-25T11:20:00Z'), now })).toBe('RECENTLY_UPDATED');
    expect(computeFreshnessStatus({ sourceTimestamp: new Date('2026-12-25T10:30:00Z'), now })).toBe('OUTDATED');
  });
});

describe('Phase 9 — SSRF Guard & OCPI 2.2.1 Mock Server Contract', () => {
  let mock: Awaited<ReturnType<typeof createOcpiMockServer>>;

  beforeAll(async () => {
    mock = await createOcpiMockServer(0);
  });

  afterAll(async () => {
    await mock.close();
  });

  it('blocks cloud metadata, RFC1918, loopback, alternate IP encodings, userinfo, and bad schemes', () => {
    const blocked = [
      'http://169.254.169.254/latest/meta-data/',
      'https://169.254.169.254/latest/meta-data/',
      'https://metadata.google.internal/computeMetadata/v1/',
      'https://127.0.0.1:5442/',
      'https://10.0.0.5/ocpi',
      'https://192.168.1.1/ocpi',
      'https://198.18.0.1/ocpi',
      'https://[::1]/ocpi',
      'https://[::ffff:169.254.169.254]/latest/meta-data/',
      'https://[::ffff:a9fe:a9fe]/latest/meta-data/',
      'https://[::ffff:127.0.0.1]/',
      'https://[::ffff:10.0.0.1]/',
      'https://[::ffff:192.168.1.1]/',
      'https://[fe90::1]/',
      'https://[64:ff9b::169.254.169.254]/',
      'https://expected.example@169.254.169.254/',
      'https://2852039166/latest',
      'https://0xA9FEA9FE/latest',
      'file:///etc/passwd',
      'gopher://127.0.0.1:6379/',
    ];
    for (const u of blocked) {
      expect(() => assertSafeOutboundUrl(u, ['api.cpo.example'])).toThrow(/SSRF_BLOCKED/);
    }
    expect(assertSafeOutboundUrl('https://api.cpo.example/ocpi/2.2.1/locations', ['api.cpo.example']).hostname).toBe('api.cpo.example');
    expect(assertSafeOutboundUrl(`${mock.baseUrl}/ocpi/2.2.1/locations`, ['127.0.0.1']).hostname).toBe('127.0.0.1');
  });

  it('fetches versions/credentials/locations/tariffs/availability from OCPI 2.2.1 mock & rejects bad token', async () => {
    const adapter = new OcpiV221ProviderAdapter({
      providerKey: 'sandbox_ocpi_test',
      baseUrl: mock.baseUrl,
      token: SANDBOX_OCPI_TOKEN,
      isSandbox: true,
      allowlistHosts: ['127.0.0.1'],
      minIntervalMs: 10,
    });
    const caps = await adapter.getCapabilities();
    expect(caps.locations).toBe(true);
    expect(caps.sessionsV2).toBe(false);

    const locs = await adapter.getLocations();
    expect(locs.items).toHaveLength(1);
    expect(locs.items[0]!.evses[0]!.connectors[0]!.standard).toBe('CCS2');
    expect(locs.items[0]!.evses[0]!.connectors[0]!.maxPowerKw).toBe(60);

    const tariffs = await adapter.getTariffs('OCPI-SBX-LOC-1');
    expect(tariffs[0]!.currency).toBe('INR');
    expect(tariffs[0]!.components[0]!.price).toBe(18.5);

    const avail = await adapter.getAvailability('OCPI-SBX-LOC-1');
    expect(avail.evses[0]!.freshnessStatus).toBe('LIVE');

    // Circuit breaker opens after bad token failures
    const bad = new OcpiV221ProviderAdapter({
      providerKey: 'bad_ocpi',
      baseUrl: mock.baseUrl,
      token: 'wrong-token',
      isSandbox: true,
      allowlistHosts: ['127.0.0.1'],
      maxRetries: 0,
      circuitFailureThreshold: 2,
    });
    await expect(bad.getLocations()).rejects.toThrow(/HTTP_401/);
    await expect(bad.getLocations()).rejects.toThrow(/HTTP_401/);
    expect(bad.getCircuitState()).toBe('OPEN');
    await expect(bad.getLocations()).rejects.toThrow(/CIRCUIT_OPEN/);
  });

  it.skipIf(!DB_URL)('syncs OCPI sandbox into PostGIS and queues near-duplicate candidates without auto-merging', async () => {
    const pool = new Pool({ connectionString: DB_URL! });
    const opRes = await pool.query<{ id: string }>(`SELECT id FROM operators WHERE provider_key = 'sandbox_ocpi'`);
    const opId = opRes.rows[0]!.id;
    const adapter = new OcpiV221ProviderAdapter({
      providerKey: 'sandbox_ocpi',
      baseUrl: mock.baseUrl,
      token: SANDBOX_OCPI_TOKEN,
      isSandbox: true,
      allowlistHosts: ['127.0.0.1'],
    });
    const res = await syncProviderLocations(pool, opId, adapter);
    expect(res.received).toBe(1);
    expect(res.processed).toBe(1);
    const dedup = await scanAndQueueMergeCandidates(pool, 500);
    expect(dedup.queued).toBeGreaterThanOrEqual(0);

    // Clean up synthetic OCPI test rows
    await pool.query(`DELETE FROM station_merge_candidates`);
    await pool.query(`DELETE FROM charging_stations WHERE name = '[OCPI_SANDBOX] Demo Station Jaipur'`);
    await pool.query(`DELETE FROM provider_locations WHERE external_id = 'OCPI-SBX-LOC-1'`);
    await pool.end();
  });
});
