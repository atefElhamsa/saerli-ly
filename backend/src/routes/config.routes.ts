import { Router } from 'express';
import { env } from '../config/env';
import { sendSuccess } from '../utils/response';

const router = Router();

router.get('/public', (_req, res) => {
  sendSuccess(res, {
    otpEnabled: env.ENABLE_OTP,
    adminPhone: env.ADMIN_PHONE,
    adminWhatsapp: env.ADMIN_WHATSAPP,
  });
});

export default router;
