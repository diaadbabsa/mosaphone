import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../models/note_message.dart';

class FileStorageService {
  static final FileStorageService instance = FileStorageService._internal();
  
  FileStorageService._internal();

  // المجلدات الرئيسية
  static const String _imagesFolder = 'images';
  static const String _videosFolder = 'videos';
  static const String _audiosFolder = 'audios';

  // الحصول على المجلد الجذر للتخزين
  Future<Directory> get _rootDirectory async {
    // التخزين الداخلي الخاص بالتطبيق
    // Android: /data/data/com.mosaphone.accounting/files/
    final appDir = await getApplicationDocumentsDirectory();
    return appDir;
  }

  // إنشاء المجلدات الفرعية
  Future<void> initializeDirectories() async {
    final root = await _rootDirectory;
    
    final dirs = [
      Directory(path.join(root.path, _imagesFolder)),
      Directory(path.join(root.path, _videosFolder)),
      Directory(path.join(root.path, _audiosFolder)),
    ];

    for (final dir in dirs) {
      if (!await dir.exists()) {
        await dir.create(recursive: true);
        debugPrint('📁 Created directory: ${dir.path}');
      }
    }

    debugPrint('✅ Storage directories initialized');
  }

  // الحصول على المجلد حسب نوع الرسالة
  Future<Directory> _getDirectoryForType(MessageType type) async {
    final root = await _rootDirectory;
    
    String folderName;
    switch (type) {
      case MessageType.image:
        folderName = _imagesFolder;
        break;
      case MessageType.video:
        folderName = _videosFolder;
        break;
      case MessageType.audio:
        folderName = _audiosFolder;
        break;
      default:
        throw Exception('Unsupported message type for file storage: $type');
    }

    final dir = Directory(path.join(root.path, folderName));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    return dir;
  }

  // حفظ ملف مع إعادة تسمية منظمة
  Future<String> saveFile({
    required String sourceFilePath,
    required String noteId,
    required String messageId,
    required MessageType type,
  }) async {
    try {
      final sourceFile = File(sourceFilePath);
      
      if (!await sourceFile.exists()) {
        throw Exception('Source file does not exist: $sourceFilePath');
      }

      // الحصول على المجلد المناسب
      final targetDir = await _getDirectoryForType(type);

      // إنشاء اسم ملف منظم: note_{noteId}_msg_{messageId}.ext
      final extension = path.extension(sourceFilePath);
      final fileName = 'note_${noteId}_msg_$messageId$extension';
      final targetPath = path.join(targetDir.path, fileName);

      // نسخ الملف
      final targetFile = await sourceFile.copy(targetPath);

      debugPrint('✅ File saved: ${targetFile.path}');
      return targetFile.path;
    } catch (e) {
      debugPrint('❌ Error saving file: $e');
      rethrow;
    }
  }

  // نسخ ملف من path مؤقت إلى التخزين الدائم
  Future<String> copyFileToStorage({
    required String tempFilePath,
    required String noteId,
    required String messageId,
    required MessageType type,
  }) async {
    return await saveFile(
      sourceFilePath: tempFilePath,
      noteId: noteId,
      messageId: messageId,
      type: type,
    );
  }

  // حذف ملف
  Future<bool> deleteFile(String filePath) async {
    try {
      final file = File(filePath);
      
      if (await file.exists()) {
        await file.delete();
        debugPrint('🗑️ File deleted: $filePath');
        return true;
      } else {
        debugPrint('⚠️ File not found for deletion: $filePath');
        return false;
      }
    } catch (e) {
      debugPrint('❌ Error deleting file: $e');
      return false;
    }
  }

  // حذف جميع ملفات نوت معينة
  Future<int> deleteNoteFiles(String noteId) async {
    int deletedCount = 0;
    
    try {
      final root = await _rootDirectory;
      final pattern = 'note_${noteId}_msg_';

      final folders = [_imagesFolder, _videosFolder, _audiosFolder];

      for (final folderName in folders) {
        final dir = Directory(path.join(root.path, folderName));
        
        if (await dir.exists()) {
          final files = await dir.list().toList();
          
          for (final file in files) {
            if (file is File && path.basename(file.path).startsWith(pattern)) {
              await file.delete();
              deletedCount++;
            }
          }
        }
      }

      debugPrint('🗑️ Deleted $deletedCount files for note $noteId');
    } catch (e) {
      debugPrint('❌ Error deleting note files: $e');
    }

    return deletedCount;
  }

  // التحقق من وجود ملف
  Future<bool> fileExists(String filePath) async {
    try {
      final file = File(filePath);
      return await file.exists();
    } catch (e) {
      return false;
    }
  }

  // الحصول على حجم ملف
  Future<int?> getFileSize(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        return await file.length();
      }
    } catch (e) {
      debugPrint('❌ Error getting file size: $e');
    }
    return null;
  }

  // حساب إجمالي حجم الملفات المخزنة
  Future<int> getTotalStorageSize() async {
    int totalSize = 0;

    try {
      final root = await _rootDirectory;
      final folders = [_imagesFolder, _videosFolder, _audiosFolder];

      for (final folderName in folders) {
        final dir = Directory(path.join(root.path, folderName));
        
        if (await dir.exists()) {
          final files = await dir.list().toList();
          
          for (final file in files) {
            if (file is File) {
              final size = await file.length();
              totalSize += size;
            }
          }
        }
      }
    } catch (e) {
      debugPrint('❌ Error calculating total storage: $e');
    }

    return totalSize;
  }

  // حساب حجم ملفات نوت معينة
  Future<int> getNoteStorageSize(String noteId) async {
    int totalSize = 0;

    try {
      final root = await _rootDirectory;
      final pattern = 'note_${noteId}_msg_';
      final folders = [_imagesFolder, _videosFolder, _audiosFolder];

      for (final folderName in folders) {
        final dir = Directory(path.join(root.path, folderName));
        
        if (await dir.exists()) {
          final files = await dir.list().toList();
          
          for (final file in files) {
            if (file is File && path.basename(file.path).startsWith(pattern)) {
              final size = await file.length();
              totalSize += size;
            }
          }
        }
      }
    } catch (e) {
      debugPrint('❌ Error calculating note storage: $e');
    }

    return totalSize;
  }

  // إحصائيات التخزين
  Future<Map<String, dynamic>> getStorageStats() async {
    try {
      final root = await _rootDirectory;
      
      int imagesCount = 0;
      int videosCount = 0;
      int audiosCount = 0;
      int imagesSize = 0;
      int videosSize = 0;
      int audiosSize = 0;

      // Images
      final imagesDir = Directory(path.join(root.path, _imagesFolder));
      if (await imagesDir.exists()) {
        final imageFiles = await imagesDir.list().where((f) => f is File).toList();
        imagesCount = imageFiles.length;
        for (final file in imageFiles) {
          if (file is File) {
            imagesSize += await file.length();
          }
        }
      }

      // Videos
      final videosDir = Directory(path.join(root.path, _videosFolder));
      if (await videosDir.exists()) {
        final videoFiles = await videosDir.list().where((f) => f is File).toList();
        videosCount = videoFiles.length;
        for (final file in videoFiles) {
          if (file is File) {
            videosSize += await file.length();
          }
        }
      }

      // Audios
      final audiosDir = Directory(path.join(root.path, _audiosFolder));
      if (await audiosDir.exists()) {
        final audioFiles = await audiosDir.list().where((f) => f is File).toList();
        audiosCount = audioFiles.length;
        for (final file in audioFiles) {
          if (file is File) {
            audiosSize += await file.length();
          }
        }
      }

      return {
        'images': {'count': imagesCount, 'size': imagesSize},
        'videos': {'count': videosCount, 'size': videosSize},
        'audios': {'count': audiosCount, 'size': audiosSize},
        'total': {
          'count': imagesCount + videosCount + audiosCount,
          'size': imagesSize + videosSize + audiosSize,
        },
      };
    } catch (e) {
      debugPrint('❌ Error getting storage stats: $e');
      return {
        'images': {'count': 0, 'size': 0},
        'videos': {'count': 0, 'size': 0},
        'audios': {'count': 0, 'size': 0},
        'total': {'count': 0, 'size': 0},
      };
    }
  }

  // حذف جميع الملفات (تنظيف كامل)
  Future<void> clearAllFiles() async {
    try {
      final root = await _rootDirectory;
      final folders = [_imagesFolder, _videosFolder, _audiosFolder];

      for (final folderName in folders) {
        final dir = Directory(path.join(root.path, folderName));
        
        if (await dir.exists()) {
          await dir.delete(recursive: true);
          debugPrint('🗑️ Deleted folder: ${dir.path}');
        }
      }

      // إعادة إنشاء المجلدات
      await initializeDirectories();
      debugPrint('✅ All files cleared and directories recreated');
    } catch (e) {
      debugPrint('❌ Error clearing all files: $e');
    }
  }

  // الحصول على مسار كامل للملف
  String getFullPath(String relativePath) {
    return relativePath; // في هذا النظام، نحفظ المسار الكامل
  }
}
