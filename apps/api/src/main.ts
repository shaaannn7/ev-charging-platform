import 'reflect-metadata';
import crypto from 'node:crypto';
import { NestFactory } from '@nestjs/core';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import helmet from 'helmet';
import pino from 'pino';
import type { NextFunction, Request, Response } from 'express';
import { AppModule } from './app.module.js';
import { loadAndValidateConfig } from './config/env.js';
import { ApiExceptionFilter } from './common/http-exception.filter.js';

const logger = pino({
  level: process.env.LOG_LEVEL ?? 'info',
  redact: {
    paths: [
      'req.headers.authorization',
      'req.headers.cookie',
      '*.password',
      '*.otp',
      '*.code',
      '*.token',
      '*.refreshToken',
      '*.accessToken',
      '*.secret',
    ],
    censor: '[REDACTED]',
  },
});

async function bootstrap(): Promise<void> {
  const cfg = loadAndValidateConfig(process.env);
  const app = await NestFactory.create(AppModule, { logger: ['error', 'warn', 'log'] });

  app.setGlobalPrefix('api/v1');
  app.use(helmet());
  app.enableCors({
    origin: cfg.ALLOWED_ORIGINS.split(',').map((s) => s.trim()).filter(Boolean),
    credentials: true,
  });

  app.use((req: Request & { requestId?: string }, res: Response, next: NextFunction) => {
    const incoming = req.header('x-request-id');
    const requestId =
      incoming && /^[A-Za-z0-9_-]{8,128}$/.test(incoming) ? incoming : crypto.randomUUID();
    req.requestId = requestId;
    res.setHeader('X-Request-Id', requestId);
    const start = Date.now();
    res.on('finish', () => {
      logger.info(
        {
          requestId,
          method: req.method,
          path: req.originalUrl.split('?')[0],
          statusCode: res.statusCode,
          durationMs: Date.now() - start,
        },
        'http_request',
      );
    });
    next();
  });

  app.useGlobalFilters(new ApiExceptionFilter());

  if (cfg.NODE_ENV !== 'production') {
    const swaggerCfg = new DocumentBuilder()
      .setTitle(`${cfg.BRAND_DISPLAY_NAME} EV Platform API`)
      .setDescription('Modular monolith REST API (/api/v1)')
      .setVersion('0.1.0')
      .addBearerAuth()
      .build();
    const doc = SwaggerModule.createDocument(app, swaggerCfg);
    SwaggerModule.setup('api/docs', app, doc);
  }

  await app.listen(cfg.API_PORT, '127.0.0.1');
  logger.info({ port: cfg.API_PORT, env: cfg.NODE_ENV, otpProvider: cfg.OTP_PROVIDER }, 'api_started');
}

void bootstrap().catch((err: unknown) => {
  logger.fatal({ err: err instanceof Error ? err.message : String(err) }, 'api_boot_failed');
  process.exit(1);
});
