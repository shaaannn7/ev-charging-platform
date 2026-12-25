export type AllowedImageMime = 'image/jpeg' | 'image/png' | 'image/webp';

export const MAX_EVIDENCE_BYTES = 5 * 1024 * 1024; // 5 MiB

/**
 * Detects real image type from magic bytes (never trusts client Content-Type header alone).
 */
export function detectImageMime(buf: Buffer): AllowedImageMime | null {
  if (buf.length < 12) return null;
  // JPEG: FF D8 FF
  if (buf[0] === 0xff && buf[1] === 0xd8 && buf[2] === 0xff) return 'image/jpeg';
  // PNG: 89 50 4E 47 0D 0A 1A 0A
  if (
    buf[0] === 0x89 && buf[1] === 0x50 && buf[2] === 0x4e && buf[3] === 0x47 &&
    buf[4] === 0x0d && buf[5] === 0x0a && buf[6] === 0x1a && buf[7] === 0x0a
  ) {
    return 'image/png';
  }
  // WebP: RIFF....WEBP
  if (buf.subarray(0, 4).toString('ascii') === 'RIFF' && buf.subarray(8, 12).toString('ascii') === 'WEBP') {
    return 'image/webp';
  }
  return null;
}

/**
 * Strips EXIF / XMP / comment metadata segments losslessly from JPEG, PNG, and WebP buffers
 * so GPS coordinates, device identifiers, and post-EOF polyglot trailers are never persisted.
 * Validated against ImHex binary layout patterns (infra/security/ev_photo_upload.hexpat).
 */
export function stripImageMetadata(buf: Buffer): { mime: AllowedImageMime; cleaned: Buffer } {
  if (buf.length === 0 || buf.length > MAX_EVIDENCE_BYTES) {
    throw new Error('INVALID_EVIDENCE_SIZE');
  }
  const mime = detectImageMime(buf);
  if (!mime) throw new Error('UNSUPPORTED_IMAGE_TYPE');

  if (mime === 'image/jpeg') return { mime, cleaned: stripJpeg(buf) };
  if (mime === 'image/png') return { mime, cleaned: stripPng(buf) };
  return { mime, cleaned: stripWebp(buf) };
}

function stripJpeg(buf: Buffer): Buffer {
  const chunks: Buffer[] = [buf.subarray(0, 2)]; // SOI FF D8
  let i = 2;
  while (i + 1 < buf.length) {
    if (buf[i] !== 0xff) break;
    while (i < buf.length && buf[i] === 0xff) i++;
    if (i >= buf.length) break;
    const marker = buf[i]!;
    i++;
    // SOS (Start of Scan): copy entropy-coded scan up through the real EOI (FF D9),
    // dropping any appended trailing bytes after EOI (polyglot/metadata trailer defense).
    if (marker === 0xda) {
      const eoiOffset = findJpegEoi(buf, i);
      chunks.push(
        Buffer.from([0xff, marker]),
        eoiOffset >= 0 ? buf.subarray(i, eoiOffset + 2) : buf.subarray(i),
      );
      break;
    }
    if (marker === 0xd9) {
      chunks.push(Buffer.from([0xff, marker]));
      break;
    }
    // Standalone markers without length field (TEM, RST0..RST7)
    if (marker === 0x01 || (marker >= 0xd0 && marker <= 0xd7)) {
      chunks.push(Buffer.from([0xff, marker]));
      continue;
    }
    if (i + 1 >= buf.length) break;
    const segLen = buf.readUInt16BE(i);
    if (segLen < 2 || i + segLen > buf.length) throw new Error('CORRUPT_JPEG_SEGMENT');
    // Drop APP1 (EXIF/XMP), APP2-APP15 (ICC/IPTC/etc.), COM (0xFE)
    const shouldDrop = (marker >= 0xe1 && marker <= 0xef) || marker === 0xfe;
    if (!shouldDrop) {
      chunks.push(Buffer.from([0xff, marker]), buf.subarray(i, i + segLen));
    }
    i += segLen;
  }
  return Buffer.concat(chunks);
}

/** Finds the last non-stuffed EOI marker (FF D9) after SOS to truncate trailing payloads. */
function findJpegEoi(buf: Buffer, start: number): number {
  for (let i = start; i + 1 < buf.length; i++) {
    if (buf[i] === 0xff && buf[i + 1] === 0xd9) {
      return i;
    }
  }
  return -1;
}

function stripPng(buf: Buffer): Buffer {
  const out: Buffer[] = [buf.subarray(0, 8)];
  const dropTypes = new Set(['exif', 'text', 'itxt', 'ztxt', 'time']);
  let i = 8;
  let sawIhdr = false;
  let sawIend = false;
  while (i + 8 <= buf.length) {
    const len = buf.readUInt32BE(i);
    const type = buf.subarray(i + 4, i + 8).toString('ascii');
    const total = 12 + len;
    if (len > MAX_EVIDENCE_BYTES || i + total > buf.length) throw new Error('CORRUPT_PNG_CHUNK');
    if (!sawIhdr && type !== 'IHDR') throw new Error('CORRUPT_PNG_CHUNK');
    if (type === 'IHDR') sawIhdr = true;
    if (!dropTypes.has(type.toLowerCase())) {
      out.push(buf.subarray(i, i + total));
    }
    i += total;
    if (type === 'IEND') {
      sawIend = true;
      break;
    }
  }
  if (!sawIhdr || !sawIend) throw new Error('CORRUPT_PNG_CHUNK');
  return Buffer.concat(out);
}

function stripWebp(buf: Buffer): Buffer {
  const riffPayloadLen = buf.readUInt32LE(4);
  // Enforce bounded RIFF payload so appended bytes past declared container end are dropped.
  const limit = Math.min(buf.length, 8 + riffPayloadLen);
  if (limit < 12) throw new Error('CORRUPT_WEBP_CHUNK');

  const bodyChunks: Buffer[] = [];
  let i = 12;
  while (i + 8 <= limit) {
    const fourcc = buf.subarray(i, i + 4).toString('ascii');
    const len = buf.readUInt32LE(i + 4);
    const paddedLen = len + (len % 2);
    const end = i + 8 + paddedLen;
    if (len > MAX_EVIDENCE_BYTES || end > limit) throw new Error('CORRUPT_WEBP_CHUNK');

    const upper = fourcc.toUpperCase();
    if (upper === 'EXIF' || upper === 'XMP ') {
      i = end;
      continue;
    }

    // Clear EXIF (bit 3 = 0x08) and XMP (bit 2 = 0x04) flags in VP8X extended header
    // so stripped WebP files remain structurally valid.
    if (fourcc === 'VP8X' && len >= 1) {
      const vp8x = Buffer.from(buf.subarray(i, end));
      vp8x[8] = vp8x[8]! & ~0x0c;
      bodyChunks.push(vp8x);
    } else {
      bodyChunks.push(buf.subarray(i, end));
    }
    i = end;
  }

  const body = Buffer.concat(bodyChunks);
  const hdr = Buffer.alloc(12);
  hdr.write('RIFF', 0, 'ascii');
  hdr.writeUInt32LE(body.length + 4, 4);
  hdr.write('WEBP', 8, 'ascii');
  return Buffer.concat([hdr, body]);
}
