# بناء APK باستخدام Docker 🐳

هذا الدليل يشرح كيفية بناء APK للتطبيق باستخدام Docker بدون الحاجة لتثبيت Flutter محلياً.

## المتطلبات

- ✅ Docker Desktop مثبت ومشغّل
- ✅ 10 GB مساحة فارغة على الأقل
- ✅ اتصال بالإنترنت

## طريقة البناء

### على Windows:

```bash
# الطريقة السهلة - فقط شغل الملف
build.bat

# أو يدوياً
docker build -t mosaphone-builder .
docker create --name mosaphone-temp mosaphone-builder
docker cp mosaphone-temp:/output/. ./output/
docker rm mosaphone-temp
```

### على Linux/Mac:

```bash
# اجعل السكريبت قابل للتنفيذ (مرة واحدة فقط)
chmod +x build.sh

# شغل السكريبت
./build.sh

# أو يدوياً
docker build -t mosaphone-builder .
docker create --name mosaphone-temp mosaphone-builder
docker cp mosaphone-temp:/output/. ./output/
docker rm mosaphone-temp
```

## ملفات APK الناتجة

بعد اكتمال البناء، ستجد 3 ملفات APK في مجلد `output/`:

### 1. app-arm64-v8a-release.apk
- **الأجهزة:** الأجهزة الحديثة (2016 وما بعد)
- **المعمارية:** 64-bit ARM
- **الحجم:** الأصغر
- **الأداء:** الأفضل
- **الاستخدام:** معظم الأجهزة الحديثة (Samsung, Xiaomi, Huawei, OnePlus, etc.)

### 2. app-armeabi-v7a-release.apk
- **الأجهزة:** الأجهزة القديمة
- **المعمارية:** 32-bit ARM
- **الحجم:** صغير
- **الأداء:** جيد
- **الاستخدام:** الأجهزة القديمة (2015 وما قبل)

### 3. app-x86_64-release.apk
- **الأجهزة:** المحاكيات والأجهزة اللوحية
- **المعمارية:** 64-bit x86
- **الحجم:** متوسط
- **الاستخدام:** محاكيات Android و بعض الأجهزة اللوحية

## أي ملف تستخدم؟

### للاستخدام العام:
استخدم **app-arm64-v8a-release.apk** - يعمل على معظم الأجهزة الحديثة

### لتوزيع واسع:
قم برفع جميع الملفات الثلاثة، أو قم ببناء APK واحد شامل:

```bash
# بدلاً من --split-per-abi استخدم
docker build -t mosaphone-builder-universal --build-arg BUILD_TYPE=universal .
```

## الأوامر المفيدة

### عرض الصور المبنية:
```bash
docker images mosaphone-builder
```

### حذف الصورة:
```bash
docker rmi mosaphone-builder
```

### حذف جميع صور Flutter القديمة:
```bash
docker image prune -a
```

### مسح ذاكرة Docker الكاملة:
```bash
docker system prune -a
```

## استكشاف الأخطاء

### خطأ: "Docker daemon is not running"
- شغّل Docker Desktop
- انتظر حتى يكتمل التشغيل (قد يستغرق دقيقة)

### خطأ: "No space left on device"
- احذف صور Docker القديمة: `docker system prune -a`
- تأكد من وجود 10 GB مساحة فارغة

### خطأ: "COPY failed"
- تأكد من وجود جميع المجلدات (lib, android, ios, assets)
- تأكد من وجود ملف pubspec.yaml

### البناء بطيء جداً
- هذا طبيعي في المرة الأولى (10-30 دقيقة)
- المرات القادمة ستكون أسرع بسبب cache
- تأكد من سرعة الإنترنت جيدة

### APK لا يعمل على الجهاز
- تأكد من تثبيت الملف المناسب للجهاز
- قم بتفعيل "Unknown Sources" في إعدادات الجهاز
- تحقق من أن الجهاز يعمل بـ Android 5.0 أو أحدث

## مقارنة مع البناء المحلي

| الميزة | Docker | محلي |
|-------|--------|------|
| تثبيت Flutter | ❌ غير مطلوب | ✅ مطلوب |
| المساحة | 5-8 GB | 3-5 GB |
| السرعة (أول مرة) | 🐌 بطيء | ⚡ سريع |
| السرعة (متكرر) | ⚡ سريع | ⚡ سريع |
| بيئة نظيفة | ✅ دائماً | ⚠️ متغيرة |
| قابلية النقل | ✅ ممتازة | ⚠️ محدودة |

## نصائح للأداء

1. **استخدم SSD** - البناء أسرع كثيراً على SSD
2. **زيد ذاكرة Docker** - في إعدادات Docker Desktop، زد RAM إلى 4GB+
3. **تجنب VPN** - قد يبطئ تحميل المكتبات
4. **أغلق البرامج الثقيلة** - لتوفير موارد النظام

## البناء للإنتاج

عند البناء للنشر الفعلي:

1. **وقّع APK** - أضف keystore في `android/app/`
2. **حدّث الإصدار** - في `pubspec.yaml`
3. **فعّل ProGuard** - لتصغير الحجم
4. **اختبر** - على أجهزة مختلفة

## الحجم المتوقع

- arm64-v8a: ~25-35 MB
- armeabi-v7a: ~25-30 MB
- x86_64: ~30-40 MB

## المزيد

للمزيد من المعلومات:
- [Docker Documentation](https://docs.docker.com/)
- [Flutter Build Documentation](https://flutter.dev/docs/deployment/android)

---

تم إعداده بعناية لسهولة الاستخدام ✨
