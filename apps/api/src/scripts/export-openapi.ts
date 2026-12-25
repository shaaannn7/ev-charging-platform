import 'reflect-metadata';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { NestFactory } from '@nestjs/core';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import { AppModule } from '../app.module.js';

async function exportOpenApi() {
  process.env.DATABASE_URL ??= 'postgresql://unused:unused@127.0.0.1:5442/unused';
  process.env.REDIS_URL ??= 'redis://127.0.0.1:6389/0';
  const app = await NestFactory.create(AppModule, { logger: false });
  app.setGlobalPrefix('api/v1');
  const cfg = new DocumentBuilder()
    .setTitle('[BRAND_NAME] EV Platform API')
    .setVersion('0.1.0')
    .addBearerAuth()
    .build();
  const doc = SwaggerModule.createDocument(app, cfg);
  const outPath = path.resolve(
    path.dirname(fileURLToPath(import.meta.url)),
    '../../../../packages/shared-types/openapi.json',
  );
  fs.writeFileSync(outPath, JSON.stringify(doc, null, 2));
  console.log(`Exported OpenAPI spec to ${outPath} (${Object.keys(doc.paths ?? {}).length} paths)`);
  await app.close();
}

void exportOpenApi().catch((err) => {
  console.error(err);
  process.exit(1);
});
