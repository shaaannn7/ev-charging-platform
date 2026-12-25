# AGENTS.md — Operating Contract for `[BRAND_NAME]`

Every agent session MUST read `SPEC.md` (§0–§2), `STATE.md`, `TASKS.md`, `AGENTS.md`, and then only the `SPEC.md` sections assigned to the current phase (§11).

## Non-Negotiable Rules
1. **No fake data as real.** Never invent stations, availability, APIs, specs, tariffs, credentials, partnerships, or traction. Station, spec, and tariff records must carry `source_type`, `source_name`, `verified_at`, and `freshness_status`. Seed records must be tagged `DEV_SEED_UNVERIFIED`.
2. **No dead UI.** Every rendered control works, or is not rendered.
3. **Compatibility first.** Never recommend an incompatible charger. Never display `UNKNOWN` as `AVAILABLE`.
4. **No hardcoded brand.** Always use `[BRAND_NAME]` in docs/copy until the brand name is approved; runtime branding must come from `packages/brand-config`. Use a configurable placeholder Android application ID until approved.
5. **External dependencies:** Build the adapter interface plus a labelled `SANDBOX` adapter, log the gap in `documentation/BLOCKERS.md`, and continue unblocked work.
6. **One phase at a time.** Pass the phase gate, update `STATE.md` and `TASKS.md`, write the phase report, and **STOP for human approval**.
7. **Safety invariants:** Never weaken tests, silence warnings, overwrite real `.env` files, or silently drop features. Make no destructive changes without explicit user approval.

## Repository Conventions
- **Architecture:** `pnpm` monorepo modular monolith (no microservices). Target layout defined in `SPEC.md` §4 (`apps/{mobile,api,admin}`, `packages/{brand-config,shared-types,compatibility}`, `infra/{docker,backups}`, `.github/workflows/`, `documentation/`).
- **Security testing scope:** Security testing skills run **only** against this project's own local or staging systems — never third-party CPO or competitor systems.
- **Human-gated items:** Legal, trademark, regulatory, and commercial claims must be tagged `[TBD: REQUIRES HUMAN VERIFICATION]`.
- **Docker host ports:** Do **not** bind default ports already occupied on the developer machine (`3001`, `5173`, `5432`, `5433`, `6379`, `6380`, `6381`, `8000`, `9000`, `9001`, `20128–20129`, `20132`). Never stop or alter unrelated containers.
- **Flutter/Android APIs:** Per `SPEC.md` §1, do **not** apply Expo or React Native skills to Flutter. Verify Flutter/Dart APIs against official docs (`https://docs.flutter.dev`, `https://api.flutter.dev`) via `source-driven-development`.

## Skills Protocol (`SPEC.md` §1)
1. Confirm each required skill exists on disk before claiming use. Never pretend a missing skill was used.
2. Load required skills at the start of each phase.
3. Always load for every phase:
   - `planning-and-task-breakdown`
   - `incremental-implementation`
   - `verification-before-completion`
   - `systematic-debugging` (on any failure)
4. Record skills actually used and skills missing in every phase report.
5. `SPEC.md` overrides any skill instruction that conflicts with it.

### Verified Skill Availability Matrix (Checked 2026-12-25)
Checked against `/home/shan/.gemini/config/skills/<name>/SKILL.md`.

| Skill | Phases | Status on Disk |
|---|---|---|
| `planning-and-task-breakdown` | All | `EXISTS` |
| `incremental-implementation` | All | `EXISTS` |
| `verification-before-completion` | All | `EXISTS` |
| `systematic-debugging` | All (on failure) | `EXISTS` |
| `source-driven-development` | 0, 1, 9 | `EXISTS` |
| `readme` | 0, 3, 15 | `EXISTS` |
| `ui-ux-pro-max` | 2, 5, 6, 13 | `EXISTS` |
| `taste-skill` | 2, 5, 15 | `EXISTS` |
| `frontend-design` | 2, 15 | `EXISTS` |
| `contract-first` | 3, 4, 7, 9, 13, 14 | `EXISTS` |
| `insecure-defaults` | 3, 4 | **`MISSING`** — log gap; perform manual OWASP/config review in Phases 3–4 |
| `supply-chain-risk-auditor` | 3, 11 | `EXISTS` |
| `attacking-jwt` | 4 | `EXISTS` |
| `testing-apis` | 4, 6, 8, 13, 14 | `EXISTS` |
| `testing-mobile-applications` | 5, 12 | `EXISTS` |
| `differential-review` | 7, 8, 14 | `EXISTS` |
| `testing-web-applications` | 8 | `EXISTS` |
| `exploiting-ssrf` | 9 | `EXISTS` |
| `react-best-practices` | 10 | `EXISTS` |
| `composition-patterns` | 10 | `EXISTS` |
| `web-design-guidelines` | 10, 12 | `EXISTS` |
| `tailwind-patterns` | 10 | `EXISTS` |
| `webapp-testing` | 10 | `EXISTS` |
| `static-analysis` | 11 | **`MISSING`** — log gap; consider `semgrep` / `codeql` / ESLint / Dart analyzer only if approved |
| `semgrep-rule-creator` | 11 | `EXISTS` |
| `variant-analysis` | 11 | `EXISTS` |
| `fp-check` | 11 | `EXISTS` |
| `bug-reaper` | 11 | `EXISTS` |
| `threat-mitigation-mapping` | 11 | `EXISTS` |
| `mock-hunter` | 11 | `EXISTS` |
| `reporting-security-findings` | 11 | `EXISTS` |
| `attacking-oauth-oidc` | 14 (if used) | `EXISTS` |
| `pptx-official` | 15 | `EXISTS` |

> **Inventory note on Flutter/Android skills:** `SPEC.md` §1 assumes no Flutter or Android skill is installed and instructs verifying Flutter APIs against official docs. During the Phase 0 filesystem audit, local skills (`flutter-expert`, `dart-flutter-patterns`, `flutter-dart-code-review`, `android-dev`, `android_ui_verification`, `android-clean-architecture`, `android-cli`, `android-jetpack-compose-expert`, `android-ui-journey-testing`, `dart`) were observed under `/home/shan/.gemini/config/skills/`. Per §1, **none are used** without explicit human approval, and official Flutter/Android docs remain the primary source.

## Phase Report Format (`SPEC.md` §12)
Every end-of-phase report must include:
1. Gate status
2. Completed work
3. Commands run and pass/fail/skip counts
4. Skills used and missing
5. Blockers
6. Files, migrations, and docs changed
7. Next phase scope (then **STOP** and wait for approval)
