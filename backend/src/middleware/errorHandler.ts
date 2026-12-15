import { NextFunction, Request, Response } from 'express';
import { Prisma } from '@prisma/client';
import multer from 'multer';
import { AppError } from '../utils/errors';
import { sendError } from '../utils/response';

export function errorHandler(
  err: unknown,
  _req: Request,
  res: Response,
  _next: NextFunction
): void {
  if (err instanceof AppError) {
    sendError(res, err.statusCode, err.code, err.message, err.details);
    return;
  }

  if (err instanceof multer.MulterError) {
    if (err.code === 'LIMIT_FILE_SIZE') {
      sendError(
        res,
        400,
        'FILE_TOO_LARGE',
        'حجم الصورة يتجاوز الحد المسموح به (5 ميجابايت)'
      );
      return;
    }
    sendError(res, 400, 'UPLOAD_ERROR', 'تعذر رفع الملف، يرجى المحاولة مجدداً');
    return;
  }

  if (err instanceof Prisma.PrismaClientInitializationError) {
    console.error('Prisma Initialization Error:', err.message);
    sendError(
      res,
      500,
      'DATABASE_CONNECTION_ERROR',
      'تعذر الاتصال بقاعدة البيانات. يرجى التأكد من إضافة PostgreSQL وربط DATABASE_URL في Railway'
    );
    return;
  }

  if (err instanceof Prisma.PrismaClientUnknownRequestError) {
    console.error('Prisma Unknown Error:', err.message);
    sendError(
      res,
      500,
      'DATABASE_ERROR',
      'حدث خطأ أثناء الاستعلام من قاعدة البيانات'
    );
    return;
  }

  if (err instanceof Prisma.PrismaClientKnownRequestError) {
    if (err.code === 'P2002') {
      sendError(res, 409, 'DUPLICATE_ENTRY', 'البيانات مسجلة مسبقاً');
      return;
    }
    if (err.code === 'P2025') {
      sendError(res, 404, 'NOT_FOUND', 'العنصر المطلوب غير موجود');
      return;
    }
    if (err.code === 'P2003') {
      sendError(
        res,
        400,
        'FOREIGN_KEY_ERROR',
        'لا يمكن إتمام العملية لارتباط العنصر ببيانات أخرى'
      );
      return;
    }
  }

  if (err instanceof SyntaxError && 'body' in err) {
    sendError(res, 400, 'INVALID_JSON', 'صيغة البيانات المرسلة غير صالحة');
    return;
  }

  console.error('Unhandled error:', err);
  sendError(res, 500, 'INTERNAL_ERROR', 'حدث خطأ غير متوقع في الخادم');
}
