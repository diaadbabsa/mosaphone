import 'dart:io';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../core/theme/app_theme.dart';

class AudioPlayerScreen extends StatefulWidget {
  final String audioPath;

  const AudioPlayerScreen({
    super.key,
    required this.audioPath,
  });

  @override
  State<AudioPlayerScreen> createState() => _AudioPlayerScreenState();
}

class _AudioPlayerScreenState extends State<AudioPlayerScreen> {
  late AudioPlayer _audioPlayer;
  bool _isInitialized = false;
  String? _error;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      _audioPlayer = AudioPlayer();

      // Load the audio file
      await _audioPlayer.setFilePath(widget.audioPath);

      // Listen to duration changes
      _audioPlayer.durationStream.listen((duration) {
        if (duration != null) {
          setState(() {
            _duration = duration;
          });
        }
      });

      // Listen to position changes
      _audioPlayer.positionStream.listen((position) {
        setState(() {
          _position = position;
        });
      });

      setState(() {
        _isInitialized = true;
      });

      // Auto play
      _audioPlayer.play();
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('تشغيل الصوت'),
      ),
      body: Center(
        child: _error != null
            ? Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: AppTheme.errorRed,
                      size: 64,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'خطأ في تحميل الملف الصوتي',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _error!,
                      style: TextStyle(color: AppTheme.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            : !_isInitialized
                ? const CircularProgressIndicator()
                : Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Icon
                        Container(
                          padding: const EdgeInsets.all(48),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryCyan.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.music_note,
                            size: 80,
                            color: AppTheme.primaryCyan,
                          ),
                        ),

                        const SizedBox(height: 48),

                        // Title
                        const Text(
                          'تسجيل صوتي',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Progress Slider
                        Slider(
                          value: _position.inSeconds.toDouble(),
                          max: _duration.inSeconds.toDouble(),
                          onChanged: (value) {
                            _audioPlayer.seek(Duration(seconds: value.toInt()));
                          },
                        ),

                        // Time labels
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatDuration(_position),
                                style: TextStyle(color: AppTheme.textSecondary),
                              ),
                              Text(
                                _formatDuration(_duration),
                                style: TextStyle(color: AppTheme.textSecondary),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Play/Pause Controls
                        StreamBuilder<PlayerState>(
                          stream: _audioPlayer.playerStateStream,
                          builder: (context, snapshot) {
                            final playerState = snapshot.data;
                            final isPlaying = playerState?.playing ?? false;
                            final processingState = playerState?.processingState;

                            return Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Rewind 10s
                                IconButton(
                                  onPressed: () {
                                    final newPosition = _position - const Duration(seconds: 10);
                                    _audioPlayer.seek(
                                      newPosition < Duration.zero
                                          ? Duration.zero
                                          : newPosition,
                                    );
                                  },
                                  icon: const Icon(Icons.replay_10),
                                  iconSize: 32,
                                ),

                                const SizedBox(width: 24),

                                // Play/Pause Button
                                Container(
                                  decoration: const BoxDecoration(
                                    color: AppTheme.primaryCyan,
                                    shape: BoxShape.circle,
                                  ),
                                  child: IconButton(
                                    onPressed: () {
                                      if (isPlaying) {
                                        _audioPlayer.pause();
                                      } else {
                                        _audioPlayer.play();
                                      }
                                    },
                                    icon: Icon(
                                      isPlaying ? Icons.pause : Icons.play_arrow,
                                      color: Colors.white,
                                    ),
                                    iconSize: 48,
                                  ),
                                ),

                                const SizedBox(width: 24),

                                // Forward 10s
                                IconButton(
                                  onPressed: () {
                                    final newPosition = _position + const Duration(seconds: 10);
                                    _audioPlayer.seek(
                                      newPosition > _duration
                                          ? _duration
                                          : newPosition,
                                    );
                                  },
                                  icon: const Icon(Icons.forward_10),
                                  iconSize: 32,
                                ),
                              ],
                            );
                          },
                        ),

                        const SizedBox(height: 48),

                        // File info
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.cardBackground,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.mic,
                                color: AppTheme.primaryCyan,
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  File(widget.audioPath).path.split('/').last,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textSecondary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }
}
