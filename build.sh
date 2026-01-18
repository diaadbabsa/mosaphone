#!/bin/bash

echo "🚀 بناء تطبيق Mosaphone باستخدام Docker..."
echo ""

# التحقق من وجود Docker
if ! command -v docker &> /dev/null
then
    echo "❌ Docker غير مثبت. يرجى تثبيت Docker أولاً."
    exit 1
fi

echo "📦 بناء صورة Docker..."
docker build -t mosaphone-builder .

if [ $? -ne 0 ]; then
    echo "❌ فشل بناء صورة Docker"
    exit 1
fi

echo ""
echo "✅ تم بناء الصورة بنجاح!"
echo ""
echo "📱 استخراج ملفات APK..."

# إنشاء مجلد للمخرجات
mkdir -p output

# تشغيل Container واستخراج ملفات APK
docker create --name mosaphone-temp mosaphone-builder
docker cp mosaphone-temp:/output/. ./output/
docker rm mosaphone-temp

echo ""
echo "✅ تم استخراج ملفات APK بنجاح!"
echo ""
echo "📂 ملفات APK موجودة في مجلد: output/"
echo ""
ls -lh output/*.apk
echo ""
echo "✨ اكتمل البناء بنجاح!"
echo ""
echo "الملفات المتاحة:"
echo "  - app-arm64-v8a-release.apk (للأجهزة الحديثة 64-bit)"
echo "  - app-armeabi-v7a-release.apk (للأجهزة القديمة 32-bit)"
echo "  - app-x86_64-release.apk (للمحاكيات 64-bit)"
