import { Prisma } from '@prisma/client';
import { Router } from 'express';
import { z } from 'zod';
import { prisma } from '../config/prisma';
import { authenticate, requireRole } from '../middleware/auth';
import { validate } from '../middleware/validate';
import {
  activateMerchantSubscription,
  calculateDaysLeft,
  deactivateMerchantSubscription,
  isMerchantSubscriptionActive,
} from '../services/subscription.service';
import { Errors } from '../utils/errors';
import { buildPaginationMeta, sendSuccess } from '../utils/response';

const router = Router();

router.use(authenticate, requireRole('admin'));

const merchantsQuerySchema = z.object({
  search: z.string().trim().optional(),
  status: z.enum(['all', 'active', 'expired']).default('all'),
  page: z.coerce.number().int().min(1).default(1),
  limit: z.coerce.number().int().min(1).max(50).default(20),
});

const idParamSchema = z.object({
  id: z.coerce.number().int().positive('المعرف غير صالح'),
});

const activateSchema = z.object({
  days: z.coerce
    .number({ required_error: 'عدد الأيام مطلوب' })
    .int('يجب أن يكون عدد الأيام رقماً صحيحاً')
    .min(1, 'يجب أن يكون عدد الأيام يوماً واحداً على الأقل')
    .max(3650, 'عدد الأيام كبير جداً')
    .default(30),
  note: z.string().trim().max(500, 'الملاحظة طويلة جداً').optional(),
  renew: z.boolean().optional().default(false),
});

const categoryBodySchema = z.object({
  name: z
    .string({ required_error: 'اسم التصنيف مطلوب' })
    .trim()
    .min(2, 'يجب أن لا يقل اسم التصنيف عن حرفين')
    .max(100, 'اسم التصنيف طويل جداً'),
});

router.get('/stats', async (_req, res, next) => {
  try {
    const now = new Date();
    const sevenDaysLater = new Date(now.getTime() + 7 * 24 * 60 * 60 * 1000);

    const [
      totalMerchants,
      activeMerchants,
      expiringWithin7Days,
      totalProducts,
      totalCitizens,
    ] = await Promise.all([
      prisma.merchant.count(),
      prisma.merchant.count({
        where: {
          isActive: true,
          subscriptionEnd: { gte: now },
        },
      }),
      prisma.merchant.count({
        where: {
          isActive: true,
          subscriptionEnd: {
            gte: now,
            lte: sevenDaysLater,
          },
        },
      }),
      prisma.product.count(),
      prisma.user.count({ where: { role: 'citizen' } }),
    ]);

    sendSuccess(res, {
      totalMerchants,
      activeMerchants,
      expiringWithin7Days,
      totalProducts,
      totalCitizens,
    });
  } catch (err) {
    next(err);
  }
});

router.get(
  '/merchants',
  validate(merchantsQuerySchema, 'query'),
  async (req, res, next) => {
    try {
      const { search, status, page, limit } = req.query as unknown as z.infer<
        typeof merchantsQuerySchema
      >;
      const now = new Date();

      const where: Prisma.MerchantWhereInput = {};

      if (search) {
        where.OR = [
          { shopName: { contains: search, mode: 'insensitive' } },
          { city: { contains: search, mode: 'insensitive' } },
          { user: { name: { contains: search, mode: 'insensitive' } } },
          { user: { phone: { contains: search } } },
        ];
      }

      if (status === 'active') {
        where.isActive = true;
        where.subscriptionEnd = { gte: now };
      } else if (status === 'expired') {
        where.OR = [
          ...(where.OR ? [] : []),
          { isActive: false },
          { subscriptionEnd: null },
          { subscriptionEnd: { lt: now } },
        ];
        if (search) {
          where.AND = [
            {
              OR: [
                { shopName: { contains: search, mode: 'insensitive' } },
                { city: { contains: search, mode: 'insensitive' } },
                { user: { name: { contains: search, mode: 'insensitive' } } },
                { user: { phone: { contains: search } } },
              ],
            },
            {
              OR: [
                { isActive: false },
                { subscriptionEnd: null },
                { subscriptionEnd: { lt: now } },
              ],
            },
          ];
          delete where.OR;
        }
      }

      const [total, merchants] = await Promise.all([
        prisma.merchant.count({ where }),
        prisma.merchant.findMany({
          where,
          include: {
            user: {
              select: { id: true, name: true, phone: true, createdAt: true },
            },
            _count: { select: { products: true } },
          },
          orderBy: { createdAt: 'desc' },
          skip: (page - 1) * limit,
          take: limit,
        }),
      ]);

      const data = merchants.map((m) => ({
        id: m.id,
        userId: m.userId,
        shopName: m.shopName,
        city: m.city,
        address: m.address,
        lat: m.lat,
        lng: m.lng,
        isActive: isMerchantSubscriptionActive(m, now),
        rawIsActive: m.isActive,
        subscriptionEnd: m.subscriptionEnd?.toISOString() ?? null,
        daysLeft: calculateDaysLeft(m.subscriptionEnd, now),
        productsCount: m._count.products,
        createdAt: m.createdAt.toISOString(),
        owner: m.user,
      }));

      sendSuccess(res, data, 200, buildPaginationMeta(page, limit, total));
    } catch (err) {
      next(err);
    }
  }
);

router.get(
  '/merchants/:id',
  validate(idParamSchema, 'params'),
  async (req, res, next) => {
    try {
      const { id } = req.params as unknown as z.infer<typeof idParamSchema>;
      const now = new Date();

      const merchant = await prisma.merchant.findUnique({
        where: { id },
        include: {
          user: {
            select: { id: true, name: true, phone: true, createdAt: true },
          },
          _count: { select: { products: true } },
          subscriptions: {
            orderBy: { createdAt: 'desc' },
            include: {
              activatedByUser: {
                select: { id: true, name: true, phone: true },
              },
            },
          },
        },
      });

      if (!merchant) {
        throw Errors.notFound('التاجر غير موجود');
      }

      sendSuccess(res, {
        id: merchant.id,
        userId: merchant.userId,
        shopName: merchant.shopName,
        city: merchant.city,
        address: merchant.address,
        lat: merchant.lat,
        lng: merchant.lng,
        isActive: isMerchantSubscriptionActive(merchant, now),
        rawIsActive: merchant.isActive,
        subscriptionEnd: merchant.subscriptionEnd?.toISOString() ?? null,
        daysLeft: calculateDaysLeft(merchant.subscriptionEnd, now),
        productsCount: merchant._count.products,
        createdAt: merchant.createdAt.toISOString(),
        owner: merchant.user,
        subscriptions: merchant.subscriptions.map((s) => ({
          id: s.id,
          startsAt: s.startsAt.toISOString(),
          endsAt: s.endsAt.toISOString(),
          note: s.note,
          createdAt: s.createdAt.toISOString(),
          activatedBy: s.activatedByUser,
        })),
      });
    } catch (err) {
      next(err);
    }
  }
);

router.post(
  '/merchants/:id/activate',
  validate(idParamSchema, 'params'),
  validate(activateSchema),
  async (req, res, next) => {
    try {
      const { id } = req.params as unknown as z.infer<typeof idParamSchema>;
      const { days, note, renew } = req.body;

      const result = await activateMerchantSubscription({
        merchantId: id,
        adminUserId: req.user!.id,
        days,
        note,
        renew,
      });

      sendSuccess(res, {
        merchant: {
          id: result.merchant.id,
          isActive: result.merchant.isActive,
          subscriptionEnd: result.merchant.subscriptionEnd?.toISOString() ?? null,
          daysLeft: result.daysLeft,
        },
        subscription: result.subscription,
      });
    } catch (err) {
      next(err);
    }
  }
);

router.post(
  '/merchants/:id/deactivate',
  validate(idParamSchema, 'params'),
  async (req, res, next) => {
    try {
      const { id } = req.params as unknown as z.infer<typeof idParamSchema>;
      const merchant = await deactivateMerchantSubscription({ merchantId: id });
      sendSuccess(res, {
        merchant: {
          id: merchant.id,
          isActive: merchant.isActive,
          subscriptionEnd: merchant.subscriptionEnd?.toISOString() ?? null,
        },
      });
    } catch (err) {
      next(err);
    }
  }
);

router.get('/categories', async (_req, res, next) => {
  try {
    const categories = await prisma.category.findMany({
      orderBy: { id: 'asc' },
      include: { _count: { select: { products: true } } },
    });
    sendSuccess(
      res,
      categories.map((c) => ({
        id: c.id,
        name: c.name,
        productsCount: c._count.products,
      }))
    );
  } catch (err) {
    next(err);
  }
});

router.post(
  '/categories',
  validate(categoryBodySchema),
  async (req, res, next) => {
    try {
      const existing = await prisma.category.findUnique({
        where: { name: req.body.name },
      });
      if (existing) {
        throw Errors.conflict('هذا التصنيف موجود مسبقاً');
      }
      const category = await prisma.category.create({
        data: { name: req.body.name },
      });
      sendSuccess(res, category, 201);
    } catch (err) {
      next(err);
    }
  }
);

router.patch(
  '/categories/:id',
  validate(idParamSchema, 'params'),
  validate(categoryBodySchema),
  async (req, res, next) => {
    try {
      const { id } = req.params as unknown as z.infer<typeof idParamSchema>;
      const updated = await prisma.category.update({
        where: { id },
        data: { name: req.body.name },
      });
      sendSuccess(res, updated);
    } catch (err) {
      next(err);
    }
  }
);

router.delete(
  '/categories/:id',
  validate(idParamSchema, 'params'),
  async (req, res, next) => {
    try {
      const { id } = req.params as unknown as z.infer<typeof idParamSchema>;
      const count = await prisma.product.count({ where: { categoryId: id } });
      if (count > 0) {
        throw Errors.conflict(
          'لا يمكن حذف هذا التصنيف لوجود منتجات مرتبطة به'
        );
      }
      await prisma.category.delete({ where: { id } });
      sendSuccess(res, { message: 'تم حذف التصنيف بنجاح' });
    } catch (err) {
      next(err);
    }
  }
);

export default router;
