import { Controller, Get, Inject, Req } from '@nestjs/common';
import { ApiOperation, ApiTags } from '@nestjs/swagger';
import type { Request } from 'express';
import type { Pool } from 'pg';
import type { Redis } from 'ioredis';
import { PG_POOL, REDIS_CLIENT } from './infra.module.js';

@ApiTags('health')
@Controller('health')
export class HealthController {
  constructor(
    @Inject(PG_POOL) private readonly pool: Pool,
    @Inject(REDIS_CLIENT) private readonly redis: Redis,
  ) {}

  @Get()
  @ApiOperation({ summary: 'Check DB, PostGIS, Redis, and queue readiness' })
  async check(@Req() req: Request & { requestId?: string }) {
    const requestId = req.requestId ?? 'unknown';
    let dbStatus: 'up' | 'down' = 'down';
    let postgisVersion: string | null = null;
    let redisStatus: 'up' | 'down' = 'down';

    try {
      const res = await this.pool.query<{ v: string }>('SELECT PostGIS_Version() AS v');
      dbStatus = 'up';
      postgisVersion = res.rows[0]?.v ?? null;
    } catch {
      dbStatus = 'down';
    }

    try {
      const pong = await this.redis.ping();
      redisStatus = pong === 'PONG' ? 'up' : 'down';
    } catch {
      redisStatus = 'down';
    }

    const overall = dbStatus === 'up' && redisStatus === 'up' ? 'ok' : 'degraded';
    return {
      data: {
        status: overall,
        database: { status: dbStatus, postgis: postgisVersion },
        redis: { status: redisStatus },
        queues: { status: redisStatus === 'up' ? 'ready' : 'unavailable' },
        timestamp: new Date().toISOString(),
      },
      meta: {},
      requestId,
    };
  }
}
