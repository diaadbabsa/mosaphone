import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import '../core/theme/app_theme.dart';
import '../core/models/note.dart';
import '../core/models/note_message.dart';
import '../core/services/notes_storage_service.dart';
import '../core/services/api_service.dart';
import '../core/services/permission_service.dart';
import '../widgets/message_bubble.dart';
import '../widgets/message_input_bar.dart';

class NoteMessengerScreen extends StatefulWidget {
  final Note note;

  const NoteMessengerScreen({
    super.key,
    required this.note,
  });

  @override
  State<NoteMessengerScreen> createState() => _NoteMessengerScreenState();
}

class _NoteMessengerScreenState extends State<NoteMessengerScreen> {
  late Note _currentNote;
  final NotesStorageService _storageService = NotesStorageService();
  final ImagePicker _picker = ImagePicker();
  final ScrollController _scrollController = ScrollController();
  final AudioRecorder _audioRecorder = AudioRecorder();
  bool _isSaving = false;
  bool _isSending = false;
  bool _isRecordingAudio = false;
  String? _currentRecordingPath;

  @override
  void initState() {
    super.initState();
    _currentNote = widget.note;
    _initializeStorage();
  }

  Future<void> _initializeStorage() async {
    await _storageService.initialize();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _audioRecorder.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  // إضافة رسالة نصية
  void _addTextMessage(String text) {
    final message = NoteMessage(
      type: MessageType.text,
      textContent: text,
    );
    
    setState(() {
      _currentNote = _currentNote.addMessage(message);
    });
    
    _saveLocally();
    _scrollToBottom();
  }

  // التقاط صورة
  Future<void> _takePhoto() async {
    final permissionService = Provider.of<PermissionService>(context, listen: false);
    if (!await permissionService.requestCameraPermission()) {
      _showError('لا يمكن الوصول للكاميرا');
      return;
    }

    final XFile? photo = await _picker.pickImage(source: ImageSource.camera);
    if (photo != null) {
      _addMediaMessage(MessageType.image, photo.path);
    }
  }

  // اختيار صورة
  Future<void> _pickImage() async {
    final permissionService = Provider.of<PermissionService>(context, listen: false);
    if (!await permissionService.requestPhotosPermission()) {
      _showError('لا يمكن الوصول للمعرض');
      return;
    }

    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      _addMediaMessage(MessageType.image, image.path);
    }
  }

  // اختيار فيديو
  Future<void> _pickVideo() async {
    final permissionService = Provider.of<PermissionService>(context, listen: false);
    if (!await permissionService.requestVideoPermission()) {
      _showError('لا يمكن الوصول للفيديوهات');
      return;
    }

    final XFile? video = await _picker.pickVideo(source: ImageSource.gallery);
    if (video != null) {
      _addMediaMessage(MessageType.video, video.path);
    }
  }

  // تصوير فيديو
  Future<void> _recordVideo() async {
    final permissionService = Provider.of<PermissionService>(context, listen: false);
    if (!await permissionService.requestCameraPermission()) {
      _showError('لا يمكن الوصول للكاميرا');
      return;
    }

    final XFile? video = await _picker.pickVideo(source: ImageSource.camera);
    if (video != null) {
      _addMediaMessage(MessageType.video, video.path);
    }
  }

  // تسجيل صوتي
  Future<void> _toggleAudioRecording() async {
    if (_isRecordingAudio) {
      // إيقاف التسجيل
      final path = await _audioRecorder.stop();
      setState(() {
        _isRecordingAudio = false;
        _currentRecordingPath = null;
      });

      if (path != null) {
        _addMediaMessage(MessageType.audio, path);
      }
    } else {
      // بدء التسجيل
      final permissionService = Provider.of<PermissionService>(context, listen: false);
      if (!await permissionService.requestMicrophonePermission()) {
        _showError('لا يمكن الوصول للميكروفون');
        return;
      }

      try {
        final directory = await getApplicationDocumentsDirectory();
        final filePath = '${directory.path}/audio_${DateTime.now().millisecondsSinceEpoch}.m4a';

        if (await _audioRecorder.hasPermission()) {
          await _audioRecorder.start(
            const RecordConfig(
              encoder: AudioEncoder.aacLc,
              bitRate: 128000,
              sampleRate: 44100,
            ),
            path: filePath,
          );

          setState(() {
            _isRecordingAudio = true;
            _currentRecordingPath = filePath;
          });

          _showSnackBar('🎤 جاري التسجيل... اضغط مرة أخرى للإيقاف', isSuccess: true);
        }
      } catch (e) {
        _showError('فشل بدء التسجيل: $e');
      }
    }
  }

  // إضافة رسالة وسائط
  Future<void> _addMediaMessage(MessageType type, String tempFilePath) async {
    // إنشاء رسالة مؤقتة
    final message = NoteMessage(
      type: type,
      filePath: tempFilePath, // مسار مؤقت
    );
    
    setState(() {
      _currentNote = _currentNote.addMessage(message);
    });
    
    // حفظ الملف في المجلد الدائم
    try {
      final permanentPath = await _storageService.saveMessageFile(
        tempFilePath: tempFilePath,
        noteId: _currentNote.id,
        messageId: message.id,
        type: type,
      );

      if (permanentPath != null) {
        // تحديث المسار إلى المسار الدائم
        final updatedMessage = message.copyWith(filePath: permanentPath);
        final messages = _currentNote.messages.toList();
        final index = messages.indexWhere((m) => m.id == message.id);
        if (index >= 0) {
          messages[index] = updatedMessage;
          setState(() {
            _currentNote = _currentNote.copyWith(messages: messages);
          });
        }
        
        debugPrint('✅ File saved permanently: $permanentPath');
      }
    } catch (e) {
      debugPrint('❌ Error saving file: $e');
      _showError('فشل حفظ الملف');
    }
    
    await _saveLocally();
    _scrollToBottom();
  }

  // حفظ محلياً
  Future<void> _saveLocally() async {
    if (_currentNote.isEmpty) {
      _showError('Note فارغة! أضف محتوى أولاً');
      return;
    }

    setState(() => _isSaving = true);
    
    final success = await _storageService.saveNote(_currentNote);
    
    setState(() => _isSaving = false);
    
    if (success) {
      _showSnackBar('تم الحفظ محلياً ✓', isSuccess: true);
    } else {
      _showError('فشل الحفظ! حاول مرة أخرى');
    }
  }

  // إرسال للسيرفر
  Future<void> _sendToServer() async {
    if (_currentNote.isEmpty) {
      _showError('Note فارغة! أضف محتوى أولاً');
      return;
    }

    // تأكيد الإرسال
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إرسال للسيرفر'),
        content: Text(
          'سيتم إرسال ${_currentNote.messageCount} رسالة إلى السيرفر.\nهل تريد المتابعة؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('إرسال'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      _isSending = true;
      _currentNote = _currentNote.updateStatus(NoteStatus.sending);
    });

    await _storageService.saveNote(_currentNote);

    try {
      final apiService = Provider.of<ApiService>(context, listen: false);
      
      // تحضير الملفات
      final files = <File>[];
      for (final message in _currentNote.messages) {
        if (message.hasFile && message.filePath != null) {
          files.add(File(message.filePath!));
        }
      }

      // تحضير بيانات الرسائل
      final messagesJson = _currentNote.messages
          .map((m) => m.toJson())
          .toList();

      // إرسال
      final response = await apiService.sendNote(
        _currentNote.id,
        messagesJson,
        files,
        metadata: {
          'created_at': _currentNote.createdAt.toIso8601String(),
        },
      );

      if (response.success) {
        setState(() {
          _currentNote = _currentNote.updateStatus(
            NoteStatus.sent,
            serverId: response.data?['noteId'],
          );
        });
        await _storageService.saveNote(_currentNote);
        _showSnackBar('تم الإرسال بنجاح ✓', isSuccess: true);
        
        // الرجوع بعد ثانيتين
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) Navigator.pop(context, true);
      } else {
        setState(() {
          _currentNote = _currentNote.updateStatus(
            NoteStatus.failed,
            error: response.message,
          );
        });
        await _storageService.saveNote(_currentNote);
        _showError('فشل الإرسال: ${response.message}');
      }
    } catch (e) {
      setState(() {
        _currentNote = _currentNote.updateStatus(
          NoteStatus.failed,
          error: e.toString(),
        );
      });
      await _storageService.saveNote(_currentNote);
      _showError('حدث خطأ: $e');
    } finally {
      setState(() => _isSending = false);
    }
  }

  void _showSnackBar(String message, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isSuccess ? AppTheme.successGreen : null,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.errorRed,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // عند الرجوع، إرجاع true إذا تم حفظ النوت
        Navigator.pop(context, !_currentNote.isEmpty);
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_currentNote.isEmpty ? 'Note جديدة' : 'تعديل Note'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pop(context, !_currentNote.isEmpty);
            },
          ),
          actions: [
            if (_isSaving)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  ),
                ),
              ),
          ],
        ),
      body: Column(
        children: [
          // قائمة الرسائل
          Expanded(
            child: _currentNote.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(8),
                    itemCount: _currentNote.messages.length,
                    itemBuilder: (context, index) {
                      return MessageBubble(
                        message: _currentNote.messages[index],
                      );
                    },
                  ),
          ),
          
          // شريط الإدخال
          MessageInputBar(
            onSendText: _addTextMessage,
            onPickImage: _pickImage,
            onTakePhoto: _takePhoto,
            onPickVideo: _pickVideo,
            onRecordVideo: _recordVideo,
            onRecordAudio: _toggleAudioRecording,
            isRecordingAudio: _isRecordingAudio,
          ),
          
          // أزرار الحفظ والإرسال
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isSending ? null : _saveLocally,
                    icon: const Icon(Icons.save),
                    label: const Text('حفظ محلياً'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isSending ? null : _sendToServer,
                    icon: _isSending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.send),
                    label: Text(_isSending ? 'جاري الإرسال...' : 'إرسال للسيرفر'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 80,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            'ابدأ بإضافة رسائل',
            style: TextStyle(
              fontSize: 20,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'نص، صورة، أو فيديو',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }
}
