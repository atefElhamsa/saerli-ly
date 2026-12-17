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
