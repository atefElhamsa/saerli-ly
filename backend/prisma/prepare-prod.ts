import 'dotenv/config';
import bcrypt from 'bcryptjs';
import fs from 'fs';
import path from 'path';
import { PrismaClient, UserRole } from '@prisma/client';

const prisma = new PrismaClient();

const DEFAULT_CATEGORIES = [
  'أرز ومعكرونة',
  'زيوت ودهون',
  'ألبان وأجبان',
  'معلبات',
  'سكر وشاي وقهوة',
  'دقيق ومخبوزات',
  'لحوم ودواجن',
  'خضروات وفواكه',
];

async function main() {
  console.log('Cleaning demo data for production handoff...');

  await prisma.$transaction([
    prisma.subscription.deleteMany(),
    prisma.product.deleteMany(),
    prisma.merchant.deleteMany(),
    prisma.refreshToken.deleteMany(),
    prisma.user.deleteMany({
      where: {
        OR: [{ role: { not: UserRole.admin } }, { role: null }],
      },
    }),
  ]);

  await prisma.$executeRawUnsafe(
    'ALTER SEQUENCE subscriptions_id_seq RESTART WITH 1;'
  );
  await prisma.$executeRawUnsafe(
    'ALTER SEQUENCE products_id_seq RESTART WITH 1;'
  );
  await prisma.$executeRawUnsafe(
    'ALTER SEQUENCE merchants_id_seq RESTART WITH 1;'
  );
  await prisma.$executeRawUnsafe(
    'ALTER SEQUENCE refresh_tokens_id_seq RESTART WITH 1;'
  );

  // Ensure admin account exists
  const adminName = process.env.SEED_ADMIN_NAME || 'مدير النظام';
  const adminPhone = process.env.SEED_ADMIN_PHONE || '0910000000';
  const adminPassword = process.env.SEED_ADMIN_PASSWORD || 'Admin@123456';
  const adminHash = await bcrypt.hash(adminPassword, 12);

  await prisma.user.upsert({
    where: { phone: adminPhone },
    update: { name: adminName, role: UserRole.admin },
    create: {
      name: adminName,
      phone: adminPhone,
      passwordHash: adminHash,
      role: UserRole.admin,
    },
  });

  // Ensure core categories exist
  for (const name of DEFAULT_CATEGORIES) {
    await prisma.category.upsert({
      where: { name },
      update: {},
      create: { name },
    });
  }

  // Clean uploaded test files while preserving .gitkeep
  const uploadDir = path.resolve(process.cwd(), process.env.UPLOAD_DIR || 'uploads');
  if (fs.existsSync(uploadDir)) {
    for (const entry of fs.readdirSync(uploadDir)) {
      if (entry === '.gitkeep') continue;
      fs.rmSync(path.join(uploadDir, entry), { recursive: true, force: true });
    }
  }

  console.log('Database cleaned for delivery (Admin + core categories preserved).');
}

main()
  .catch((e) => {
    console.error('Cleanup failed:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
