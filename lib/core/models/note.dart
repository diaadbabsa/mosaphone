import 'note_message.dart';

enum NoteStatus {
  local, // محفوظ محلياً فقط
  sending, // جاري الإرسال
  sent, // تم الإرسال بنجاح
  failed, // فشل الإرسال
}

class Note {
  final String id;
  final String title;
  final List<NoteMessage> messages;
  final DateTime createdAt;
  final DateTime updatedAt;
  final NoteStatus status;
  final String? serverId; // ID من السيرفر بعد الإرسال
  final String? errorMessage;

  Note({
    String? id,
    this.title = '',
    List<NoteMessage>? messages,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.status = NoteStatus.local,
    this.serverId,
    this.errorMessage,
  })  : id = id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        messages = messages ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  // عدد الرسائل
  int get messageCount => messages.length;

  // هل النوت فارغة
  bool get isEmpty => messages.isEmpty;

  // هل تم إرسالها
  bool get isSent => status == NoteStatus.sent;

  // هل محفوظة محلياً فقط
  bool get isLocal => status == NoteStatus.local;

  // الحصول على معاينة للنوت (أول رسالة نصية)
  String get preview {
    final textMessage = messages.firstWhere(
      (m) => m.isText && m.textContent != null && m.textContent!.isNotEmpty,
      orElse: () => NoteMessage(type: MessageType.text),
    );
    
    if (textMessage.textContent != null && textMessage.textContent!.isNotEmpty) {
      return textMessage.textContent!.length > 100
          ? '${textMessage.textContent!.substring(0, 100)}...'
          : textMessage.textContent!;
    }
    
    if (messages.isEmpty) return 'نوت فارغة';
    
    final types = <String>[];
    if (messages.any((m) => m.isImage)) types.add('صورة');
    if (messages.any((m) => m.isVideo)) types.add('فيديو');
    if (messages.any((m) => m.isAudio)) types.add('صوت');
    
    return types.isEmpty ? 'محتوى' : types.join(', ');
  }

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'],
      title: json['title'] ?? '',
      messages: (json['messages'] as List?)
          ?.map((m) => NoteMessage.fromJson(m))
          .toList() ??
          [],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      status: NoteStatus.values.firstWhere(
        (e) => e.toString() == 'NoteStatus.${json['status']}',
        orElse: () => NoteStatus.local,
      ),
      serverId: json['serverId'],
      errorMessage: json['errorMessage'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'messages': messages.map((m) => m.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'status': status.toString().split('.').last,
      'serverId': serverId,
      'errorMessage': errorMessage,
    };
  }

  Note copyWith({
    String? id,
    String? title,
    List<NoteMessage>? messages,
    DateTime? createdAt,
    DateTime? updatedAt,
    NoteStatus? status,
    String? serverId,
    String? errorMessage,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      messages: messages ?? this.messages,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      status: status ?? this.status,
      serverId: serverId ?? this.serverId,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  // إضافة رسالة جديدة
  Note addMessage(NoteMessage message) {
    return copyWith(
      messages: [...messages, message],
      updatedAt: DateTime.now(),
    );
  }

  // تحديث حالة النوت
  Note updateStatus(NoteStatus newStatus, {String? serverId, String? error}) {
    return copyWith(
      status: newStatus,
      serverId: serverId,
      errorMessage: error,
      updatedAt: DateTime.now(),
    );
  }
}
