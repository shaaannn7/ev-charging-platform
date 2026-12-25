# ADR-0001: Modular Monolith Stack, Node LTS Target, and ORM Selection

- **Date:** 2026-12-25
- **Status:** `PROPOSED` (awaiting human confirmation before Phase 3/4)
- **Deciders:** Founding engineering / human reviewer
- **Related Spec:** `SPEC.md` §4, §5

## Context
`SPEC.md` §4 locks the overall architecture (`pnpm` monorepo, modular monolith, Flutter mobile, NestJS REST `/api/v1` API, PostgreSQL 16 + PostGIS, Redis + BullMQ, Next.js Admin, S3-compatible storage) and requires choosing **one** database layer: **Drizzle ORM or TypeORM** with reversible SQL migrations.

Phase 0 also surfaced two concrete environment details:
1. Active nvm Node is `v24.22.3` (Maintenance LTS, EOL 2028-04-30), while Node `26` is Active LTS (EOL 2029-04-30) as of Dec 2026.
2. 12 running unrelated Docker containers occupy default host ports (`5432`, `5433`, `6379–6381`, `8000`, `9000–9001`, `5173`, `3001`).

## Options Considered: Drizzle ORM vs TypeORM

| Criterion | Drizzle ORM + `drizzle-kit` (SQL migrations) | TypeORM + SQL migrations |
|---|---|---|
| **PostGIS (`GEOGRAPHY(Point,4326)`, GiST)** | First-class SQL builder (`sql` template tag) + custom SQL migrations (`CREATE EXTENSION postgis`, GiST, checks) with explicit schema typing ([docs](https://orm.drizzle.team/docs/guides/postgis-geometry-point)) | Supported via raw column types / `spatialFeatureType`, though decorator/CLI diffs can fight custom PostGIS constraints and checks |
| **Reversible SQL Migrations** | Plain versioned SQL files (explicit up/down scripts paired cleanly with `node-pg-migrate` or custom runner — verify exact down-migration support at Phase 4, as `drizzle-kit` focuses on forward SQL) | Built-in `up()` / `down()` class migrations wrapping SQL |
| **Type Safety & Bundle/Perf** | Lightweight, explicit SQL-like queries, zero hidden lazy-loading, strong TS inference | Familiar NestJS `@nestjs/typeorm` integration, heavier runtime, active-record/entity traps |
| **Risk** | Verify `GEOGRAPHY` (vs `geometry`) custom type + paired reversible down-migration workflow in Phase 4 | Risk of accidentally relying on `synchronize: true` or decorator magic drifting from PostGIS SQL checks |

## Proposed Decision (Pending Approval)
1. **ORM Candidate:** **Drizzle ORM** with explicit versioned **up/down SQL migrations** (verified against official docs for `GEOGRAPHY(Point,4326)` + `CHECK` constraints + GiST index in Phase 4). *Alternative:* TypeORM if the human reviewer prefers official `@nestjs/typeorm` conventions.
2. **Docker Ports:** Non-conflicting configurable defaults (`5442`, `6389`, `9010/9011`, `4000`, `3000`, `4010`).
3. **Node Version:** Pin `.nvmrc` to Node `24` (already installed, Maintenance LTS through 2028-04-30) **or** confirm upgrade to Node `26` Active LTS before Phase 3.

## Consequences
- No application dependency is locked until Phase 3/4 approval.
- Regardless of ORM, raw parameterized SQL will be verified with `EXPLAIN ANALYZE` in Phase 6 to prove GiST index usage and `p95 <300 ms` across 10k station rows.
