import 'dotenv/config';
import bcrypt from 'bcryptjs';
import { PrismaClient, UserRole } from '@prisma/client';

const prisma = new PrismaClient();

async function main() {
  console.log('Seeding سعرلي LY database...');

  const adminName = process.env.SEED_ADMIN_NAME || 'مدير النظام';
  const adminPhone = process.env.SEED_ADMIN_PHONE || '0910000000';
  const adminPassword = process.env.SEED_ADMIN_PASSWORD || 'Admin@123456';
  const adminHash = await bcrypt.hash(adminPassword, 12);

  const admin = await prisma.user.upsert({
    where: { phone: adminPhone },
    update: { name: adminName, role: UserRole.admin },
    create: {
      name: adminName,
      phone: adminPhone,
      passwordHash: adminHash,
      role: UserRole.admin,
    },
  });

  // Sample Citizen
  const citizenHash = await bcrypt.hash('Citizen@123', 12);
  await prisma.user.upsert({
    where: { phone: '0921111111' },
    update: {},
    create: {
      name: 'أحمد الفيتوري',
      phone: '0921111111',
      passwordHash: citizenHash,
      role: UserRole.citizen,
    },
  });

  // Categories
  const categoryNames = [
    'أرز ومعكرونة',
    'زيوت ودهون',
    'ألبان وأجبان',
    'معلبات',
    'سكر وشاي وقهوة',
    'دقيق ومخبوزات',
    'لحوم ودواجن',
    'خضروات وفواكه',
  ];

  const categoriesMap: Record<string, number> = {};
  for (const name of categoryNames) {
    const cat = await prisma.category.upsert({
      where: { name },
      update: {},
      create: { name },
    });
    categoriesMap[name] = cat.id;
  }

  const now = new Date();
  const addDays = (days: number) =>
    new Date(now.getTime() + days * 24 * 60 * 60 * 1000);

  const merchantPassHash = await bcrypt.hash('Merchant@123', 12);

  const merchantsData = [
    {
      ownerName: 'محمد الورفلي',
      phone: '0912222221',
      shopName: 'سوق البركة للمواد الغذائية',
      city: 'طرابلس',
      address: 'شارع الجمهورية، بالقرب من ميدان الشهداء',
      lat: 32.8872,
      lng: 13.1913,
      isActive: true,
      subscriptionEnd: addDays(25),
      note: 'تفعيل اشتراك شهري - مصرف الجمهورية',
    },
    {
      ownerName: 'خالد المصراتي',
      phone: '0912222222',
      shopName: 'مجمع النخيل الغذائي',
      city: 'طرابلس',
      address: 'حي الأندلس، الشارع الرئيسي',
      lat: 32.8752,
      lng: 13.1492,
      isActive: true,
      subscriptionEnd: addDays(5), // Expiring within 7 days!
      note: 'اشتراك تجريبي 30 يوم',
    },
    {
      ownerName: 'سالم العوامي',
      phone: '0912222223',
      shopName: 'متجر الوفاء الاقتصادي',
      city: 'بنغازي',
      address: 'شارع دبي، الفويهات',
      lat: 32.0948,
      lng: 20.0872,
      isActive: true,
      subscriptionEnd: addDays(18),
      note: 'تحويل مصرفي - التجاري الوطني',
    },
    {
      ownerName: 'عبدالله الغرياني',
      phone: '0912222224',
      shopName: 'سوق الساحل التجاري',
      city: 'مصراتة',
      address: 'شارع طرابلس، وسط المدينة',
      lat: 32.3754,
      lng: 15.0925,
      isActive: false,
      subscriptionEnd: addDays(-3), // Expired merchant
      note: 'اشتراك منتهي',
    },
  ];

  const createdMerchants: Array<{ id: number; shopName: string }> = [];

  for (const m of merchantsData) {
    const user = await prisma.user.upsert({
      where: { phone: m.phone },
      update: {},
      create: {
        name: m.ownerName,
        phone: m.phone,
        passwordHash: merchantPassHash,
        role: UserRole.merchant,
      },
    });

    const merchant = await prisma.merchant.upsert({
      where: { userId: user.id },
      update: {
        shopName: m.shopName,
        city: m.city,
        address: m.address,
        lat: m.lat,
        lng: m.lng,
        isActive: m.isActive,
        subscriptionEnd: m.subscriptionEnd,
      },
      create: {
        userId: user.id,
        shopName: m.shopName,
        city: m.city,
        address: m.address,
        lat: m.lat,
        lng: m.lng,
        isActive: m.isActive,
        subscriptionEnd: m.subscriptionEnd,
      },
    });

    const existingSubs = await prisma.subscription.count({
      where: { merchantId: merchant.id },
    });
    if (existingSubs === 0) {
      await prisma.subscription.create({
        data: {
          merchantId: merchant.id,
          startsAt: addDays(-5),
          endsAt: m.subscriptionEnd,
          activatedBy: admin.id,
          note: m.note,
        },
      });
    }

    createdMerchants.push({ id: merchant.id, shopName: merchant.shopName });
  }

  // Only seed products if empty
  const existingProducts = await prisma.product.count();
  if (existingProducts === 0) {
    const [m1, m2, m3, m4] = createdMerchants;

    await prisma.product.createMany({
      data: [
        // Active Merchant 1 (Tripoli center)
        {
          merchantId: m1.id,
          categoryId: categoriesMap['زيوت ودهون'],
          name: 'زيت ذرة عافية',
          price: 12.5,
          unit: 'لتر',
          expiryDate: addDays(180),
          description: 'زيت ذرة نقي للطبخ والقلي عبوة 1 لتر',
        },
        {
          merchantId: m1.id,
          categoryId: categoriesMap['أرز ومعكرونة'],
          name: 'أرز بسمتي هندي فاخر',
          price: 8.75,
          unit: 'كجم',
          expiryDate: addDays(240),
          description: 'أرز بسمتي طويل الحبة درجة أولى',
        },
        {
          merchantId: m1.id,
          categoryId: categoriesMap['معلبات'],
          name: 'معجون طماطم ليبي',
          price: 3.25,
          unit: 'علبة',
          expiryDate: addDays(150),
          description: 'طماطم مركزة عبوة 400 جرام',
        },
        {
          merchantId: m1.id,
          categoryId: categoriesMap['سكر وشاي وقهوة'],
          name: 'شاي أحمر ليبي',
          price: 6.5,
          unit: 'علبة',
          expiryDate: addDays(300),
          description: 'شاي أحمر فاخر وزن 250 جرام',
        },
        {
          merchantId: m1.id,
          categoryId: categoriesMap['دقيق ومخبوزات'],
          name: 'دقيق أبيض ممتاز',
          price: 3.0,
          unit: 'كجم',
          expiryDate: addDays(120),
          description: 'دقيق أبيض ناعم للخبز والحلويات',
        },
        // Expired product (should never appear in citizen search)
        {
          merchantId: m1.id,
          categoryId: categoriesMap['ألبان وأجبان'],
          name: 'حليب مبخر منتهي',
          price: 1.5,
          unit: 'علبة',
          expiryDate: addDays(-5),
          description: 'منتج منتهي الصلاحية للاختبار',
        },

        // Active Merchant 2 (Tripoli Hay Al Andalus)
        {
          merchantId: m2.id,
          categoryId: categoriesMap['زيوت ودهون'],
          name: 'زيت ذرة عافية',
          price: 11.9,
          unit: 'لتر',
          expiryDate: addDays(200),
          description: 'عرض خاص على زيت الذرة الصافي',
        },
        {
          merchantId: m2.id,
          categoryId: categoriesMap['أرز ومعكرونة'],
          name: 'أرز بسمتي هندي فاخر',
          price: 9.2,
          unit: 'كجم',
          expiryDate: addDays(220),
          description: 'أرز بسمتي أبيض ممتاز',
        },
        {
          merchantId: m2.id,
          categoryId: categoriesMap['معلبات'],
          name: 'تونة بالزيت النباتي',
          price: 5.5,
          unit: 'علبة',
          expiryDate: addDays(365),
          description: 'تونة قطع كاملة 160 جرام',
        },
        {
          merchantId: m2.id,
          categoryId: categoriesMap['ألبان وأجبان'],
          name: 'حليب كامل الدسم طويل الأجل',
          price: 4.75,
          unit: 'لتر',
          expiryDate: addDays(90),
          description: 'حليب معقم عبوة 1 لتر',
        },

        // Active Merchant 3 (Benghazi)
        {
          merchantId: m3.id,
          categoryId: categoriesMap['زيوت ودهون'],
          name: 'زيت زيتون بكر ممتاز',
          price: 28.0,
          unit: 'لتر',
          expiryDate: addDays(320),
          description: 'زيت زيتون ليبي معصور على البارد',
        },
        {
          merchantId: m3.id,
          categoryId: categoriesMap['سكر وشاي وقهوة'],
          name: 'سكر أبيض ناعم',
          price: 4.25,
          unit: 'كجم',
          expiryDate: addDays(400),
          description: 'سكر أبيض نقي للاستخدام اليومي',
        },
        {
          merchantId: m3.id,
          categoryId: categoriesMap['معلبات'],
          name: 'معجون طماطم ليبي',
          price: 2.95,
          unit: 'علبة',
          expiryDate: addDays(170),
          description: 'معجون طماطم طبيعي 400 جرام',
        },

        // Inactive/Expired Merchant 4 (Misrata - should be hidden from citizen search)
        {
          merchantId: m4.id,
          categoryId: categoriesMap['دقيق ومخبوزات'],
          name: 'دقيق أبيض ممتاز',
          price: 2.1,
          unit: 'كجم',
          expiryDate: addDays(120),
          description: 'منتج لتاجر غير مفعل يجب ألا يظهر للمواطن',
        },
      ],
    });
  }

  console.log('Seed completed successfully!');
  console.log(`Admin login: ${adminPhone} / ${adminPassword}`);
  console.log('Merchant 1 (Active): 0912222221 / Merchant@123');
  console.log('Merchant 4 (Expired): 0912222224 / Merchant@123');
  console.log('Citizen: 0921111111 / Citizen@123');
}

main()
  .catch((e) => {
    console.error('Seed failed:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
