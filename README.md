# News Application

تطبيق أخبار مبني بـ Flutter ومجهز ليعمل على iPhone وAndroid بعد توليد مجلدات المنصات باستخدام Flutter SDK.

## ما الموجود الآن

- هيكل مشروع Flutter أساسي داخل `lib/` و`test/`
- واجهة أخبار عربية متعددة الصفحات
- صفحة تفاصيل للمقال
- قائمة محفوظات محلية داخل الواجهة
- سكربت آمن لتوليد مجلدات `ios/` و`android/` دون فقدان الملفات المخصصة

## المتطلبات

1. تثبيت Flutter SDK
2. تثبيت Xcode لتشغيل iPhone/iOS
3. تثبيت Android Studio أو Android SDK لتشغيل Android

## تهيئة المشروع

بعد تثبيت Flutter، شغّل من جذر المشروع:

```bash
./scripts/prepare_flutter_platforms.sh
flutter pub get
```

## التشغيل

```bash
flutter run -d ios
```

أو:

```bash
flutter run -d android
```

## ملاحظات

- هذا المستودع بُني في بيئة لا تحتوي على Flutter SDK، لذلك لم أتمكن من تنفيذ `flutter pub get` أو `flutter run` محليًا.
- سكربت التهيئة يحفظ ملفات `lib/` و`test/` وملفات الإعداد قبل تشغيل `flutter create` ثم يعيدها بعد الانتهاء.

