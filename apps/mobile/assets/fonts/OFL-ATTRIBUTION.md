# Bundled Font Attribution (SIL Open Font License 1.1)

The font files in this directory are bundled locally so the app renders
Latin (`Manrope`, legacy `Noto Sans`) and Devanagari (`Noto Sans Devanagari`) text deterministically
offline without runtime Google Fonts network calls.

- **Manrope (UI V2 primary font):**
  - Source: Official Google Fonts `ofl/manrope/Manrope[wght].ttf` (`google/fonts` `main`), instantiated into static TTF weights via `fontTools.varLib.instancer` to preserve full glyph coverage (678 glyphs, including `₹` and `×`).
  - Files bundled:
    - `Manrope-Regular.ttf` (400)
    - `Manrope-Medium.ttf` (500)
    - `Manrope-SemiBold.ttf` (600)
    - `Manrope-Bold.ttf` (700)
  - License: SIL Open Font License 1.1 (`Manrope-OFL.txt`), Copyright 2018–2019 The Manrope Project Authors.

- **Noto Sans & Noto Sans Devanagari (fallback / legacy):**
  - Source on build host: `/usr/share/fonts/truetype/noto/`
  - Files bundled:
    - `NotoSans-Regular.ttf` (400)
    - `NotoSans-Medium.ttf` (500)
    - `NotoSans-SemiBold.ttf` (600)
    - `NotoSans-Bold.ttf` (700)
    - `NotoSansDevanagari-Regular.ttf` (400)
    - `NotoSansDevanagari-Medium.ttf` (500)
    - `NotoSansDevanagari-SemiBold.ttf` (600)
    - `NotoSansDevanagari-Bold.ttf` (700)
  - License: SIL Open Font License 1.1 (OFL-1.1), Copyright Google LLC / Noto Project Authors.
- **Note:** Confirm the full OFL-1.1 license text (`OFL.txt`) is shipped in the app's third-party licenses screen / `NOTICE` file before public store release (`[TBD: REQUIRES HUMAN VERIFICATION]`).
