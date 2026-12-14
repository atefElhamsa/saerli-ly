import { Router } from 'express';
import { authenticate, requireRole } from '../middleware/auth';
import { imageUpload, saveUploadedImage } from '../services/storage.service';
import { Errors } from '../utils/errors';
import { sendSuccess } from '../utils/response';

const router = Router();

router.post(
  '/image',
  authenticate,
  requireRole('merchant', 'admin'),
  imageUpload.single('image'),
  async (req, res, next) => {
    try {
      if (!req.file) {
        throw Errors.badRequest('يرجى اختيار صورة للرفع');
      }
      const imageUrl = await saveUploadedImage(req.file);
      sendSuccess(res, { imageUrl }, 201);
    } catch (err) {
      next(err);
    }
  }
);

export default router;
