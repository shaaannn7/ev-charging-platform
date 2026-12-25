// ImHex Pattern Language (.hexpat) — EV Platform Photo Upload Audit Pattern
// Use in ImHex (1.38.1+) to visually inspect JPEG/PNG/WebP evidence uploads
// before/after apps/api/src/community/exif-strip.ts strips EXIF/XMP/comment segments.
//
// Run: imhex <photo.{jpg,png,webp}>  (load this file in Pattern Editor)

#pragma author EV Platform Engineering
#pragma description Inspect JPEG APP1/COM, PNG eXIf/tEXt/iTXt, and WebP VP8X/EXIF/XMP chunks

import std.mem;

// --- PNG Chunk Layout (big-endian) ---
struct PngSignature {
    u8 magic[8];
};

struct PngChunk {
    be u32 length;
    char type[4];
    u8 data[length];
    be u32 crc;
};

// --- WebP RIFF Layout (little-endian) ---
struct WebpVp8xFlags {
    u8 reserved_a : 2;
    u8 icc_profile : 1;
    u8 alpha : 1;
    u8 exif_metadata : 1; // Bit 3 (0x08) — MUST be 0 after stripImageMetadata()
    u8 xmp_metadata : 1;  // Bit 2 (0x04) — MUST be 0 after stripImageMetadata()
    u8 animation : 1;
    u8 reserved_b : 1;
};

struct WebpChunk {
    char fourcc[4];
    le u32 size;
    u8 payload[size];
    if (size % 2 == 1) {
        u8 pad;
    }
};

struct WebpFile {
    char riff[4];
    le u32 file_size;
    char webp[4];
    WebpChunk chunks[while(!std::mem::eof())];
};

// --- JPEG Segment Layout (big-endian) ---
struct JpegSegment {
    u8 ff;
    u8 marker;
    if (marker != 0xD8 && marker != 0xD9 && marker != 0xDA && marker != 0x01 && !(marker >= 0xD0 && marker <= 0xD7)) {
        be u16 length;
        u8 data[length - 2];
    }
};

// Auto-dispatch by magic bytes
u8 m0 @ 0x00;
u8 m1 @ 0x01;
u8 m2 @ 0x02;

if (m0 == 0x89 && m1 == 0x50 && m2 == 0x4E) {
    PngSignature sig @ 0x00;
    PngChunk png_chunks[while(!std::mem::eof())] @ 0x08;
} else if (m0 == 0x52 && m1 == 0x49 && m2 == 0x46) {
    WebpFile webp @ 0x00;
} else if (m0 == 0xFF && m1 == 0xD8 && m2 == 0xFF) {
    JpegSegment soi @ 0x00;
    // Inspect APP1 (0xE1 EXIF/XMP), APP2-APP15 (0xE2-0xEF), COM (0xFE) before SOS (0xDA).
    JpegSegment seg1 @ 0x02;
}
