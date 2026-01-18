FROM ghcr.io/cirruslabs/flutter:latest AS builder

WORKDIR /app

# نسخ ملفات المشروع الأساسية
COPY pubspec.yaml pubspec.lock* ./
COPY analysis_options.yaml* ./

# تثبيت المكتبات
RUN flutter pub get

# نسخ جميع ملفات المشروع
COPY lib/ lib/
COPY android/ android/
COPY ios/ ios/
COPY assets/ assets/

# تنظيف وبناء APK
RUN flutter clean
RUN flutter build apk --release --split-per-abi --no-tree-shake-icons --suppress-analytics || flutter build apk --release

# المرحلة النهائية - نسخ APK فقط
FROM alpine:latest

WORKDIR /output

# نسخ ملفات APK من مرحلة البناء
COPY --from=builder /app/build/app/outputs/flutter-apk/*.apk ./

# إضافة معلومات عن الملفات
RUN ls -lh /output/

CMD ["sh", "-c", "echo 'APK files ready in /output/' && ls -lh /output/"]
