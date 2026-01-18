@echo off
echo ======================================
echo    بناء تطبيق Mosaphone - Docker
echo ======================================
echo.

REM التحقق من وجود Docker
docker --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Docker غير مثبت أو غير مفعل
    echo يرجى تثبيت Docker Desktop من: https://www.docker.com/products/docker-desktop
    pause
    exit /b 1
)

echo 📦 بناء صورة Docker...
echo.

docker build -t mosaphone-builder .

if errorlevel 1 (
    echo.
    echo ❌ فشل بناء صورة Docker
    pause
    exit /b 1
)

echo.
echo ✅ تم بناء الصورة بنجاح!
echo.
echo 📱 استخراج ملفات APK...
echo.

REM إنشاء مجلد للمخرجات
if not exist "output" mkdir output

REM تشغيل Container واستخراج ملفات APK
docker create --name mosaphone-temp mosaphone-builder
docker cp mosaphone-temp:/output/. ./output/
docker rm mosaphone-temp

echo.
echo ✅ تم استخراج ملفات APK بنجاح!
echo.
echo 📂 ملفات APK موجودة في مجلد: output\
echo.
dir /B output\*.apk
echo.
echo ✨ اكتمل البناء بنجاح!
echo.
echo الملفات المتاحة:
echo   - app-arm64-v8a-release.apk (للأجهزة الحديثة 64-bit)
echo   - app-armeabi-v7a-release.apk (للأجهزة القديمة 32-bit)
echo   - app-x86_64-release.apk (للمحاكيات 64-bit)
echo.
pause
