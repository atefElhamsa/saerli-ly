import bcrypt from 'bcryptjs';
import { Router } from 'express';
import { z } from 'zod';
import { env } from '../config/env';
import { prisma } from '../config/prisma';
import { authenticate } from '../middleware/auth';
import { validate } from '../middleware/validate';
import {
  calculateDaysLeft,
  isMerchantSubscriptionActive,
} from '../services/subscription.service';
import { Errors } from '../utils/errors';
import {
  hashToken,
  signAccessToken,
  signRefreshToken,
  verifyRefreshToken,
} from '../utils/jwt';
import { isValidLibyanPhone, normalizeLibyanPhone } from '../utils/phone';
import { sendSuccess } from '../utils/response';

const router = Router();

const phoneSchema = z
  .string({ required_error: 'رقم الهاتف مطلوب' })
  .trim()
  .refine(isValidLibyanPhone, 'يرجى إدخال رقم هاتف ليبي صحيح (مثال: 0912345678)');

const registerSchema = z.object({
  name: z
    .string({ required_error: 'الاسم مطلوب' })
    .trim()
    .min(2, 'يجب أن لا يقل الاسم عن حرفين')
    .max(120, 'الاسم طويل جداً'),
  phone: phoneSchema,
  password: z
    .string({ required_error: 'كلمة المرور مطلوبة' })
    .min(6, 'يجب أن تكون كلمة المرور 6 أحرف على الأقل')
    .max(100, 'كلمة المرور طويلة جداً'),
  otpCode: z.string().trim().optional(),
});

const loginSchema = z.object({
  phone: phoneSchema,
  password: z
    .string({ required_error: 'كلمة المرور مطلوبة' })
    .min(1, 'كلمة المرور مطلوبة'),
});

const refreshSchema = z.object({
  refreshToken: z
    .string({ required_error: 'رمز التحديث مطلوب' })
    .min(1, 'رمز التحديث مطلوب'),
});

const otpSendSchema = z.object({
  phone: phoneSchema,
});

function formatUserResponse(user: {
  id: number;
  name: string;
  phone: string;
  role: string | null;
  createdAt: Date;
  merchant?: {
    id: number;
    shopName: string;
    city: string;
    address: string;
    lat: number;
    lng: number;
    isActive: boolean;
    subscriptionEnd: Date | null;
  } | null;
}) {
  const merchant = user.merchant
    ? {
        id: user.merchant.id,
        shopName: user.merchant.shopName,
        city: user.merchant.city,
        address: user.merchant.address,
        lat: user.merchant.lat,
        lng: user.merchant.lng,
        isActive: isMerchantSubscriptionActive(user.merchant),
        subscriptionEnd: user.merchant.subscriptionEnd?.toISOString() ?? null,
        daysLeft: calculateDaysLeft(user.merchant.subscriptionEnd),
      }
    : null;

  return {
    id: user.id,
    name: user.name,
    phone: user.phone,
    role: user.role,
    createdAt: user.createdAt.toISOString(),
    merchant,
  };
}

async function issueSessionTokens(userId: number, role: 'citizen' | 'merchant' | 'admin' | null) {
  const accessToken = signAccessToken(userId, role);
  const { token: refreshToken, expiresAt } = signRefreshToken(userId);
  await prisma.refreshToken.create({
    data: {
      userId,
      tokenHash: hashToken(refreshToken),
      expiresAt,
    },
  });
  return { accessToken, refreshToken };
}

router.post('/otp/send', validate(otpSendSchema), async (req, res, next) => {
  try {
    if (!env.ENABLE_OTP) {
      throw Errors.badRequest('التحقق عبر رمز OTP غير مفعل حالياً');
    }
    const phone = normalizeLibyanPhone(req.body.phone);
    // Stub for SMS provider integration in Libya (e.g. Resala / Twilio)
    sendSuccess(res, {
      phone,
      sent: true,
      message: 'تم إرسال رمز التحقق بنجاح',
    });
  } catch (err) {
    next(err);
  }
});

router.post('/register', validate(registerSchema), async (req, res, next) => {
  try {
    const phone = normalizeLibyanPhone(req.body.phone);
    const { name, password, otpCode } = req.body;

    if (env.ENABLE_OTP) {
      if (!otpCode || otpCode.length < 4) {
        throw Errors.badRequest('يرجى إدخال رمز التحقق المرسل لهاتفك');
      }
      // Production SMS provider verification hook goes here
    }

    const existing = await prisma.user.findUnique({ where: { phone } });
    if (existing) {
      throw Errors.conflict('رقم الهاتف مسجل مسبقاً، يرجى تسجيل الدخول');
    }

    const passwordHash = await bcrypt.hash(password, 12);
    const user = await prisma.user.create({
      data: {
        name,
        phone,
        passwordHash,
        role: null,
      },
      include: { merchant: true },
    });

    const tokens = await issueSessionTokens(user.id, user.role);

    sendSuccess(
      res,
      {
        user: formatUserResponse(user),
        ...tokens,
      },
      201
    );
  } catch (err) {
    next(err);
  }
});

router.post('/login', validate(loginSchema), async (req, res, next) => {
  try {
    const phone = normalizeLibyanPhone(req.body.phone);
    const { password } = req.body;

    const user = await prisma.user.findUnique({
      where: { phone },
      include: { merchant: true },
    });

    if (!user) {
      throw Errors.unauthorized('رقم الهاتف أو كلمة المرور غير صحيحة');
    }

    const valid = await bcrypt.compare(password, user.passwordHash);
    if (!valid) {
      throw Errors.unauthorized('رقم الهاتف أو كلمة المرور غير صحيحة');
    }

    const tokens = await issueSessionTokens(user.id, user.role);

    sendSuccess(res, {
      user: formatUserResponse(user),
      ...tokens,
    });
  } catch (err) {
    next(err);
  }
});

router.post('/refresh', validate(refreshSchema), async (req, res, next) => {
  try {
    const { refreshToken } = req.body;

    let payload;
    try {
      payload = verifyRefreshToken(refreshToken);
    } catch {
      throw Errors.unauthorized('انتهت صلاحية الجلسة، يرجى تسجيل الدخول مجدداً');
    }

    const tokenHash = hashToken(refreshToken);
    const stored = await prisma.refreshToken.findUnique({
      where: { tokenHash },
      include: {
        user: {
          include: { merchant: true },
        },
      },
    });

    if (!stored || stored.expiresAt.getTime() < Date.now() || stored.userId !== payload.sub) {
      if (stored) {
        await prisma.refreshToken.delete({ where: { id: stored.id } }).catch(() => {});
      }
      throw Errors.unauthorized('انتهت صلاحية الجلسة، يرجى تسجيل الدخول مجدداً');
    }

    // Rotate refresh token
    await prisma.refreshToken.delete({ where: { id: stored.id } });
    const tokens = await issueSessionTokens(stored.user.id, stored.user.role);

    sendSuccess(res, {
      user: formatUserResponse(stored.user),
      ...tokens,
    });
  } catch (err) {
    next(err);
  }
});

router.post('/logout', async (req, res, next) => {
  try {
    const refreshToken =
      typeof req.body?.refreshToken === 'string' ? req.body.refreshToken : '';
    if (refreshToken) {
      await prisma.refreshToken
        .deleteMany({ where: { tokenHash: hashToken(refreshToken) } })
        .catch(() => {});
    }
    sendSuccess(res, { message: 'تم تسجيل الخروج بنجاح' });
  } catch (err) {
    next(err);
  }
});

router.get('/me', authenticate, async (req, res, next) => {
  try {
    const user = await prisma.user.findUnique({
      where: { id: req.user!.id },
      include: { merchant: true },
    });
    if (!user) {
      throw Errors.unauthorized('الحساب غير موجود');
    }
    sendSuccess(res, { user: formatUserResponse(user) });
  } catch (err) {
    next(err);
  }
});

router.delete('/account', authenticate, async (req, res, next) => {
  try {
    await prisma.user.delete({
      where: { id: req.user!.id },
    });
    sendSuccess(res, { message: 'تم حذف الحساب وجميع بياناته بنجاح' });
  } catch (err) {
    next(err);
  }
});

export default router;
