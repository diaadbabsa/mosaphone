import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';
import '../models/note.dart';
import '../models/note_message.dart';
import 'file_storage_service.dart';

class NotesStorageService {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final FileStorageService _fileStorage = FileStorageService.instance;

  // تهيئة التخزين
  Future<void> initialize() async {
    try {
      // تهيئة المجلدات
      await _fileStorage.initializeDirectories();
      
      // تهيئة قاعدة البيانات (سيتم فتحها تلقائياً عند أول استخدام)
      await _db.database;
      
      debugPrint('✅ NotesStorageService initialized');
    } catch (e) {
      debugPrint('❌ Error initializing storage: $e');
    }
  }

  // ============= NOTES CRUD =============

  // حفظ note جديدة أو تحديث موجودة
  Future<bool> saveNote(Note note) async {
    try {
      // التحقق من وجود النوت
      final existingNote = await _db.getNote(note.id);
      
      if (existingNote != null) {
        // تحديث
        await _db.updateNote(note);
      } else {
        // إضافة جديدة
        await _db.insertNote(note);
      }
      
      return true;
    } catch (e) {
      debugPrint('❌ Error saving note: $e');
      return false;
    }
  }

  // استرجاع جميع النوتس
  Future<List<Note>> getNotes({
    NoteStatus? status,
    int? limit,
    int? offset,
  }) async {
    try {
      return await _db.getAllNotes(
        status: status,
        limit: limit,
        offset: offset,
      );
    } catch (e) {
      debugPrint('❌ Error getting notes: $e');
      return [];
    }
  }

  // استرجاع note واحدة مع جميع ملفاتها
  Future<Note?> getNote(String noteId) async {
    try {
      return await _db.getNote(noteId);
    } catch (e) {
      debugPrint('❌ Error getting note: $e');
      return null;
    }
  }

  // حذف note مع جميع ملفاتها
  Future<bool> deleteNote(String noteId) async {
    try {
      // حذف الملفات أولاً
      await _fileStorage.deleteNoteFiles(noteId);
      
      // حذف من قاعدة البيانات
      await _db.deleteNote(noteId);
      
      debugPrint('✅ Note $noteId deleted successfully');
      return true;
    } catch (e) {
      debugPrint('❌ Error deleting note: $e');
      return false;
    }
  }

  // تحديث حالة النوت
  Future<bool> updateNoteStatus({
    required String noteId,
    required NoteStatus status,
    String? serverId,
    String? errorMessage,
  }) async {
    try {
      final note = await _db.getNote(noteId);
      if (note == null) {
        debugPrint('⚠️ Note $noteId not found');
        return false;
      }

      final updatedNote = note.updateStatus(
        status,
        serverId: serverId,
        error: errorMessage,
      );

      await _db.updateNote(updatedNote);
      return true;
    } catch (e) {
      debugPrint('❌ Error updating note status: $e');
      return false;
    }
  }

  // ============= FILE OPERATIONS =============

  // حفظ ملف وإرجاع المسار الجديد
  Future<String?> saveMessageFile({
    required String tempFilePath,
    required String noteId,
    required String messageId,
    required MessageType type,
  }) async {
    try {
      return await _fileStorage.saveFile(
        sourceFilePath: tempFilePath,
        noteId: noteId,
        messageId: messageId,
        type: type,
      );
    } catch (e) {
      debugPrint('❌ Error saving message file: $e');
      return null;
    }
  }

  // التحقق من وجود ملف
  Future<bool> fileExists(String filePath) async {
    return await _fileStorage.fileExists(filePath);
  }

  // حذف ملف
  Future<bool> deleteFile(String filePath) async {
    return await _fileStorage.deleteFile(filePath);
  }

  // ============= STATISTICS =============

  // إحصائيات النوتس
  Future<Map<String, int>> getStats() async {
    try {
      return await _db.getStats();
    } catch (e) {
      debugPrint('❌ Error getting stats: $e');
      return {'total': 0, 'local': 0, 'sent': 0, 'failed': 0};
    }
  }

  // إحصائيات التخزين
  Future<Map<String, dynamic>> getStorageStats() async {
    try {
      return await _fileStorage.getStorageStats();
    } catch (e) {
      debugPrint('❌ Error getting storage stats: $e');
      return {};
    }
  }

  // حجم تخزين نوت معينة
  Future<int> getNoteStorageSize(String noteId) async {
    try {
      return await _fileStorage.getNoteStorageSize(noteId);
    } catch (e) {
      debugPrint('❌ Error getting note storage size: $e');
      return 0;
    }
  }

  // إجمالي حجم التخزين
  Future<int> getTotalStorageSize() async {
    try {
      return await _fileStorage.getTotalStorageSize();
    } catch (e) {
      debugPrint('❌ Error getting total storage size: $e');
      return 0;
    }
  }

  // ============= CLEANUP =============

  // حذف جميع البيانات والملفات
  Future<bool> clearAll() async {
    try {
      // حذف جميع الملفات
      await _fileStorage.clearAllFiles();
      
      // حذف قاعدة البيانات
      await _db.clearAll();
      
      debugPrint('✅ All data and files cleared');
      return true;
    } catch (e) {
      debugPrint('❌ Error clearing all: $e');
      return false;
    }
  }

  // إغلاق الاتصالات
  Future<void> dispose() async {
    try {
      await _db.close();
      debugPrint('✅ NotesStorageService disposed');
    } catch (e) {
      debugPrint('❌ Error disposing storage: $e');
    }
  }
}
