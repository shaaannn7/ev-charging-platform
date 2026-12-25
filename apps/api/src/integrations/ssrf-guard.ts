import net from 'node:net';

/**
 * Outbound SSRF protection guard for CPO / OCPI HTTP requests (SPEC.md §9).
 * - Only allows https:, or http: when hostname is explicitly allowlisted (e.g., local sandbox).
 * - Rejects userinfo (@) URL parser confusion.
 * - Unconditionally blocks cloud metadata endpoints across IPv4, hex-normalized IPv4-mapped IPv6,
 *   and known metadata hostnames (even if mistakenly allowlisted).
 * - Expands IPv6 to full 8x16-bit hextets so ::ffff:7f00:1, ::ffff:a9fe:a9fe, fe80::/10,
 *   NAT64 (64:ff9b::/96), 6to4 (2002::/16), and Teredo (2001::/32) cannot bypass checks.
 * - Always pair with fetch(..., { redirect: 'error' }) so 302 chains cannot bypass checks.
 */
export function assertSafeOutboundUrl(rawUrl: string, allowlistHosts: string[]): URL {
  let url: URL;
  try {
    url = new URL(rawUrl);
  } catch {
    throw new Error('SSRF_BLOCKED: Invalid URL.');
  }

  if (url.username || url.password) {
    throw new Error('SSRF_BLOCKED: Embedded URL credentials forbidden.');
  }
  const host = url.hostname.toLowerCase().replace(/^\[|\]$/g, '');
  const allowSet = new Set(allowlistHosts.map((h) => h.trim().toLowerCase()).filter(Boolean));
  const isExplicitlyAllowed = allowSet.has(host);

  if (url.protocol !== 'https:' && !(url.protocol === 'http:' && isExplicitlyAllowed)) {
    throw new Error(`SSRF_BLOCKED: Disallowed scheme ${url.protocol}.`);
  }

  // Always block cloud metadata unconditionally even if misconfigured in allowlist.
  if (
    host === '169.254.169.254' ||
    host === 'metadata.google.internal' ||
    host === 'metadata.goog' ||
    isMetadataIpv6(host)
  ) {
    throw new Error('SSRF_BLOCKED: Cloud metadata endpoint blocked.');
  }

  if (!isExplicitlyAllowed) {
    if (host === 'localhost' || host.endsWith('.localhost') || host.endsWith('.internal')) {
      throw new Error('SSRF_BLOCKED: Internal/local hostname not in allowlist.');
    }
    const ipType = net.isIP(host);
    if (ipType === 4 && isPrivateOrSpecialIpv4(host)) {
      throw new Error(`SSRF_BLOCKED: Private/reserved IPv4 ${host}.`);
    }
    if (ipType === 6 && isPrivateOrSpecialIpv6(host)) {
      throw new Error(`SSRF_BLOCKED: Private/reserved IPv6 ${host}.`);
    }
    // Block non-dotted numeric/hex/octal IPv4 tricks (e.g. 2852039166, 0xA9FEA9FE)
    if (/^(0x[0-9a-f]+|\d+)$/i.test(host)) {
      throw new Error('SSRF_BLOCKED: Alternate numeric host encoding blocked.');
    }
  }

  return url;
}

function isMetadataIpv6(host: string): boolean {
  if (net.isIP(host) !== 6) return false;
  const embedded = extractEmbeddedIpv4(host);
  return embedded === '169.254.169.254';
}

function isPrivateOrSpecialIpv4(ip: string): boolean {
  const parts = ip.split('.').map(Number);
  if (parts.length !== 4 || parts.some((n) => Number.isNaN(n) || n < 0 || n > 255)) return true;
  const [a, b, c] = parts as [number, number, number, number];
  return (
    a === 0 ||
    a === 10 ||
    a === 127 ||
    (a === 169 && b === 254) ||
    (a === 172 && b >= 16 && b <= 31) ||
    (a === 192 && b === 168) ||
    (a === 192 && b === 0 && c === 0) ||
    (a === 100 && b >= 64 && b <= 127) ||
    (a === 198 && (b === 18 || b === 19)) ||
    a >= 224
  );
}

function expandIpv6(ip: string): number[] | null {
  const zoneStripped = ip.split('%')[0]!.toLowerCase();
  const hasDottedTail = zoneStripped.includes('.');
  let working = zoneStripped;
  let tailWords: number[] = [];

  if (hasDottedTail) {
    const lastColon = working.lastIndexOf(':');
    if (lastColon === -1) return null;
    const v4 = working.slice(lastColon + 1).split('.').map(Number);
    if (v4.length !== 4 || v4.some((n) => Number.isNaN(n) || n < 0 || n > 255)) return null;
    tailWords = [((v4[0]! << 8) | v4[1]!), ((v4[2]! << 8) | v4[3]!)];
    working = working.slice(0, lastColon);
  }

  const sides = working.split('::');
  if (sides.length > 2) return null;
  const left = sides[0] ? sides[0].split(':').filter(Boolean) : [];
  const right = sides.length === 2 && sides[1] ? sides[1].split(':').filter(Boolean) : [];
  const missing = 8 - left.length - right.length - tailWords.length;
  if (sides.length === 1 ? missing !== 0 : missing < 0) return null;

  const hexParts = [...left, ...Array(missing).fill('0'), ...right];
  const words = hexParts.map((h) => Number.parseInt(h, 16));
  if (words.some((w) => Number.isNaN(w) || w < 0 || w > 0xffff)) return null;
  return [...words, ...tailWords];
}

function wordsToIpv4(wHigh: number, wLow: number): string {
  return `${(wHigh >> 8) & 0xff}.${wHigh & 0xff}.${(wLow >> 8) & 0xff}.${wLow & 0xff}`;
}

function extractEmbeddedIpv4(ip: string): string | null {
  const w = expandIpv6(ip);
  if (!w || w.length !== 8) return null;
  const [w0, w1, w2, w3, w4, w5, w6, w7] = w as [
    number, number, number, number, number, number, number, number,
  ];
  // ::ffff:0:0/96 (IPv4-mapped) or ::/96 (IPv4-compatible)
  if (w0 === 0 && w1 === 0 && w2 === 0 && w3 === 0 && w4 === 0 && (w5 === 0xffff || w5 === 0)) {
    return wordsToIpv4(w6, w7);
  }
  // 64:ff9b::/96 (NAT64 well-known prefix)
  if (w0 === 0x0064 && w1 === 0xff9b && w2 === 0 && w3 === 0 && w4 === 0 && w5 === 0) {
    return wordsToIpv4(w6, w7);
  }
  // 64:ff9b:1::/48 (NAT64 local-use prefix)
  if (w0 === 0x0064 && w1 === 0xff9b && w2 === 0x0001) {
    return wordsToIpv4(w6, w7);
  }
  // 2002::/16 (6to4 embeds IPv4 in bits 16..47)
  if (w0 === 0x2002) {
    return wordsToIpv4(w1, w2);
  }
  return null;
}

function isPrivateOrSpecialIpv6(ip: string): boolean {
  const w = expandIpv6(ip);
  if (!w || w.length !== 8) return true;
  const [w0, w1, w2, w3, w4, w5, w6, w7] = w as [
    number, number, number, number, number, number, number, number,
  ];

  // Unspecified :: or loopback ::1
  if (w0 === 0 && w1 === 0 && w2 === 0 && w3 === 0 && w4 === 0 && w5 === 0 && w6 === 0 && w7 <= 1) {
    return true;
  }
  // Unique local fc00::/7
  if ((w0 & 0xfe00) === 0xfc00) return true;
  // Link-local fe80::/10 (fe80..febf)
  if ((w0 & 0xffc0) === 0xfe80) return true;
  // Multicast ff00::/8
  if ((w0 & 0xff00) === 0xff00) return true;
  // Teredo 2001:0000::/32
  if (w0 === 0x2001 && w1 === 0x0000) return true;
  // Documentation 2001:0db8::/32
  if (w0 === 0x2001 && w1 === 0x0db8) return true;

  const embeddedV4 = extractEmbeddedIpv4(ip);
  if (embeddedV4 !== null) {
    return isPrivateOrSpecialIpv4(embeddedV4);
  }
  return false;
}
