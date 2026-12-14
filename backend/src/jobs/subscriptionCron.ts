import cron from 'node-cron';
import { deactivateExpiredMerchants } from '../services/subscription.service';

let scheduledTask: cron.ScheduledTask | null = null;

export function startSubscriptionExpiryCron(): void {
  if (scheduledTask) return;

  // Run daily at midnight (00:00)
  scheduledTask = cron.schedule('0 0 * * *', async () => {
    try {
      const { deactivatedCount, checkedAt } = await deactivateExpiredMerchants();
      console.log(
        `[SubscriptionCron] Checked at ${checkedAt.toISOString()} — deactivated ${deactivatedCount} expired merchants.`
      );
    } catch (error) {
      console.error('[SubscriptionCron] Failed to deactivate expired merchants:', error);
    }
  });

  console.log('[SubscriptionCron] Daily merchant expiry job scheduled (0 0 * * *).');
}

export function stopSubscriptionExpiryCron(): void {
  if (scheduledTask) {
    scheduledTask.stop();
    scheduledTask = null;
  }
}
