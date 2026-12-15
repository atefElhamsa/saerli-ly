import { execSync } from 'child_process';
import fs from 'fs';
import path from 'path';
import { createApp } from './app';
import { env } from './config/env';
import { prisma } from './config/prisma';
import {
  startSubscriptionExpiryCron,
  stopSubscriptionExpiryCron,
} from './jobs/subscriptionCron';

async function bootstrap() {
  try {
    console.log('[DB] Syncing database schema...');
    execSync('npx prisma db push --skip-generate', { stdio: 'inherit' });
    console.log('[DB] Database schema synced successfully.');

    const prepareScript = path.resolve(process.cwd(), 'prisma/prepare-prod.ts');
    if (fs.existsSync(prepareScript)) {
      console.log('[DB] Executing prepare-prod seed script...');
      execSync('npx tsx prisma/prepare-prod.ts', { stdio: 'inherit' });
      console.log('[DB] Seed script executed successfully.');
    }
  } catch (err) {
    console.error('[DB ERROR] Database initialization failed:', err);
  }

  const app = createApp();

  const server = app.listen(env.PORT, () => {
    console.log(`سعرلي LY API running on port ${env.PORT}`);
    console.log(`Swagger Docs available at http://localhost:${env.PORT}/api-docs`);
    startSubscriptionExpiryCron();
  });

  async function shutdown(signal: string) {
    console.log(`Received ${signal}, shutting down gracefully...`);
    stopSubscriptionExpiryCron();
    server.close(async () => {
      await prisma.$disconnect();
      process.exit(0);
    });
  }

  process.on('SIGINT', () => shutdown('SIGINT'));
  process.on('SIGTERM', () => shutdown('SIGTERM'));
}

bootstrap();
