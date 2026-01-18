# دليل البدء السريع ⚡

هذا دليل مختصر للبدء بتشغيل التطبيق في أقل من 5 دقائق.

## المتطلبات الأساسية

- ✅ Flutter SDK 3.0.0 أو أحدث مثبت
- ✅ Android Studio أو Xcode (حسب المنصة)
- ✅ جهاز أو محاكي للاختبار

## خطوات التشغيل

### 1️⃣ تثبيت المكتبات

```bash
flutter pub get
```

### 2️⃣ التحقق من البيئة

```bash
flutter doctor
```

تأكد من عدم وجود أخطاء حرجة (علامات ✗ حمراء).

### 3️⃣ تشغيل التطبيق

**على Android:**
```bash
flutter run
```

**على iOS (macOS فقط):**
```bash
flutter run -d ios
```

**اختيار جهاز محدد:**
```bash
# عرض الأجهزة المتاحة
flutter devices

# تشغيل على جهاز محدد
flutter run -d <device-id>
```

## 🧪 اختبار التطبيق

### تسجيل الدخول التجريبي

التطبيق حالياً لا يتطلب بيانات صحيحة - يمكنك إدخال أي بريد إلكتروني وكلمة مرور:

- **البريد:** `test@test.com`
- **كلمة المرور:** `123456`

### تجربة الميزات

بعد تسجيل الدخول، جرب:

1. **📸 التقاط صورة** - ستفتح الكاميرا مباشرة
2. **🎤 تسجيل صوتي** - اضغط على زر بدء التسجيل
3. **🎥 تصوير فيديو** - تصوير حتى 5 دقائق
4. **🖼️ اختيار من المعرض** - اختر صور أو فيديوهات موجودة

### ⚠️ ملاحظة مهمة

عند رفع الملفات، ستحصل على خطأ لأن السيرفر غير متصل بعد. هذا طبيعي! 

## 🔧 الإعداد للإنتاج

### تحديث عنوان API

في ملف `lib/core/services/api_service.dart`:

```dart
static const String baseUrl = 'https://your-api-server.com/api';
```

غير `your-api-server.com` إلى عنوان سيرفرك الفعلي.

### بناء APK للأندرويد

```bash
# APK عادي
flutter build apk

# APK مقسّم حسب البنية (حجم أصغر)
flutter build apk --split-per-abi

# الملف الناتج في:
# build/app/outputs/flutter-apk/app-release.apk
```

### بناء AAB للنشر على Google Play

```bash
flutter build appbundle

# الملف الناتج في:
# build/app/outputs/bundle/release/app-release.aab
```

### بناء IPA لـ iOS

```bash
flutter build ios --release

# ثم افتح Xcode لإكمال عملية الأرشفة والتوقيع
open ios/Runner.xcworkspace
```

## 🎨 التخصيص السريع

### تغيير الألوان

في `lib/core/theme/app_theme.dart`:

```dart
static const Color primaryTeal = Color(0xFF00BCD4);    // اللون الأساسي
static const Color accentCyan = Color(0xFF00E5FF);     // اللون الثانوي
```

### تغيير اسم التطبيق

**Android:** `android/app/src/main/AndroidManifest.xml`
```xml
android:label="اسم التطبيق الجديد"
```

**iOS:** `ios/Runner/Info.plist`
```xml
<key>CFBundleDisplayName</key>
<string>اسم التطبيق الجديد</string>
```

## 🐛 حل المشاكل الشائعة

### "Pub get failed"

```bash
flutter clean
flutter pub get
```

### "No devices found"

```bash
# للأندرويد - تأكد من تفعيل USB Debugging
adb devices

# لـ iOS - تأكد من تثبيت Xcode Command Line Tools
xcode-select --install
```

### "Permission denied"

تأكد من إضافة الأذونات في:
- **Android:** `android/app/src/main/AndroidManifest.xml` ✅ (تم بالفعل)
- **iOS:** `ios/Runner/Info.plist` ✅ (تم بالفعل)

### الكاميرا لا تعمل في المحاكي

المحاكيات قد لا تدعم الكاميرا الحقيقية. جرب على جهاز فعلي أو فعّل الكاميرا الافتراضية في إعدادات المحاكي.

## 📚 موارد إضافية

- 📖 [README الكامل](README.md)
- 🔌 [توثيق API](API_DOCUMENTATION.md)
- 💻 [Flutter Documentation](https://flutter.dev/docs)

## 🆘 الحصول على المساعدة

إذا واجهت مشكلة:

1. تحقق من `flutter doctor`
2. راجع قسم حل المشاكل أعلاه
3. ابحث عن الخطأ في [Flutter Issues](https://github.com/flutter/flutter/issues)
4. افتح issue في مستودع المشروع

---

**نصيحة:** احفظ هذا الملف كمرجع سريع! 📌

تم البناء بـ ❤️ باستخدام Flutter
