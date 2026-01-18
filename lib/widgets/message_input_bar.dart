import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class MessageInputBar extends StatefulWidget {
  final Function(String text) onSendText;
  final VoidCallback onPickImage;
  final VoidCallback onTakePhoto;
  final VoidCallback onPickVideo;
  final VoidCallback onRecordVideo;
  final VoidCallback onRecordAudio;
  final bool isRecordingAudio;

  const MessageInputBar({
    super.key,
    required this.onSendText,
    required this.onPickImage,
    required this.onTakePhoto,
    required this.onPickVideo,
    required this.onRecordVideo,
    required this.onRecordAudio,
    this.isRecordingAudio = false,
  });

  @override
  State<MessageInputBar> createState() => _MessageInputBarState();
}

class _MessageInputBarState extends State<MessageInputBar> {
  final TextEditingController _textController = TextEditingController();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _textController.addListener(() {
      setState(() {
        _hasText = _textController.text.trim().isNotEmpty;
      });
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _sendText() {
    if (_hasText) {
      widget.onSendText(_textController.text.trim());
      _textController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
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
      child: Column(
        children: [
          // أزرار الوسائط
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildMediaButton(
                  icon: Icons.photo_library,
                  label: 'صورة',
                  onTap: widget.onPickImage,
                ),
                _buildMediaButton(
                  icon: Icons.camera_alt,
                  label: 'كاميرا',
                  onTap: widget.onTakePhoto,
                ),
                _buildMediaButton(
                  icon: widget.isRecordingAudio ? Icons.stop : Icons.mic,
                  label: widget.isRecordingAudio ? 'إيقاف' : 'صوت',
                  onTap: widget.onRecordAudio,
                  isRecording: widget.isRecordingAudio,
                ),
                _buildMediaButton(
                  icon: Icons.video_library,
                  label: 'فيديو',
                  onTap: widget.onPickVideo,
                ),
                _buildMediaButton(
                  icon: Icons.videocam,
                  label: 'تصوير',
                  onTap: widget.onRecordVideo,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 8),
          
          // حقل النص وزر الإرسال
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _textController,
                  textDirection: TextDirection.rtl,
                  maxLines: null,
                  decoration: InputDecoration(
                    hintText: 'اكتب رسالة...',
                    filled: true,
                    fillColor: Colors.grey[100],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                  ),
                  onSubmitted: (_) => _sendText(),
                ),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                backgroundColor: _hasText 
                    ? AppTheme.primaryCyan 
                    : Colors.grey[300],
                radius: 24,
                child: IconButton(
                  icon: const Icon(Icons.send, color: Colors.white, size: 20),
                  onPressed: _hasText ? _sendText : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMediaButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isRecording = false,
  }) {
    final color = isRecording ? AppTheme.errorRed : AppTheme.primaryCyan;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: color.withOpacity(0.3),
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
