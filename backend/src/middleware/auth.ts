import { NextFunction, Request, Response } from 'express';
import { UserRole } from '@prisma/client';
import { prisma } from '../config/prisma';
import { Errors } from '../utils/errors';
import { verifyAccessToken } from '../utils/jwt';

export interface AuthenticatedUser {
  id: number;
  name: string;
  phone: string;
  role: UserRole | null;
}

declare global {
  namespace Express {
    interface Request {
      user?: AuthenticatedUser;
    }
  }
}

export async function authenticate(
  req: Request,
  _res: Response,
  next: NextFunction
): Promise<void> {
  try {
    const authHeader = req.headers.authorization;
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      throw Errors.unauthorized();
    }

    const token = authHeader.slice('Bearer '.length).trim();
    if (!token) {
      throw Errors.unauthorized();
    }

    let payload;
    try {
      payload = verifyAccessToken(token);
    } catch {
      throw Errors.unauthorized('انتهت صلاحية الجلسة، يرجى تسجيل الدخول مجدداً');
    }

    const user = await prisma.user.findUnique({
      where: { id: payload.sub },
      select: { id: true, name: true, phone: true, role: true },
    });

    if (!user) {
      throw Errors.unauthorized('الحساب غير موجود');
    }

    req.user = user;
    next();
  } catch (err) {
    next(err);
  }
}

export function requireRole(...roles: UserRole[]) {
  return (req: Request, _res: Response, next: NextFunction): void => {
    if (!req.user) {
      next(Errors.unauthorized());
      return;
    }
    if (!req.user.role || !roles.includes(req.user.role)) {
      next(Errors.forbidden());
      return;
    }
    next();
  };
}
