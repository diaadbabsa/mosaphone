class UploadResponse {
  final bool success;
  final String? message;
  final String? fileUrl;
  final String? fileId;
  final Map<String, dynamic>? data;

  UploadResponse({
    required this.success,
    this.message,
    this.fileUrl,
    this.fileId,
    this.data,
  });

  factory UploadResponse.fromJson(Map<String, dynamic> json) {
    return UploadResponse(
      success: json['success'] ?? false,
      message: json['message'],
      fileUrl: json['fileUrl'] ?? json['file_url'],
      fileId: json['fileId'] ?? json['file_id'],
      data: json['data'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'fileUrl': fileUrl,
      'fileId': fileId,
      'data': data,
    };
  }
}
