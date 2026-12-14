import { Router } from 'express';
import { z } from 'zod';
import { prisma } from '../config/prisma';
import { authenticate } from '../middleware/auth';
import { validate } from '../middleware/validate';
import { Errors } from '../utils/errors';
import { signAccessToken } from '../utils/jwt';
import { sendSuccess } from '../utils/response';

const router = Router();

const selectRoleSchema = z.object({
  role: z.enum(['citizen', 'merchant'], {
    errorMap: () => ({ message: 'يرجى اختيار نوع الحساب: مواطن أو تاجر' }),
  }),
});

router.patch(
  '/me/role',
  authenticate,
  validate(selectRoleSchema),
  async (req, res, next) => {
    try {
      const currentUser = await prisma.user.findUnique({
        where: { id: req.user!.id },
      });

      if (!currentUser) {
        throw Errors.notFound('المستخدم غير موجود');
      }

      if (currentUser.role !== null) {
        throw Errors.conflict('تم تحديد نوع الحساب مسبقاً ولا يمكن تغييره');
      }

      const updated = await prisma.user.update({
        where: { id: currentUser.id },
        data: { role: req.body.role },
        include: { merchant: true },
      });

      const accessToken = signAccessToken(updated.id, updated.role);

      sendSuccess(res, {
        user: {
          id: updated.id,
          name: updated.name,
          phone: updated.phone,
          role: updated.role,
          createdAt: updated.createdAt.toISOString(),
          merchant: updated.merchant,
        },
        accessToken,
      });
    } catch (err) {
      next(err);
    }
  }
);

export default router;
