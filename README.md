# تطبيق محاسبة الوسائط (Mosaphone Accounting)

تطبيق Flutter لالتقاط ورفع الوسائط (صور، صوت، فيديو) وإرسالها لسيرفر المحاسبة.

## الميزات الرئيسية

### 📸 التقاط ورفع الصور
- التقاط صور مباشرة من الكاميرا
- اختيار صور من معرض الصور
- رفع الصور للسيرفر بجودة محسّنة

### 🎥 تصوير ورفع الفيديو
- تصوير فيديو مباشر (حد أقصى 5 دقائق)
- اختيار فيديو من المعرض
- رفع الفيديو للسيرفر مع مؤشر التقدم

### 🎤 تسجيل ورفع الصوت
- تسجيل صوتي بجودة عالية (AAC, 128kbps, 44.1kHz)
- واجهة بسيطة للتحكم في التسجيل
- رفع التسجيلات الصوتية للسيرفر

### 🔐 نظام المصادقة
- بنية أساسية جاهزة لنظام تسجيل الدخول
- تخزين آمن لبيانات المستخدم محلياً
- جاهزة للربط بـ API السيرفر

### 🎨 تصميم عصري
- واجهة مستخدم جميلة بألوان Teal/Cyan
- تصميم متجاوب يعمل على جميع أحجام الشاشات
- دعم كامل للغة العربية (RTL)

## البنية المعمارية

```
lib/
├── core/
│   ├── models/           # نماذج البيانات
│   │   ├── user_model.dart
│   │   └── upload_response.dart
│   ├── services/         # الخدمات الأساسية
│   │   ├── api_service.dart
│   │   ├── auth_service.dart
│   │   ├── media_service.dart
│   │   ├── permission_service.dart
│   │   └── storage_service.dart
│   └── theme/           # الثيم والألوان
│       └── app_theme.dart
├── screens/             # الشاشات
│   ├── home_screen.dart
│   ├── login_screen.dart
│   ├── register_screen.dart
│   └── media_capture_screen.dart
└── main.dart           # نقطة البداية
```

## المتطلبات

- Flutter SDK 3.0.0 أو أحدث
- Dart SDK 3.0.0 أو أحدث
- Android Studio / Xcode للتطوير على الأندرويد / iOS

## التثبيت والإعداد

### 1. تثبيت المكتبات

```bash
flutter pub get
```

### 2. إعداد عنوان API

في ملف `lib/core/services/api_service.dart`، قم بتحديث عنوان السيرفر:

```dart
static const String baseUrl = 'https://your-api-server.com/api';
```

### 3. تشغيل التطبيق

```bash
# على الأندرويد
flutter run

# على iOS
flutter run -d ios

# بناء APK للأندرويد
flutter build apk --release

# بناء IPA لـ iOS
flutter build ios --release
```

## API Endpoints المتوقعة

التطبيق يتوقع وجود الـ endpoints التالية في السيرفر:

### رفع الملفات
- `POST /api/upload/image` - رفع صورة
- `POST /api/upload/audio` - رفع ملف صوتي
- `POST /api/upload/video` - رفع فيديو
- `POST /api/upload` - رفع ملف عام

### المصادقة (اختياري - للربط المستقبلي)
- `POST /api/auth/login` - تسجيل الدخول
- `POST /api/auth/register` - تسجيل مستخدم جديد

### صيغة الطلب لرفع الملف

```
Content-Type: multipart/form-data

Body:
- file: (binary)
- type: "image" | "audio" | "video"
- [أي metadata إضافية]
```

### صيغة الاستجابة المتوقعة

```json
{
  "success": true,
  "message": "تم رفع الملف بنجاح",
  "fileUrl": "https://server.com/uploads/file.jpg",
  "fileId": "123456",
  "data": {
    // أي بيانات إضافية
  }
}
```

## الأذونات المطلوبة

### Android
- `CAMERA` - للوصول للكاميرا
- `RECORD_AUDIO` - لتسجيل الصوت
- `READ_MEDIA_IMAGES` - لقراءة الصور
- `READ_MEDIA_VIDEO` - لقراءة الفيديو
- `INTERNET` - للاتصال بالإنترنت

### iOS
- `NSCameraUsageDescription` - الوصول للكاميرا
- `NSMicrophoneUsageDescription` - الوصول للميكروفون
- `NSPhotoLibraryUsageDescription` - الوصول لمكتبة الصور

## المكتبات المستخدمة

- **image_picker** - لالتقاط واختيار الصور والفيديو
- **camera** - للتحكم المتقدم في الكاميرا
- **record** - لتسجيل الصوت
- **dio** - للتواصل مع API ورفع الملفات
- **provider** - لإدارة الحالة
- **shared_preferences** - لتخزين البيانات محلياً
- **permission_handler** - لإدارة الأذونات
- **path_provider** - للوصول لمجلدات النظام

## ملاحظات مهمة

### 1. نظام المصادقة
حالياً نظام المصادقة يعمل بشكل مؤقت (mock) ولا يتصل بـ API حقيقي. لتفعيل المصادقة الحقيقية:
- قم بتطبيق API endpoints للـ login و register
- حدث الدوال في `lib/core/services/auth_service.dart`
- حدث الدوال في `lib/core/services/api_service.dart`

### 2. رفع الملفات
التطبيق جاهز لرفع الملفات إلى أي سيرفر يدعم `multipart/form-data`. فقط قم بتحديث `baseUrl` في `api_service.dart`.

### 3. معالجة الأخطاء
التطبيق يحتوي على معالجة شاملة للأخطاء بما في ذلك:
- أخطاء الاتصال بالإنترنت
- انتهاء المهلة
- أخطاء السيرفر (401, 403, 404, 500)
- أخطاء الأذونات

## التخصيص

### تغيير الألوان
في ملف `lib/core/theme/app_theme.dart`، يمكنك تعديل الألوان الأساسية:

```dart
static const Color primaryTeal = Color(0xFF00BCD4);
static const Color primaryTealDark = Color(0xFF0097A7);
static const Color accentCyan = Color(0xFF00E5FF);
```

### تغيير حد الفيديو الأقصى
في ملف `lib/core/services/media_service.dart`:

```dart
maxDuration: const Duration(minutes: 5), // غير هذا حسب حاجتك
```

### تغيير جودة تسجيل الصوت
في ملف `lib/core/services/media_service.dart`:

```dart
const RecordConfig(
  encoder: AudioEncoder.aacLc,
  bitRate: 128000,      // جودة البت
  sampleRate: 44100,    // معدل العينة
)
```

## الدعم

للمشاكل أو الاستفسارات، يرجى فتح issue في المستودع.

## الترخيص

هذا المشروع مفتوح المصدر ومتاح للاستخدام الحر.

---

تم البناء بـ ❤️ باستخدام Flutter
