# 📦 بناء التطبيق - Mosaphone Notes

## ⚡ **بناء سريع (Quick Build)**

### **على Windows:**

```powershell
# 1. تنظيف المشروع
flutter clean

# 2. تحميل Dependencies
flutter pub get

# 3. بناء APK (Release)
flutter build apk --release

# 4. النتيجة:
# build/app/outputs/flutter-apk/app-release.apk
```

---

## 🐳 **بناء باستخدام Docker**

### **الخيار 1: استخدام السكريبت الجاهز**

**على Windows (PowerShell):**

```powershell
.\build.bat
```

**على Linux/Mac:**

```bash
chmod +x build.sh
./build.sh
```

---

### **الخيار 2: أوامر Docker يدوياً**

```powershell
# 1. بناء Docker Image
docker build -t mosaphone-builder .

# 2. تشغيل الـ Build
docker run --rm -v ${PWD}:/app mosaphone-builder

# 3. نسخ APK من Container
docker cp <container-id>:/app/build/app/outputs/flutter-apk/app-release.apk ./output/
```

---

## 📱 **أنواع البناء**

### **1. APK عادي (Universal APK)**

```bash
flutter build apk --release
```

- **الحجم:** ~40-50 MB
- **يعمل على:** جميع الأجهزة
- **الموقع:** `build/app/outputs/flutter-apk/app-release.apk`

---

### **2. Split APKs (حسب Architecture)**

```bash
flutter build apk --release --split-per-abi
```

**النتائج:**
- `app-armeabi-v7a-release.apk` (~20 MB) → أجهزة 32-bit القديمة
- `app-arm64-v8a-release.apk` (~25 MB) → أجهزة 64-bit الحديثة ⭐ الأكثر استخداماً
- `app-x86_64-release.apk` (~30 MB) → محاكيات x86

**الفائدة:** حجم أصغر، كل جهاز يحمل APK الخاص به فقط

---

### **3. App Bundle (للنشر على Google Play)**

```bash
flutter build appbundle --release
```

- **الحجم:** ~30-40 MB
- **الموقع:** `build/app/outputs/bundle/release/app-release.aab`
- **الفائدة:** Google Play يوزع APK محسّن لكل جهاز

---

## 🔧 **إعدادات البناء**

### **تعديل اسم التطبيق:**

**Android:** `android/app/src/main/AndroidManifest.xml`

```xml
<application
    android:label="Mosaphone Notes"
    ...
```

**iOS:** `ios/Runner/Info.plist`

```xml
<key>CFBundleDisplayName</key>
<string>Mosaphone Notes</string>
```

---

### **تعديل Package Name:**

**Android:** `android/app/build.gradle`

```gradle
defaultConfig {
    applicationId "com.mosaphone.accounting"
    ...
}
```

---

### **تعديل Version:**

**`pubspec.yaml`:**

```yaml
version: 1.0.0+1
#        ↑     ↑
#    VersionName  VersionCode
```

---

## 🚀 **تثبيت APK على الجهاز**

### **عبر USB:**

```bash
# التثبيت المباشر
flutter install

# أو باستخدام adb
adb install build/app/outputs/flutter-apk/app-release.apk
```

---

### **عبر File Transfer:**

1. انسخ `app-release.apk` إلى الهاتف
2. افتحه من File Manager
3. اسمح بـ "Install from Unknown Sources"
4. اضغط Install

---

## 🐛 **حل المشاكل الشائعة**

### **1. Gradle Build Failed**

```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter build apk
```

---

### **2. MinSdkVersion Error**

**الحل:** `android/app/build.gradle`

```gradle
defaultConfig {
    minSdkVersion 23  // تأكد من 23 أو أعلى
    ...
}
```

---

### **3. Out of Memory Error**

**الحل:** `android/gradle.properties`

```properties
org.gradle.jvmargs=-Xmx4096m -XX:MaxPermSize=512m -XX:+HeapDumpOnOutOfMemoryError -Dfile.encoding=UTF-8
```

---

### **4. Docker Build Slow**

```bash
# استخدام Cache
docker build --build-arg CACHEBUST=$(date +%s) -t mosaphone-builder .

# أو تنظيف Docker
docker system prune -a
```

---

## 📊 **مقارنة أنواع البناء**

| النوع | الحجم | الاستخدام | السرعة |
|-------|-------|-----------|---------|
| Universal APK | ~45 MB | توزيع عام | ⭐⭐⭐ |
| Split APKs | ~25 MB | توزيع محسّن | ⭐⭐⭐⭐ |
| App Bundle | ~35 MB | Google Play | ⭐⭐⭐⭐⭐ |
| Debug APK | ~60 MB | تطوير فقط | ⭐⭐ |

---

## ⚙️ **Build Variants**

### **Debug Build** (للتطوير):

```bash
flutter build apk --debug
```

- حجم أكبر
- يحتوي على Debug Info
- يمكن Hot Reload

---

### **Profile Build** (للأداء):

```bash
flutter build apk --profile
```

- للقياس والتحليل
- يحتوي على Performance Overlay

---

### **Release Build** (للإنتاج):

```bash
flutter build apk --release
```

- مُحسّن بالكامل
- حجم أصغر
- أداء أفضل ⭐

---

## 📝 **ملاحظات**

1. **أول بناء** قد يستغرق 5-10 دقائق
2. **البناءات التالية** أسرع (2-3 دقائق)
3. **Docker Build** يستغرق 10-15 دقيقة
4. **تأكد من** وجود مساحة كافية (2+ GB)
5. **اتصال الإنترنت** مطلوب لتحميل Dependencies

---

## 🎯 **الأمر الموصى به**

```bash
flutter build apk --release --split-per-abi
```

**لماذا؟**
- ✅ حجم أصغر
- ✅ أداء أفضل
- ✅ توافق ممتاز
- ✅ سهل التوزيع

---

**Happy Building! 🚀**
