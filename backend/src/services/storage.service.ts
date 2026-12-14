import crypto from 'crypto';
import fs from 'fs';
import path from 'path';
import { PutObjectCommand, S3Client } from '@aws-sdk/client-s3';
import multer from 'multer';
import { env } from '../config/env';
import { Errors } from '../utils/errors';

const ALLOWED_MIME_TYPES = new Set([
  'image/jpeg',
  'image/jpg',
  'image/png',
  'image/webp',
]);

const MIME_TO_EXT: Record<string, string> = {
  'image/jpeg': '.jpg',
  'image/jpg': '.jpg',
  'image/png': '.png',
  'image/webp': '.webp',
};

export const imageUpload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 5 * 1024 * 1024 },
  fileFilter: (_req, file, cb) => {
    if (!ALLOWED_MIME_TYPES.has(file.mimetype)) {
      cb(
        Errors.badRequest(
          'صيغة الصورة غير مدعومة، يرجى رفع صورة بصيغة JPG أو PNG أو WebP'
        )
      );
      return;
    }
    cb(null, true);
  },
});

export async function saveUploadedImage(
  file: Express.Multer.File
): Promise<string> {
  const ext = MIME_TO_EXT[file.mimetype] || '.jpg';
  const filename = `${Date.now()}-${crypto.randomUUID()}${ext}`;

  if (env.STORAGE_PROVIDER === 's3') {
    if (!env.S3_BUCKET || !env.S3_ACCESS_KEY_ID || !env.S3_SECRET_ACCESS_KEY) {
      throw Errors.internal('إعدادات التخزين السحابي غير مكتملة');
    }
    const client = new S3Client({
      region: env.S3_REGION,
      endpoint: env.S3_ENDPOINT || undefined,
      credentials: {
        accessKeyId: env.S3_ACCESS_KEY_ID,
        secretAccessKey: env.S3_SECRET_ACCESS_KEY,
      },
      forcePathStyle: Boolean(env.S3_ENDPOINT),
    });

    const key = `products/${filename}`;
    await client.send(
      new PutObjectCommand({
        Bucket: env.S3_BUCKET,
        Key: key,
        Body: file.buffer,
        ContentType: file.mimetype,
      })
    );

    const baseUrl =
      env.S3_PUBLIC_URL?.replace(/\/$/, '') ||
      `https://${env.S3_BUCKET}.s3.${env.S3_REGION}.amazonaws.com`;
    return `${baseUrl}/${key}`;
  }

  const uploadRoot = path.resolve(process.cwd(), env.UPLOAD_DIR);
  if (!fs.existsSync(uploadRoot)) {
    fs.mkdirSync(uploadRoot, { recursive: true });
  }
  const destPath = path.join(uploadRoot, filename);
  await fs.promises.writeFile(destPath, file.buffer);

  return `${env.APP_BASE_URL.replace(/\/$/, '')}/uploads/${filename}`;
}
