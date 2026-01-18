import 'dart:io';
import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../core/models/note_message.dart';
import '../screens/image_viewer_screen.dart';
import '../screens/video_player_screen.dart';
import '../screens/audio_player_screen.dart';

class MessageBubble extends StatelessWidget {
  final NoteMessage message;

  const MessageBubble({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight, // من جانب واحد
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: AppTheme.messageBubbleSent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: _buildContent(context),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    switch (message.type) {
      case MessageType.text:
        return Text(
          message.textContent ?? '',
          style: const TextStyle(
            color: AppTheme.messageBubbleText,
            fontSize: 16,
          ),
        );
      
      case MessageType.image:
        return _buildImageContent(context);
      
      case MessageType.video:
        return _buildVideoContent(context);
      
      case MessageType.audio:
        return _buildAudioContent(context);
    }
  }

  Widget _buildImageContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (message.filePath != null)
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ImageViewerScreen(imagePath: message.filePath!),
                ),
              );
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(message.filePath!),
                fit: BoxFit.cover,
              ),
            ),
          ),
        if (message.textContent != null && message.textContent!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            message.textContent!,
            style: const TextStyle(
              color: AppTheme.messageBubbleText,
              fontSize: 14,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildVideoContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            if (message.filePath != null) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => VideoPlayerScreen(videoPath: message.filePath!),
                ),
              );
            }
          },
          child: Container(
            height: 200,
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Icon(
                Icons.play_circle_outline,
                size: 64,
                color: AppTheme.messageBubbleText,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(
              Icons.videocam,
              size: 16,
              color: AppTheme.messageBubbleText,
            ),
            const SizedBox(width: 4),
            Text(
              'ملف فيديو',
              style: TextStyle(
                color: AppTheme.messageBubbleText.withOpacity(0.8),
                fontSize: 14,
              ),
            ),
          ],
        ),
        if (message.textContent != null && message.textContent!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            message.textContent!,
            style: const TextStyle(
              color: AppTheme.messageBubbleText,
              fontSize: 14,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildAudioContent(BuildContext context) {
    // حساب مدة التسجيل إن وجدت
    String duration = '0:00';
    if (message.filePath != null) {
      final file = File(message.filePath!);
      if (file.existsSync()) {
        // يمكن تحسينها لاحقاً لعرض المدة الفعلية
        duration = '0:${(file.lengthSync() / 10000).toStringAsFixed(0).padLeft(2, '0')}';
      }
    }

    return GestureDetector(
      onTap: () {
        if (message.filePath != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AudioPlayerScreen(audioPath: message.filePath!),
            ),
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.messageBubbleText.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: AppTheme.messageBubbleText,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_arrow,
                color: AppTheme.primaryCyan,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.mic,
                        color: AppTheme.messageBubbleText,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'تسجيل صوتي',
                        style: TextStyle(
                          color: AppTheme.messageBubbleText.withOpacity(0.9),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        duration,
                        style: TextStyle(
                          color: AppTheme.messageBubbleText.withOpacity(0.7),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // Waveform placeholder
                  Container(
                    height: 20,
                    child: Row(
                      children: List.generate(
                        30,
                        (index) => Expanded(
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 1),
                            decoration: BoxDecoration(
                              color: AppTheme.messageBubbleText.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(2),
                            ),
                            height: (index % 5 + 1) * 4.0,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (message.textContent != null && message.textContent!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      message.textContent!,
                      style: const TextStyle(
                        color: AppTheme.messageBubbleText,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
