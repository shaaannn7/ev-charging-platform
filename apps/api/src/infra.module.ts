import { Global, Module, OnModuleDestroy, Inject } from '@nestjs/common';
import { Pool } from 'pg';
import { Redis } from 'ioredis';
import { loadAndValidateConfig, type AppConfig } from './config/env.js';

export const APP_CONFIG = Symbol('APP_CONFIG');
export const PG_POOL = Symbol('PG_POOL');
export const REDIS_CLIENT = Symbol('REDIS_CLIENT');

@Global()
@Module({
  providers: [
    {
      provide: APP_CONFIG,
      useFactory: (): AppConfig => loadAndValidateConfig(process.env),
    },
    {
      provide: PG_POOL,
      inject: [APP_CONFIG],
      useFactory: (cfg: AppConfig): Pool =>
        new Pool({
          connectionString: cfg.DATABASE_URL,
          max: 15,
          idleTimeoutMillis: 30_000,
          connectionTimeoutMillis: 5_000,
        }),
    },
    {
      provide: REDIS_CLIENT,
      inject: [APP_CONFIG],
      useFactory: (cfg: AppConfig): Redis =>
        new Redis(cfg.REDIS_URL, {
          maxRetriesPerRequest: null,
          lazyConnect: false,
          enableReadyCheck: true,
        }),
    },
  ],
  exports: [APP_CONFIG, PG_POOL, REDIS_CLIENT],
})
export class InfraModule implements OnModuleDestroy {
  constructor(
    @Inject(PG_POOL) private readonly pool: Pool,
    @Inject(REDIS_CLIENT) private readonly redis: Redis,
  ) {}

  async onModuleDestroy(): Promise<void> {
    await this.pool.end().catch(() => undefined);
    await this.redis.quit().catch(() => undefined);
  }
}
