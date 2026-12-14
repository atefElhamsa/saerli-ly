import { describe, expect, it, vi } from 'vitest';
import {
  calculateDaysLeft,
  deactivateExpiredMerchants,
  ExpiryDbClient,
  isMerchantSubscriptionActive,
} from '../src/services/subscription.service';

describe('Subscription Logic & Expiry Cron Job', () => {
  const now = new Date('2026-06-01T12:00:00Z');

  it('calculates daysLeft accurately', () => {
    const in10Days = new Date('2026-06-11T12:00:00Z');
    const in6Hours = new Date('2026-06-01T18:00:00Z');
    const yesterday = new Date('2026-05-31T12:00:00Z');

    expect(calculateDaysLeft(in10Days, now)).toBe(10);
    expect(calculateDaysLeft(in6Hours, now)).toBe(1);
    expect(calculateDaysLeft(yesterday, now)).toBe(0);
    expect(calculateDaysLeft(null, now)).toBe(0);
  });

  it('validates merchant active status against both isActive and subscriptionEnd', () => {
    expect(
      isMerchantSubscriptionActive(
        { isActive: true, subscriptionEnd: new Date('2026-06-10T00:00:00Z') },
        now
      )
    ).toBe(true);

    expect(
      isMerchantSubscriptionActive(
        { isActive: false, subscriptionEnd: new Date('2026-06-10T00:00:00Z') },
        now
      )
    ).toBe(false);

    expect(
      isMerchantSubscriptionActive(
        { isActive: true, subscriptionEnd: new Date('2026-05-30T00:00:00Z') },
        now
      )
    ).toBe(false);

    expect(
      isMerchantSubscriptionActive({ isActive: true, subscriptionEnd: null }, now)
    ).toBe(false);
  });

  it('deactivates expired active merchants in the expiry cron job', async () => {
    const records = [
      { id: 1, isActive: true, subscriptionEnd: new Date('2026-05-31T23:59:59Z') },
      { id: 2, isActive: true, subscriptionEnd: null },
      { id: 3, isActive: true, subscriptionEnd: new Date('2026-06-15T00:00:00Z') },
      { id: 4, isActive: false, subscriptionEnd: new Date('2026-05-01T00:00:00Z') },
    ];

    const mockDb: ExpiryDbClient = {
      merchant: {
        updateMany: vi.fn(async ({ where, data }) => {
          let count = 0;
          for (const rec of records) {
            if (rec.isActive !== where.isActive) continue;
            const expired =
              rec.subscriptionEnd === null ||
              rec.subscriptionEnd.getTime() < now.getTime();
            if (expired) {
              rec.isActive = data.isActive;
              count++;
            }
          }
          return { count };
        }),
      },
    };

    const result = await deactivateExpiredMerchants(mockDb, now);

    expect(mockDb.merchant.updateMany).toHaveBeenCalledTimes(1);
    expect(result.deactivatedCount).toBe(2);
    expect(records[0].isActive).toBe(false);
    expect(records[1].isActive).toBe(false);
    expect(records[2].isActive).toBe(true);
    expect(records[3].isActive).toBe(false);
  });
});
