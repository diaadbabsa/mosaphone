import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';
import '../models/note.dart';
import '../models/note_message.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'mosaphone.db');

    debugPrint('📊 Initializing database at: $path');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // إنشاء الجداول
  Future<void> _onCreate(Database db, int version) async {
    debugPrint('📊 Creating database tables...');

    // جدول notes
    await db.execute('''
      CREATE TABLE notes (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        status TEXT NOT NULL,
        server_id TEXT,
        error_message TEXT
      )
    ''');

    // جدول note_messages
    await db.execute('''
      CREATE TABLE note_messages (
        id TEXT PRIMARY KEY,
        note_id TEXT NOT NULL,
        type TEXT NOT NULL,
        text_content TEXT,
        file_path TEXT,
        file_url TEXT,
        timestamp INTEGER NOT NULL,
        file_size INTEGER,
        order_index INTEGER NOT NULL,
        FOREIGN KEY (note_id) REFERENCES notes (id) ON DELETE CASCADE
      )
    ''');

    // إنشاء indexes لتحسين الأداء
    await db.execute('CREATE INDEX idx_notes_status ON notes (status)');
    await db.execute('CREATE INDEX idx_notes_created ON notes (created_at DESC)');
    await db.execute('CREATE INDEX idx_messages_note ON note_messages (note_id, order_index)');

    debugPrint('✅ Database tables created successfully');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    debugPrint('📊 Upgrading database from v$oldVersion to v$newVersion');
    // سيتم استخدامها في المستقبل للتحديثات
  }

  // ============= NOTES CRUD =============

  // حفظ note جديدة
  Future<int> insertNote(Note note) async {
    final db = await database;
    
    return await db.transaction((txn) async {
      // حفظ النوت
      await txn.insert(
        'notes',
        {
          'id': note.id,
          'title': note.title,
          'created_at': note.createdAt.millisecondsSinceEpoch,
          'updated_at': note.updatedAt.millisecondsSinceEpoch,
          'status': note.status.toString().split('.').last,
          'server_id': note.serverId,
          'error_message': note.errorMessage,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // حفظ الرسائل
      for (int i = 0; i < note.messages.length; i++) {
        final message = note.messages[i];
        await txn.insert(
          'note_messages',
          {
            'id': message.id,
            'note_id': note.id,
            'type': message.type.toString().split('.').last,
            'text_content': message.textContent,
            'file_path': message.filePath,
            'file_url': message.fileUrl,
            'timestamp': message.timestamp.millisecondsSinceEpoch,
            'file_size': message.fileSize,
            'order_index': i,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      debugPrint('✅ Saved note ${note.id} with ${note.messages.length} messages');
      return 1;
    });
  }

  // تحديث note
  Future<int> updateNote(Note note) async {
    final db = await database;
    
    return await db.transaction((txn) async {
      // تحديث النوت
      await txn.update(
        'notes',
        {
          'title': note.title,
          'updated_at': note.updatedAt.millisecondsSinceEpoch,
          'status': note.status.toString().split('.').last,
          'server_id': note.serverId,
          'error_message': note.errorMessage,
        },
        where: 'id = ?',
        whereArgs: [note.id],
      );

      // حذف الرسائل القديمة
      await txn.delete(
        'note_messages',
        where: 'note_id = ?',
        whereArgs: [note.id],
      );

      // إضافة الرسائل الجديدة
      for (int i = 0; i < note.messages.length; i++) {
        final message = note.messages[i];
        await txn.insert(
          'note_messages',
          {
            'id': message.id,
            'note_id': note.id,
            'type': message.type.toString().split('.').last,
            'text_content': message.textContent,
            'file_path': message.filePath,
            'file_url': message.fileUrl,
            'timestamp': message.timestamp.millisecondsSinceEpoch,
            'file_size': message.fileSize,
            'order_index': i,
          },
        );
      }

      debugPrint('✅ Updated note ${note.id}');
      return 1;
    });
  }

  // حذف note
  Future<int> deleteNote(String noteId) async {
    final db = await database;
    
    // الرسائل ستُحذف تلقائياً بسبب ON DELETE CASCADE
    final result = await db.delete(
      'notes',
      where: 'id = ?',
      whereArgs: [noteId],
    );

    debugPrint('✅ Deleted note $noteId');
    return result;
  }

  // استرجاع note واحدة
  Future<Note?> getNote(String noteId) async {
    final db = await database;

    // استرجاع النوت
    final noteMaps = await db.query(
      'notes',
      where: 'id = ?',
      whereArgs: [noteId],
    );

    if (noteMaps.isEmpty) return null;

    // استرجاع الرسائل
    final messageMaps = await db.query(
      'note_messages',
      where: 'note_id = ?',
      whereArgs: [noteId],
      orderBy: 'order_index ASC',
    );

    return _noteFromMaps(noteMaps.first, messageMaps);
  }

  // استرجاع جميع النوتس
  Future<List<Note>> getAllNotes({
    NoteStatus? status,
    int? limit,
    int? offset,
  }) async {
    final db = await database;

    // بناء الاستعلام
    String? where;
    List<dynamic>? whereArgs;

    if (status != null) {
      where = 'status = ?';
      whereArgs = [status.toString().split('.').last];
    }

    final noteMaps = await db.query(
      'notes',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'created_at DESC',
      limit: limit,
      offset: offset,
    );

    final notes = <Note>[];

    for (final noteMap in noteMaps) {
      final noteId = noteMap['id'] as String;
      
      // استرجاع رسائل هذه النوت
      final messageMaps = await db.query(
        'note_messages',
        where: 'note_id = ?',
        whereArgs: [noteId],
        orderBy: 'order_index ASC',
      );

      notes.add(_noteFromMaps(noteMap, messageMaps));
    }

    debugPrint('📊 Retrieved ${notes.length} notes');
    return notes;
  }

  // تحويل من Map إلى Note
  Note _noteFromMaps(Map<String, dynamic> noteMap, List<Map<String, dynamic>> messageMaps) {
    final messages = messageMaps.map((m) {
      return NoteMessage(
        id: m['id'] as String,
        type: MessageType.values.firstWhere(
          (e) => e.toString() == 'MessageType.${m['type']}',
        ),
        textContent: m['text_content'] as String?,
        filePath: m['file_path'] as String?,
        fileUrl: m['file_url'] as String?,
        timestamp: DateTime.fromMillisecondsSinceEpoch(m['timestamp'] as int),
        fileSize: m['file_size'] as int?,
      );
    }).toList();

    return Note(
      id: noteMap['id'] as String,
      title: noteMap['title'] as String,
      messages: messages,
      createdAt: DateTime.fromMillisecondsSinceEpoch(noteMap['created_at'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(noteMap['updated_at'] as int),
      status: NoteStatus.values.firstWhere(
        (e) => e.toString() == 'NoteStatus.${noteMap['status']}',
      ),
      serverId: noteMap['server_id'] as String?,
      errorMessage: noteMap['error_message'] as String?,
    );
  }

  // ============= STATISTICS =============

  // إحصائيات
  Future<Map<String, int>> getStats() async {
    final db = await database;

    final total = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM notes'),
    ) ?? 0;

    final local = Sqflite.firstIntValue(
      await db.rawQuery("SELECT COUNT(*) FROM notes WHERE status = 'local'"),
    ) ?? 0;

    final sent = Sqflite.firstIntValue(
      await db.rawQuery("SELECT COUNT(*) FROM notes WHERE status = 'sent'"),
    ) ?? 0;

    final failed = Sqflite.firstIntValue(
      await db.rawQuery("SELECT COUNT(*) FROM notes WHERE status = 'failed'"),
    ) ?? 0;

    return {
      'total': total,
      'local': local,
      'sent': sent,
      'failed': failed,
    };
  }

  // ============= CLEANUP =============

  // حذف جميع البيانات
  Future<void> clearAll() async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete('note_messages');
      await txn.delete('notes');
    });

    debugPrint('🗑️ All data cleared');
  }

  // إغلاق قاعدة البيانات
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
    debugPrint('🔒 Database closed');
  }
}
