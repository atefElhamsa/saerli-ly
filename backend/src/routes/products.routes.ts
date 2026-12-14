import { Router } from 'express';
import { z } from 'zod';
import { validate } from '../middleware/validate';
import {
  getPublicProductById,
  searchPublicProducts,
} from '../services/search.service';
import { Errors } from '../utils/errors';
import { buildPaginationMeta, sendSuccess } from '../utils/response';

const router = Router();

const searchQuerySchema = z.object({
  q: z.string().trim().optional(),
  category: z.coerce.number().int().positive().optional(),
  lat: z.coerce.number().min(-90).max(90).optional(),
  lng: z.coerce.number().min(-180).max(180).optional(),
  maxDistance: z.coerce.number().positive().max(1000).optional(),
  sort: z.enum(['price_asc', 'price_desc', 'distance_asc']).default('price_asc'),
  page: z.coerce.number().int().min(1).default(1),
  limit: z.coerce.number().int().min(1).max(50).default(20),
});

const detailQuerySchema = z.object({
  lat: z.coerce.number().min(-90).max(90).optional(),
  lng: z.coerce.number().min(-180).max(180).optional(),
});

const idParamSchema = z.object({
  id: z.coerce.number().int().positive('معرف المنتج غير صالح'),
});

router.get(
  '/search',
  validate(searchQuerySchema, 'query'),
  async (req, res, next) => {
    try {
      const q = req.query as unknown as z.infer<typeof searchQuerySchema>;
      const { items, total } = await searchPublicProducts({
        q: q.q,
        category: q.category,
        lat: q.lat,
        lng: q.lng,
        maxDistance: q.maxDistance,
        sort: q.sort,
        page: q.page,
        limit: q.limit,
      });

      sendSuccess(res, items, 200, buildPaginationMeta(q.page, q.limit, total));
    } catch (err) {
      next(err);
    }
  }
);

router.get(
  '/:id',
  validate(idParamSchema, 'params'),
  validate(detailQuerySchema, 'query'),
  async (req, res, next) => {
    try {
      const { id } = req.params as unknown as z.infer<typeof idParamSchema>;
      const { lat, lng } = req.query as unknown as z.infer<typeof detailQuerySchema>;

      const product = await getPublicProductById(id, lat, lng);
      if (!product) {
        throw Errors.notFound('المنتج غير موجود أو لم يعد متاحاً');
      }

      sendSuccess(res, product);
    } catch (err) {
      next(err);
    }
  }
);

export default router;
