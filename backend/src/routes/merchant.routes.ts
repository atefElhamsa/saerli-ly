import { Router } from 'express';
import { z } from 'zod';
import { env } from '../config/env';
import { prisma } from '../config/prisma';
import { authenticate, requireRole } from '../middleware/auth';
import { validate } from '../middleware/validate';
import {
  calculateDaysLeft,
  isMerchantSubscriptionActive,
} from '../services/subscription.service';
import { Errors } from '../utils/errors';
import { buildPaginationMeta, sendSuccess } from '../utils/response';

const router = Router();

router.use(authenticate, requireRole('merchant'));

const ALLOWED_UNITS = ['كجم', 'لتر', 'علبة', 'حبة'] as const;

const shopInfoSchema = z.object({
  shopName: z
    .string({ required_error: 'اسم المتجر مطلوب' })
    .trim()
    .min(2, 'يجب أن لا يقل اسم المتجر عن حرفين')
    .max(150, 'اسم المتجر طويل جداً'),
  city: z
    .string({ required_error: 'المدينة مطلوبة' })
    .trim()
    .min(2, 'يرجى إدخال اسم المدينة')
    .max(100, 'اسم المدينة طويل جداً'),
  address: z
    .string({ required_error: 'العنوان مطلوب' })
    .trim()
    .min(3, 'يرجى إدخال عنوان واضح للمتجر')
    .max(255, 'العنوان طويل جداً'),
  lat: z.coerce
    .number({ required_error: 'يرجى تحديد موقع المتجر على الخريطة' })
    .min(-90, 'خط العرض غير صالح')
    .max(90, 'خط العرض غير صالح'),
  lng: z.coerce
    .number({ required_error: 'يرجى تحديد موقع المتجر على الخريطة' })
    .min(-180, 'خط الطول غير صالح')
    .max(180, 'خط الطول غير صالح'),
});

const productCreateSchema = z.object({
  name: z
    .string({ required_error: 'اسم المنتج مطلوب' })
    .trim()
    .min(2, 'يجب أن لا يقل اسم المنتج عن حرفين')
    .max(150, 'اسم المنتج طويل جداً'),
  price: z.coerce
    .number({ required_error: 'السعر مطلوب' })
    .positive('يجب أن يكون السعر أكبر من صفر')
    .max(999999, 'السعر غير صالح'),
  unit: z.enum(ALLOWED_UNITS, {
    errorMap: () => ({ message: 'يرجى اختيار وحدة صحيحة (كجم، لتر، علبة، حبة)' }),
  }),
  categoryId: z.coerce
    .number({ required_error: 'التصنيف مطلوب' })
    .int()
    .positive('التصنيف غير صالح'),
  expiryDate: z
    .string({ required_error: 'تاريخ الصلاحية مطلوب' })
    .refine((val) => !Number.isNaN(Date.parse(val)), 'تاريخ الصلاحية غير صالح'),
  imageUrl: z.string().trim().optional().nullable(),
  description: z
    .string()
    .trim()
    .max(150, 'الوصف يجب ألا يتجاوز 150 حرفاً')
    .optional()
    .nullable(),
});

const productUpdateSchema = productCreateSchema.partial();

const listProductsQuerySchema = z.object({
  search: z.string().trim().optional(),
  page: z.coerce.number().int().min(1).default(1),
  limit: z.coerce.number().int().min(1).max(50).default(20),
});

const idParamSchema = z.object({
  id: z.coerce.number().int().positive('معرف المنتج غير صالح'),
});

function serializeProduct(p: {
  id: number;
  merchantId: number;
  categoryId: number;
  name: string;
  price: unknown;
  unit: string;
  expiryDate: Date;
  imageUrl: string | null;
  description: string | null;
  createdAt: Date;
  category?: { id: number; name: string };
}) {
  const now = new Date();
  const todayUtc = new Date(
    Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate())
  );
  return {
    id: p.id,
    merchantId: p.merchantId,
    categoryId: p.categoryId,
    name: p.name,
    price: Number(p.price),
    unit: p.unit,
    expiryDate: p.expiryDate.toISOString().split('T')[0],
    isExpired: p.expiryDate.getTime() < todayUtc.getTime(),
    imageUrl: p.imageUrl,
    description: p.description,
    createdAt: p.createdAt.toISOString(),
    category: p.category,
  };
}

router.get('/me', async (req, res, next) => {
  try {
    const merchant = await prisma.merchant.findUnique({
      where: { userId: req.user!.id },
    });

    if (!merchant) {
      sendSuccess(res, {
        merchant: null,
        isSetupComplete: false,
        subscriptionActive: false,
        daysLeft: 0,
        productsCount: 0,
        expiredProductsCount: 0,
        adminContact: {
          phone: env.ADMIN_PHONE,
          whatsapp: env.ADMIN_WHATSAPP,
        },
      });
      return;
    }

    const now = new Date();
    const todayUtc = new Date(
      Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate())
    );

    const [productsCount, expiredProductsCount] = await Promise.all([
      prisma.product.count({ where: { merchantId: merchant.id } }),
      prisma.product.count({
        where: {
          merchantId: merchant.id,
          expiryDate: { lt: todayUtc },
        },
      }),
    ]);

    const subscriptionActive = isMerchantSubscriptionActive(merchant, now);
    const daysLeft = calculateDaysLeft(merchant.subscriptionEnd, now);

    sendSuccess(res, {
      merchant: {
        id: merchant.id,
        userId: merchant.userId,
        shopName: merchant.shopName,
        city: merchant.city,
        address: merchant.address,
        lat: merchant.lat,
        lng: merchant.lng,
        isActive: subscriptionActive,
        subscriptionEnd: merchant.subscriptionEnd?.toISOString() ?? null,
        createdAt: merchant.createdAt.toISOString(),
      },
      isSetupComplete: true,
      subscriptionActive,
      daysLeft,
      productsCount,
      expiredProductsCount,
      adminContact: {
        phone: env.ADMIN_PHONE,
        whatsapp: env.ADMIN_WHATSAPP,
      },
    });
  } catch (err) {
    next(err);
  }
});

router.patch('/me', validate(shopInfoSchema), async (req, res, next) => {
  try {
    const { shopName, city, address, lat, lng } = req.body;

    const merchant = await prisma.merchant.upsert({
      where: { userId: req.user!.id },
      update: { shopName, city, address, lat, lng },
      create: {
        userId: req.user!.id,
        shopName,
        city,
        address,
        lat,
        lng,
        isActive: false,
        subscriptionEnd: null,
      },
    });

    const subscriptionActive = isMerchantSubscriptionActive(merchant);
    const daysLeft = calculateDaysLeft(merchant.subscriptionEnd);

    sendSuccess(res, {
      id: merchant.id,
      userId: merchant.userId,
      shopName: merchant.shopName,
      city: merchant.city,
      address: merchant.address,
      lat: merchant.lat,
      lng: merchant.lng,
      isActive: subscriptionActive,
      subscriptionEnd: merchant.subscriptionEnd?.toISOString() ?? null,
      daysLeft,
      createdAt: merchant.createdAt.toISOString(),
    });
  } catch (err) {
    next(err);
  }
});

router.get(
  '/products',
  validate(listProductsQuerySchema, 'query'),
  async (req, res, next) => {
    try {
      const merchant = await prisma.merchant.findUnique({
        where: { userId: req.user!.id },
      });
      if (!merchant) {
        throw Errors.badRequest('يرجى إكمال بيانات المتجر أولاً');
      }

      const { search, page, limit } = req.query as unknown as z.infer<
        typeof listProductsQuerySchema
      >;

      const where = {
        merchantId: merchant.id,
        ...(search
          ? {
              name: {
                contains: search,
                mode: 'insensitive' as const,
              },
            }
          : {}),
      };

      const [total, items] = await Promise.all([
        prisma.product.count({ where }),
        prisma.product.findMany({
          where,
          include: { category: true },
          orderBy: { createdAt: 'desc' },
          skip: (page - 1) * limit,
          take: limit,
        }),
      ]);

      sendSuccess(
        res,
        items.map(serializeProduct),
        200,
        buildPaginationMeta(page, limit, total)
      );
    } catch (err) {
      next(err);
    }
  }
);

router.post(
  '/products',
  validate(productCreateSchema),
  async (req, res, next) => {
    try {
      const merchant = await prisma.merchant.findUnique({
        where: { userId: req.user!.id },
      });
      if (!merchant) {
        throw Errors.badRequest('يرجى إكمال بيانات المتجر أولاً');
      }
      if (!isMerchantSubscriptionActive(merchant)) {
        throw Errors.subscriptionExpired();
      }

      const { name, price, unit, categoryId, expiryDate, imageUrl, description } =
        req.body;

      const category = await prisma.category.findUnique({
        where: { id: categoryId },
      });
      if (!category) {
        throw Errors.notFound('التصنيف المحدد غير موجود');
      }

      const product = await prisma.product.create({
        data: {
          merchantId: merchant.id,
          categoryId,
          name,
          price,
          unit,
          expiryDate: new Date(expiryDate),
          imageUrl: imageUrl || null,
          description: description || null,
        },
        include: { category: true },
      });

      sendSuccess(res, serializeProduct(product), 201);
    } catch (err) {
      next(err);
    }
  }
);

router.patch(
  '/products/:id',
  validate(idParamSchema, 'params'),
  validate(productUpdateSchema),
  async (req, res, next) => {
    try {
      const merchant = await prisma.merchant.findUnique({
        where: { userId: req.user!.id },
      });
      if (!merchant) {
        throw Errors.badRequest('يرجى إكمال بيانات المتجر أولاً');
      }
      if (!isMerchantSubscriptionActive(merchant)) {
        throw Errors.subscriptionExpired();
      }

      const { id } = req.params as unknown as z.infer<typeof idParamSchema>;

      const existing = await prisma.product.findFirst({
        where: { id, merchantId: merchant.id },
      });
      if (!existing) {
        throw Errors.notFound('المنتج غير موجود');
      }

      if (req.body.categoryId !== undefined) {
        const category = await prisma.category.findUnique({
          where: { id: req.body.categoryId },
        });
        if (!category) {
          throw Errors.notFound('التصنيف المحدد غير موجود');
        }
      }

      const updated = await prisma.product.update({
        where: { id },
        data: {
          ...(req.body.name !== undefined && { name: req.body.name }),
          ...(req.body.price !== undefined && { price: req.body.price }),
          ...(req.body.unit !== undefined && { unit: req.body.unit }),
          ...(req.body.categoryId !== undefined && {
            categoryId: req.body.categoryId,
          }),
          ...(req.body.expiryDate !== undefined && {
            expiryDate: new Date(req.body.expiryDate),
          }),
          ...(req.body.imageUrl !== undefined && {
            imageUrl: req.body.imageUrl || null,
          }),
          ...(req.body.description !== undefined && {
            description: req.body.description || null,
          }),
        },
        include: { category: true },
      });

      sendSuccess(res, serializeProduct(updated));
    } catch (err) {
      next(err);
    }
  }
);

router.delete(
  '/products/:id',
  validate(idParamSchema, 'params'),
  async (req, res, next) => {
    try {
      const merchant = await prisma.merchant.findUnique({
        where: { userId: req.user!.id },
      });
      if (!merchant) {
        throw Errors.badRequest('يرجى إكمال بيانات المتجر أولاً');
      }
      if (!isMerchantSubscriptionActive(merchant)) {
        throw Errors.subscriptionExpired();
      }

      const { id } = req.params as unknown as z.infer<typeof idParamSchema>;
      const existing = await prisma.product.findFirst({
        where: { id, merchantId: merchant.id },
      });
      if (!existing) {
        throw Errors.notFound('المنتج غير موجود');
      }

      await prisma.product.delete({ where: { id } });
      sendSuccess(res, { message: 'تم حذف المنتج بنجاح' });
    } catch (err) {
      next(err);
    }
  }
);

export default router;
