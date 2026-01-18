import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  // طلب إذن الكاميرا
  Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  // طلب إذن الميكروفون
  Future<bool> requestMicrophonePermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  // طلب إذن الوصول للصور
  Future<bool> requestPhotosPermission() async {
    final status = await Permission.photos.request();
    return status.isGranted;
  }

  // طلب إذن التخزين (للأندرويد الأقدم)
  Future<bool> requestStoragePermission() async {
    final status = await Permission.storage.request();
    return status.isGranted;
  }

  // طلب إذن الفيديو
  Future<bool> requestVideoPermission() async {
    final status = await Permission.videos.request();
    return status.isGranted;
  }

  // طلب جميع الأذونات المطلوبة
  Future<Map<String, bool>> requestAllPermissions() async {
    final results = <String, bool>{};
    
    results['camera'] = await requestCameraPermission();
    results['microphone'] = await requestMicrophonePermission();
    results['photos'] = await requestPhotosPermission();
    
    return results;
  }

  // فحص حالة إذن الكاميرا
  Future<bool> isCameraGranted() async {
    return await Permission.camera.isGranted;
  }

  // فحص حالة إذن الميكروفون
  Future<bool> isMicrophoneGranted() async {
    return await Permission.microphone.isGranted;
  }

  // فحص حالة إذن الصور
  Future<bool> isPhotosGranted() async {
    return await Permission.photos.isGranted;
  }

  // فتح إعدادات التطبيق
  Future<void> openAppSettings() async {
    await openAppSettings();
  }
}
