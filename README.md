# سعرلي LY (Saerli LY)

منصة ليبية لمقارنة أسعار المواد الغذائية والوصول إلى أرخص العروض المتوفرة لدى المتاجر القريبة.

## هيكل المشروع
يحتوي المشروع على مجلدين رئيسيين فقط:
- `/backend`: الخادم الخلفي بـ Node.js + Express + TypeScript + PostgreSQL (Prisma).
- `/frontend`: تطبيق Flutter للموبايل (مواطن + تاجر) ولوحة تحكم الإدارة (Flutter Web عبر `lib/main_admin.dart`).

---

## 1. تشغيل الخادم الخلفي (`/backend`)

```bash
cd backend
cp .env.example .env
# عدّل DATABASE_URL في .env ليشير إلى قاعدة بيانات PostgreSQL
npm install
npm run prisma:generate
npm run prisma:push
npm run seed
npm run dev
```

### تشغيل اختبارات الخادم الخلفي
```bash
cd backend
npm test
```

### حسابات البذور الافتراضية (Seed)
- **الإدارة (Admin Web):** `0910000000` / `Admin@123456`
- **تاجر مفعل:** `0912222221` / `Merchant@123`
- **تاجر منتهي الاشتراك:** `0912222224` / `Merchant@123`
- **مواطن:** `0921111111` / `Citizen@123`

---

## 2. تشغيل تطبيق الموبايل (`/frontend`)

```bash
cd frontend
flutter pub get
flutter run --dart-define=API_BASE_URL=http://localhost:4000
```

## 3. تشغيل لوحة تحكم الإدارة (`/frontend` - Flutter Web)

```bash
cd frontend
flutter run -d chrome -t lib/main_admin.dart --dart-define=API_BASE_URL=http://localhost:4000
```

### تشغيل الاختبارات والتحليل الساكن للواجهة
```bash
cd frontend
flutter analyze
flutter test
```
