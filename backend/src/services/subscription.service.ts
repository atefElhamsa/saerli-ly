import { PrismaClient } from '@prisma/client';
import { prisma as defaultPrisma } from '../config/prisma';
import { Errors } from '../utils/errors';

export function calculateDaysLeft(
  subscriptionEnd: Date | null | undefined,
  now: Date = new Date()
): number {
  if (!subscriptionEnd) return 0;
  const diffMs = subscriptionEnd.getTime() - now.getTime();
  if (diffMs <= 0) return 0;
  return Math.ceil(diffMs / (1000 * 60 * 60 * 24));
}

export function isMerchantSubscriptionActive(
  merchant: { isActive: boolean; subscriptionEnd: Date | null },
  now: Date = new Date()
): boolean {
  if (!merchant.isActive) return false;
  if (!merchant.subscriptionEnd) return false;
  return merchant.subscriptionEnd.getTime() > now.getTime();
}

export async function activateMerchantSubscription(params: {
  merchantId: number;
  adminUserId: number;
  days: number;
  note?: string;
  renew?: boolean;
  db?: PrismaClient;
  now?: Date;
}) {
  const {
    merchantId,
    adminUserId,
    days,
    note,
    renew = false,
    db = defaultPrisma,
    now = new Date(),
  } = params;

  const merchant = await db.merchant.findUnique({ where: { id: merchantId } });
  if (!merchant) {
    throw Errors.notFound('التاجر غير موجود');
  }

  const baseDate =
    renew &&
    merchant.isActive &&
    merchant.subscriptionEnd &&
    merchant.subscriptionEnd.getTime() > now.getTime()
      ? merchant.subscriptionEnd
      : now;

  const startsAt = now;
  const endsAt = new Date(baseDate.getTime() + days * 24 * 60 * 60 * 1000);

  const [updatedMerchant, subscription] = await db.$transaction([
    db.merchant.update({
      where: { id: merchantId },
      data: {
        isActive: true,
        subscriptionEnd: endsAt,
      },
    }),
    db.subscription.create({
      data: {
        merchantId,
        startsAt,
        endsAt,
        activatedBy: adminUserId,
        note: note?.trim() || (renew ? `تجديد لمدة ${days} يوم` : `تفعيل لمدة ${days} يوم`),
      },
    }),
  ]);

  return {
    merchant: updatedMerchant,
    subscription,
    daysLeft: calculateDaysLeft(endsAt, now),
  };
}

export async function deactivateMerchantSubscription(params: {
  merchantId: number;
  db?: PrismaClient;
}) {
  const { merchantId, db = defaultPrisma } = params;
  const merchant = await db.merchant.findUnique({ where: { id: merchantId } });
  if (!merchant) {
    throw Errors.notFound('التاجر غير موجود');
  }

  return db.merchant.update({
    where: { id: merchantId },
    data: { isActive: false },
  });
}

export interface ExpiryDbClient {
  merchant: {
    updateMany: (args: {
      where: {
        isActive: boolean;
        OR: Array<{ subscriptionEnd: { lt: Date } } | { subscriptionEnd: null }>;
      };
      data: { isActive: boolean };
    }) => Promise<{ count: number }>;
  };
}

/**
 * Deactivates all active merchants whose subscription_end has passed (or is null).
 * Returns the count of deactivated merchants.
 */
export async function deactivateExpiredMerchants(
  db: ExpiryDbClient = defaultPrisma,
  now: Date = new Date()
): Promise<{ deactivatedCount: number; checkedAt: Date }> {
  const result = await db.merchant.updateMany({
    where: {
      isActive: true,
      OR: [{ subscriptionEnd: { lt: now } }, { subscriptionEnd: null }],
    },
    data: {
      isActive: false,
    },
  });

  return {
    deactivatedCount: result.count,
    checkedAt: now,
  };
}
