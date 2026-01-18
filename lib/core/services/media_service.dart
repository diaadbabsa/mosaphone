import 'dart:io';
import 'package:image_picker/image_picker.dart';
// import 'package:record/record.dart';  // تم تعطيله مؤقتاً
import 'package:path_provider/path_provider.dart';

class MediaService {
  final ImagePicker _picker = ImagePicker();
  // final AudioRecorder _recorder = AudioRecorder();  // تم تعطيله مؤقتاً

  // التقاط صورة من الكاميرا
  Future<File?> captureImage() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );
      
      if (photo != null) {
        return File(photo.path);
      }
      return null;
    } catch (e) {
      print('❌ Error capturing image: $e');
      return null;
    }
  }

  // اختيار صورة من المعرض
  Future<File?> pickImage() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      
      if (photo != null) {
        return File(photo.path);
      }
      return null;
    } catch (e) {
      print('❌ Error picking image: $e');
      return null;
    }
  }

  // اختيار صور متعددة من المعرض
  Future<List<File>?> pickMultipleImages() async {
    try {
      final List<XFile> photos = await _picker.pickMultiImage(
        imageQuality: 85,
      );
      
      if (photos.isNotEmpty) {
        return photos.map((photo) => File(photo.path)).toList();
      }
      return null;
    } catch (e) {
      print('❌ Error picking multiple images: $e');
      return null;
    }
  }

  // تصوير فيديو
  Future<File?> captureVideo() async {
    try {
      final XFile? video = await _picker.pickVideo(
        source: ImageSource.camera,
        maxDuration: const Duration(minutes: 5),
      );
      
      if (video != null) {
        return File(video.path);
      }
      return null;
    } catch (e) {
      print('❌ Error capturing video: $e');
      return null;
    }
  }

  // اختيار فيديو من المعرض
  Future<File?> pickVideo() async {
    try {
      final XFile? video = await _picker.pickVideo(
        source: ImageSource.gallery,
      );
      
      if (video != null) {
        return File(video.path);
      }
      return null;
    } catch (e) {
      print('❌ Error picking video: $e');
      return null;
    }
  }

  // بدء تسجيل الصوت - معطل مؤقتاً
  Future<bool> startRecording() async {
    print('⚠️ Audio recording is temporarily disabled');
    return false;
  }

  // إيقاف تسجيل الصوت - معطل مؤقتاً
  Future<File?> stopRecording() async {
    return null;
  }

  // التحقق من حالة التسجيل - معطل مؤقتاً
  Future<bool> isRecording() async {
    return false;
  }

  // إلغاء التسجيل - معطل مؤقتاً
  Future<void> cancelRecording() async {
    // No-op
  }

  // التخلص من الموارد - معطل مؤقتاً
  Future<void> dispose() async {
    // No-op
  }
}
