import 'package:dio/dio.dart';
import 'dart:io';
import 'dart:convert';
import '../models/upload_response.dart';

class ApiService {
  late Dio _dio;
  
  String _baseUrl = 'https://demo.yourdomain.com/api'; // Default
  String? _authToken;

  ApiService({String? baseUrl}) {
    if (baseUrl != null) {
      _baseUrl = baseUrl;
    }
    _initializeDio();
  }

  void _initializeDio() {
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // إضافة Interceptor لتتبع الطلبات والأخطاء
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // إضافة التوكن إذا كان موجوداً
          if (_authToken != null) {
            options.headers['Authorization'] = 'Bearer $_authToken';
          }
          print('🚀 Request: ${options.method} ${options.path}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          print('✅ Response: ${response.statusCode} ${response.requestOptions.path}');
          return handler.next(response);
        },
        onError: (error, handler) {
          print('❌ Error: ${error.message}');
          return handler.next(error);
        },
      ),
    );
  }

  // تعيين التوكن
  void setAuthToken(String token) {
    _authToken = token;
  }

  // إزالة التوكن
  void clearAuthToken() {
    _authToken = null;
  }

  // تحديث Base URL (للـ subdomain)
  void updateBaseUrl(String newBaseUrl) {
    _baseUrl = newBaseUrl;
    _initializeDio();
    // إعادة تعيين التوكن إذا كان موجوداً
    if (_authToken != null) {
      _dio.options.headers['Authorization'] = 'Bearer $_authToken';
    }
  }

  // الحصول على Base URL الحالي
  String get currentBaseUrl => _baseUrl;

  // رفع صورة
  Future<UploadResponse> uploadImage(File imageFile, {Map<String, dynamic>? metadata}) async {
    try {
      final fileName = imageFile.path.split('/').last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          imageFile.path,
          filename: fileName,
        ),
        'type': 'image',
        if (metadata != null) ...metadata,
      });

      final response = await _dio.post(
        '/upload/image',
        data: formData,
        onSendProgress: (sent, total) {
          final progress = (sent / total * 100).toStringAsFixed(0);
          print('📤 Upload Progress: $progress%');
        },
      );

      return UploadResponse.fromJson(response.data);
    } on DioException catch (e) {
      return UploadResponse(
        success: false,
        message: _handleError(e),
      );
    } catch (e) {
      return UploadResponse(
        success: false,
        message: 'حدث خطأ غير متوقع: $e',
      );
    }
  }

  // رفع صوت
  Future<UploadResponse> uploadAudio(File audioFile, {Map<String, dynamic>? metadata}) async {
    try {
      final fileName = audioFile.path.split('/').last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          audioFile.path,
          filename: fileName,
        ),
        'type': 'audio',
        if (metadata != null) ...metadata,
      });

      final response = await _dio.post(
        '/upload/audio',
        data: formData,
        onSendProgress: (sent, total) {
          final progress = (sent / total * 100).toStringAsFixed(0);
          print('📤 Upload Progress: $progress%');
        },
      );

      return UploadResponse.fromJson(response.data);
    } on DioException catch (e) {
      return UploadResponse(
        success: false,
        message: _handleError(e),
      );
    } catch (e) {
      return UploadResponse(
        success: false,
        message: 'حدث خطأ غير متوقع: $e',
      );
    }
  }

  // رفع فيديو
  Future<UploadResponse> uploadVideo(File videoFile, {Map<String, dynamic>? metadata}) async {
    try {
      final fileName = videoFile.path.split('/').last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          videoFile.path,
          filename: fileName,
        ),
        'type': 'video',
        if (metadata != null) ...metadata,
      });

      final response = await _dio.post(
        '/upload/video',
        data: formData,
        onSendProgress: (sent, total) {
          final progress = (sent / total * 100).toStringAsFixed(0);
          print('📤 Upload Progress: $progress%');
        },
      );

      return UploadResponse.fromJson(response.data);
    } on DioException catch (e) {
      return UploadResponse(
        success: false,
        message: _handleError(e),
      );
    } catch (e) {
      return UploadResponse(
        success: false,
        message: 'حدث خطأ غير متوقع: $e',
      );
    }
  }

  // رفع ملف عام
  Future<UploadResponse> uploadFile(
    File file, 
    String fileType, 
    {Map<String, dynamic>? metadata}
  ) async {
    try {
      final fileName = file.path.split('/').last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          file.path,
          filename: fileName,
        ),
        'type': fileType,
        if (metadata != null) ...metadata,
      });

      final response = await _dio.post(
        '/upload',
        data: formData,
        onSendProgress: (sent, total) {
          final progress = (sent / total * 100).toStringAsFixed(0);
          print('📤 Upload Progress: $progress%');
        },
      );

      return UploadResponse.fromJson(response.data);
    } on DioException catch (e) {
      return UploadResponse(
        success: false,
        message: _handleError(e),
      );
    } catch (e) {
      return UploadResponse(
        success: false,
        message: 'حدث خطأ غير متوقع: $e',
      );
    }
  }

  // معالجة الأخطاء
  String _handleError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'انتهت مهلة الاتصال بالسيرفر';
      case DioExceptionType.sendTimeout:
        return 'انتهت مهلة إرسال البيانات';
      case DioExceptionType.receiveTimeout:
        return 'انتهت مهلة استقبال البيانات';
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode == 401) {
          return 'غير مصرح - يرجى تسجيل الدخول';
        } else if (statusCode == 403) {
          return 'ليس لديك صلاحية لهذا الإجراء';
        } else if (statusCode == 404) {
          return 'الخدمة غير موجودة';
        } else if (statusCode == 500) {
          return 'خطأ في السيرفر';
        }
        return 'خطأ في الاستجابة: $statusCode';
      case DioExceptionType.cancel:
        return 'تم إلغاء الطلب';
      case DioExceptionType.connectionError:
        return 'خطأ في الاتصال بالإنترنت';
      default:
        return 'حدث خطأ غير متوقع';
    }
  }

  // تسجيل دخول (للربط المستقبلي)
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  // تسجيل مستخدم جديد (للربط المستقبلي)
  Future<Map<String, dynamic>> register(String email, String password, String name) async {
    try {
      final response = await _dio.post(
        '/auth/register',
        data: {
          'email': email,
          'password': password,
          'name': name,
        },
      );
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  // إرسال note كاملة للسيرفر
  Future<UploadResponse> sendNote(
    String noteId,
    List<Map<String, dynamic>> messages,
    List<File> files,
    {Map<String, dynamic>? metadata}
  ) async {
    try {
      final formData = FormData.fromMap({
        'note_id': noteId,
        'messages': json.encode(messages),
        if (metadata != null) ...metadata,
      });

      // إضافة جميع الملفات
      for (var i = 0; i < files.length; i++) {
        final file = files[i];
        final fileName = file.path.split('/').last;
        formData.files.add(
          MapEntry(
            'files[$i]',
            await MultipartFile.fromFile(
              file.path,
              filename: fileName,
            ),
          ),
        );
      }

      final response = await _dio.post(
        '/notes',
        data: formData,
        onSendProgress: (sent, total) {
          final progress = (sent / total * 100).toStringAsFixed(0);
          print('📤 Upload Progress: $progress%');
        },
      );

      return UploadResponse.fromJson(response.data);
    } on DioException catch (e) {
      return UploadResponse(
        success: false,
        message: _handleError(e),
      );
    } catch (e) {
      return UploadResponse(
        success: false,
        message: 'حدث خطأ غير متوقع: $e',
      );
    }
  }
}
