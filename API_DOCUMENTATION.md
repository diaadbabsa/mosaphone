# توثيق API لتطبيق محاسبة الوسائط

هذا المستند يحتوي على التفاصيل الكاملة لـ API endpoints المطلوبة لعمل التطبيق بشكل كامل.

## Base URL

```
https://your-api-server.com/api
```

يجب تحديث هذا العنوان في ملف `lib/core/services/api_service.dart`

## Authentication Endpoints

### 1. تسجيل الدخول

**Endpoint:** `POST /auth/login`

**Request Body:**
```json
{
  "email": "user@example.com",
  "password": "password123"
}
```

**Success Response (200):**
```json
{
  "success": true,
  "message": "تم تسجيل الدخول بنجاح",
  "data": {
    "id": "user_id_123",
    "email": "user@example.com",
    "name": "اسم المستخدم",
    "token": "jwt_token_here",
    "createdAt": "2024-01-01T00:00:00.000Z"
  }
}
```

**Error Response (401):**
```json
{
  "success": false,
  "message": "البريد الإلكتروني أو كلمة المرور غير صحيحة"
}
```

---

### 2. تسجيل مستخدم جديد

**Endpoint:** `POST /auth/register`

**Request Body:**
```json
{
  "name": "اسم المستخدم",
  "email": "user@example.com",
  "password": "password123"
}
```

**Success Response (201):**
```json
{
  "success": true,
  "message": "تم إنشاء الحساب بنجاح",
  "data": {
    "id": "user_id_123",
    "email": "user@example.com",
    "name": "اسم المستخدم",
    "token": "jwt_token_here",
    "createdAt": "2024-01-01T00:00:00.000Z"
  }
}
```

**Error Response (400):**
```json
{
  "success": false,
  "message": "البريد الإلكتروني مستخدم بالفعل"
}
```

---

## Upload Endpoints

جميع endpoints الرفع تتطلب Authorization header:

```
Authorization: Bearer {token}
```

### 1. رفع صورة

**Endpoint:** `POST /upload/image`

**Content-Type:** `multipart/form-data`

**Form Data:**
- `file` (required): ملف الصورة (jpg, png, gif, etc.)
- `type`: "image" (يتم إرساله تلقائياً)
- أي metadata إضافية (اختياري)

**Success Response (200):**
```json
{
  "success": true,
  "message": "تم رفع الصورة بنجاح",
  "fileUrl": "https://server.com/uploads/images/abc123.jpg",
  "fileId": "abc123",
  "data": {
    "fileName": "abc123.jpg",
    "fileSize": 1024567,
    "mimeType": "image/jpeg",
    "uploadedAt": "2024-01-01T00:00:00.000Z"
  }
}
```

**Error Response (400):**
```json
{
  "success": false,
  "message": "نوع الملف غير مدعوم"
}
```

---

### 2. رفع صوت

**Endpoint:** `POST /upload/audio`

**Content-Type:** `multipart/form-data`

**Form Data:**
- `file` (required): ملف الصوت (m4a, mp3, wav, etc.)
- `type`: "audio" (يتم إرساله تلقائياً)
- أي metadata إضافية (اختياري)

**Success Response (200):**
```json
{
  "success": true,
  "message": "تم رفع الملف الصوتي بنجاح",
  "fileUrl": "https://server.com/uploads/audio/def456.m4a",
  "fileId": "def456",
  "data": {
    "fileName": "def456.m4a",
    "fileSize": 2048567,
    "mimeType": "audio/mp4",
    "duration": 120,
    "uploadedAt": "2024-01-01T00:00:00.000Z"
  }
}
```

---

### 3. رفع فيديو

**Endpoint:** `POST /upload/video`

**Content-Type:** `multipart/form-data`

**Form Data:**
- `file` (required): ملف الفيديو (mp4, mov, avi, etc.)
- `type`: "video" (يتم إرساله تلقائياً)
- أي metadata إضافية (اختياري)

**Success Response (200):**
```json
{
  "success": true,
  "message": "تم رفع الفيديو بنجاح",
  "fileUrl": "https://server.com/uploads/video/ghi789.mp4",
  "fileId": "ghi789",
  "data": {
    "fileName": "ghi789.mp4",
    "fileSize": 10485760,
    "mimeType": "video/mp4",
    "duration": 300,
    "uploadedAt": "2024-01-01T00:00:00.000Z"
  }
}
```

---

### 4. رفع ملف عام

**Endpoint:** `POST /upload`

**Content-Type:** `multipart/form-data`

**Form Data:**
- `file` (required): أي ملف
- `type` (required): نوع الملف (يتم تحديده من التطبيق)
- أي metadata إضافية (اختياري)

**Success Response (200):**
```json
{
  "success": true,
  "message": "تم رفع الملف بنجاح",
  "fileUrl": "https://server.com/uploads/files/jkl012.ext",
  "fileId": "jkl012",
  "data": {
    "fileName": "jkl012.ext",
    "fileSize": 5242880,
    "mimeType": "application/octet-stream",
    "uploadedAt": "2024-01-01T00:00:00.000Z"
  }
}
```

---

## Error Codes

| Status Code | المعنى |
|------------|--------|
| 200 | نجح الطلب |
| 201 | تم الإنشاء بنجاح |
| 400 | خطأ في البيانات المرسلة |
| 401 | غير مصرح - يحتاج تسجيل دخول |
| 403 | ممنوع - ليس لديك صلاحية |
| 404 | الخدمة غير موجودة |
| 413 | حجم الملف كبير جداً |
| 415 | نوع الملف غير مدعوم |
| 500 | خطأ في السيرفر |

---

## ملاحظات التطبيق

### حدود الملفات الموصى بها:
- **الصور:** حتى 10 MB
- **الصوت:** حتى 25 MB
- **الفيديو:** حتى 100 MB

### صيغ الملفات المدعومة:
- **الصور:** JPG, PNG, GIF, WEBP
- **الصوت:** M4A, MP3, WAV, AAC
- **الفيديو:** MP4, MOV, AVI, MKV

### معلومات الأمان:
- جميع الطلبات يجب أن تكون عبر HTTPS
- التوكن يجب أن يكون JWT صالح
- يجب التحقق من صلاحية التوكن في كل طلب
- يُنصح بتطبيق rate limiting لمنع إساءة الاستخدام

---

## مثال على تطبيق الـ API باستخدام Node.js + Express

```javascript
const express = require('express');
const multer = require('multer');
const app = express();

// إعداد Multer لرفع الملفات
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    const type = req.body.type || 'general';
    cb(null, `uploads/${type}/`);
  },
  filename: (req, file, cb) => {
    const uniqueName = Date.now() + '-' + Math.round(Math.random() * 1E9);
    cb(null, uniqueName + '-' + file.originalname);
  }
});

const upload = multer({ 
  storage: storage,
  limits: { fileSize: 100 * 1024 * 1024 } // 100 MB
});

// Middleware للتحقق من التوكن
const authenticateToken = (req, res, next) => {
  const token = req.headers['authorization']?.split(' ')[1];
  
  if (!token) {
    return res.status(401).json({
      success: false,
      message: 'غير مصرح - يحتاج تسجيل دخول'
    });
  }
  
  // TODO: التحقق من صلاحية التوكن
  next();
};

// رفع صورة
app.post('/api/upload/image', authenticateToken, upload.single('file'), (req, res) => {
  if (!req.file) {
    return res.status(400).json({
      success: false,
      message: 'لم يتم إرسال ملف'
    });
  }
  
  res.json({
    success: true,
    message: 'تم رفع الصورة بنجاح',
    fileUrl: `${req.protocol}://${req.get('host')}/uploads/${req.file.filename}`,
    fileId: req.file.filename,
    data: {
      fileName: req.file.originalname,
      fileSize: req.file.size,
      mimeType: req.file.mimetype,
      uploadedAt: new Date().toISOString()
    }
  });
});

// رفع صوت
app.post('/api/upload/audio', authenticateToken, upload.single('file'), (req, res) => {
  // مشابه لرفع الصورة
});

// رفع فيديو
app.post('/api/upload/video', authenticateToken, upload.single('file'), (req, res) => {
  // مشابه لرفع الصورة
});

app.listen(3000, () => {
  console.log('Server running on port 3000');
});
```

---

## الخطوات التالية للربط

1. **إنشاء/تحديث السيرفر:**
   - تطبيق الـ endpoints أعلاه في سيرفرك
   - التأكد من دعم HTTPS
   - تطبيق نظام JWT للمصادقة

2. **تحديث التطبيق:**
   - تحديث `baseUrl` في `api_service.dart`
   - اختبار الاتصال بالسيرفر
   - التأكد من عمل رفع الملفات

3. **الاختبار:**
   - اختبار تسجيل الدخول
   - اختبار رفع كل نوع من الملفات
   - اختبار معالجة الأخطاء

---

تم إعداده بواسطة فريق تطوير تطبيق محاسبة الوسائط
