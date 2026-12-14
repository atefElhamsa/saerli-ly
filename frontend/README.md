# سعرلي LY — Flutter Mobile & Web Admin

تطبيق الموبايل (iOS / Android) ولوحة التحكم (Flutter Web) لمنصة **سعرلي LY**.

## المتطلبات
- Flutter SDK `>= 3.47` (Dart `>= 3.10`)
- مفتاح Google Maps API للموبايل (اختياري أثناء التطوير، مطلوب لخرائط الإنتاج)

## إعداد البيئة
انسخ ملف `.env.example` للاسترشاد بمتغيرات `--dart-define`:
```bash
cp .env.example .env
```

## تشغيل تطبيق الموبايل (iOS / Android)
```bash
flutter pub get
flutter run \
  --dart-define=ENV=dev \
  --dart-define=API_BASE_URL=http://localhost:4000
```
> ملاحظة لمحاكي Android: استخدم `http://10.0.2.2:4000` بدلاً من `localhost`.

## تشغيل وبناء لوحة تحكم الإدارة (Flutter Web)
```bash
flutter run -d chrome -t lib/main_admin.dart \
  --dart-define=ENV=dev \
  --dart-define=API_BASE_URL=http://localhost:4000

# لبناء نسخة الإنتاج للويب:
flutter build web -t lib/main_admin.dart --release \
  --dart-define=ENV=prod \
  --dart-define=API_BASE_URL=https://api.example.com
```

## تحديث الأيقونات وشاشة البداية
```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## الاختبارات والتحليل الساكن
```bash
flutter analyze
flutter test
```

## جاهزية المتاجر (App Store & Google Play)
- المعرّف الموحد: `com.saerli.ly`
- لتوقيع إصدار Android، انسخ `android/key.properties.example` إلى `android/key.properties` وأضف ملف keystore الخاص بك (لا ترفع `key.properties` إلى Git).
- لخرائط Google على Android، مرّر `GOOGLE_MAPS_API_KEY` عبر متغير البيئة أثناء البناء.
