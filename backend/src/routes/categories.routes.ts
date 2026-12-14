import { Router } from 'express';
import { prisma } from '../config/prisma';
import { sendSuccess } from '../utils/response';

const router = Router();

router.get('/', async (_req, res, next) => {
  try {
    const categories = await prisma.category.findMany({
      orderBy: { id: 'asc' },
    });
    sendSuccess(res, categories);
  } catch (err) {
    next(err);
  }
});

export default router;
