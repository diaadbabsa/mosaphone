enum MessageType {
  text,
  image,
  video,
  audio,
}

class NoteMessage {
  final String id;
  final MessageType type;
  final String? textContent;
  final String? filePath; // مسار الملف المحلي
  final String? fileUrl; // URL بعد الرفع
  final DateTime timestamp;
  final int? fileSize;

  NoteMessage({
    String? id,
    required this.type,
    this.textContent,
    this.filePath,
    this.fileUrl,
    DateTime? timestamp,
    this.fileSize,
  })  : id = id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        timestamp = timestamp ?? DateTime.now();

  bool get hasFile => filePath != null || fileUrl != null;
  bool get isText => type == MessageType.text;
  bool get isImage => type == MessageType.image;
  bool get isVideo => type == MessageType.video;
  bool get isAudio => type == MessageType.audio;

  factory NoteMessage.fromJson(Map<String, dynamic> json) {
    return NoteMessage(
      id: json['id'],
      type: MessageType.values.firstWhere(
        (e) => e.toString() == 'MessageType.${json['type']}',
        orElse: () => MessageType.text,
      ),
      textContent: json['textContent'],
      filePath: json['filePath'],
      fileUrl: json['fileUrl'],
      timestamp: DateTime.parse(json['timestamp']),
      fileSize: json['fileSize'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.toString().split('.').last,
      'textContent': textContent,
      'filePath': filePath,
      'fileUrl': fileUrl,
      'timestamp': timestamp.toIso8601String(),
      'fileSize': fileSize,
    };
  }

  NoteMessage copyWith({
    String? id,
    MessageType? type,
    String? textContent,
    String? filePath,
    String? fileUrl,
    DateTime? timestamp,
    int? fileSize,
  }) {
    return NoteMessage(
      id: id ?? this.id,
      type: type ?? this.type,
      textContent: textContent ?? this.textContent,
      filePath: filePath ?? this.filePath,
      fileUrl: fileUrl ?? this.fileUrl,
      timestamp: timestamp ?? this.timestamp,
      fileSize: fileSize ?? this.fileSize,
    );
  }
}
