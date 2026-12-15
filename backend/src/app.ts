import cors from 'cors';
import express from 'express';
import rateLimit from 'express-rate-limit';
import fs from 'fs';
import helmet from 'helmet';
import path from 'path';
import swaggerUi from 'swagger-ui-express';
import YAML from 'yamljs';
import { env } from './config/env';
import { errorHandler } from './middleware/errorHandler';
import adminRoutes from './routes/admin.routes';
import authRoutes from './routes/auth.routes';
import categoriesRoutes from './routes/categories.routes';
import configRoutes from './routes/config.routes';
import merchantRoutes from './routes/merchant.routes';
import productsRoutes from './routes/products.routes';
import uploadRoutes from './routes/upload.routes';
import usersRoutes from './routes/users.routes';
import { sendError, sendSuccess } from './utils/response';

function loadOpenApiSpec(): Record<string, unknown> {
  const candidates = [
    path.resolve(__dirname, 'docs/openapi.yaml'),
    path.resolve(process.cwd(), 'src/docs/openapi.yaml'),
  ];
  for (const filePath of candidates) {
    if (fs.existsSync(filePath)) {
      return YAML.load(filePath) as Record<string, unknown>;
    }
  }
  return { openapi: '3.0.3', info: { title: 'سعرلي LY API', version: '1.0.0' }, paths: {} };
}

export function createApp() {
  const app = express();

  app.set('trust proxy', 1);

  app.use(
    helmet({
      contentSecurityPolicy: false,
      crossOriginResourcePolicy: { policy: 'cross-origin' },
    })
  );

  app.use(
    cors({
      origin: env.CORS_ORIGIN === '*' ? true : env.CORS_ORIGIN.split(','),
      credentials: true,
    })
  );

  const generalLimiter = rateLimit({
    windowMs: 15 * 60 * 1000,
    max: 300,
    standardHeaders: true,
    legacyHeaders: false,
    handler: (_req, res) => {
      sendError(
        res,
        429,
        'RATE_LIMIT_EXCEEDED',
        'تم إرسال طلبات كثيرة جداً، يرجى المحاولة لاحقاً'
      );
    },
  });

  const authLimiter = rateLimit({
    windowMs: 15 * 60 * 1000,
    max: 30,
    standardHeaders: true,
    legacyHeaders: false,
    handler: (_req, res) => {
      sendError(
        res,
        429,
        'RATE_LIMIT_EXCEEDED',
        'تم إرسال محاولات كثيرة، يرجى الانتظار قليلاً'
      );
    },
  });

  app.use(generalLimiter);
  app.use(express.json({ limit: '1mb' }));
  app.use(express.urlencoded({ extended: true }));

  const uploadPath = path.resolve(process.cwd(), env.UPLOAD_DIR);
  app.use('/uploads', express.static(uploadPath));

  const openApiSpec = loadOpenApiSpec();
  app.get('/api-docs.json', (_req, res) => {
    res.json(openApiSpec);
  });
  app.use(
    '/api-docs',
    swaggerUi.serve,
    swaggerUi.setup(openApiSpec, {
      explorer: true,
      customSiteTitle: 'سعرلي LY - توثيق API',
    })
  );

  // app.get('/', (_req, res) => {
  //   sendSuccess(res, {
  //     name: 'سعرلي LY API',
  //     status: 'running',
  //     health: `${env.APP_BASE_URL.replace(/\/$/, '')}/health`,
  //     docs: `${env.APP_BASE_URL.replace(/\/$/, '')}/api-docs`,
  //   });
  // });
  app.get('/', (_req, res) => {
    res.redirect('/api-docs/');
  });
  app.get('/health', (_req, res) => {
    sendSuccess(res, { status: 'ok', service: 'saerli-ly-backend' });
  });

  app.use('/config', configRoutes);
  app.use('/auth', authLimiter, authRoutes);
  app.use('/users', usersRoutes);
  app.use('/categories', categoriesRoutes);
  app.use('/products', productsRoutes);
  app.use('/merchant', merchantRoutes);
  app.use('/admin', adminRoutes);
  app.use('/upload', uploadRoutes);

  app.use((_req, res) => {
    sendError(res, 404, 'NOT_FOUND', 'المسار المطلوب غير موجود');
  });

  app.use(errorHandler);

  return app;
}
