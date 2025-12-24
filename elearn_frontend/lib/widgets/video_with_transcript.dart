import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../models/transcript_segment.dart';
import '../services/transcript_api.dart';

class VideoWithTranscript extends StatefulWidget {
  final String videoUrl; // peut être asset OU http
  final int videoId;

  const VideoWithTranscript({
    super.key,
    required this.videoUrl,
    required this.videoId,
  });

  @override
  State<VideoWithTranscript> createState() => _VideoWithTranscriptState();
}

class _VideoWithTranscriptState extends State<VideoWithTranscript> {
  late final VideoPlayerController _controller;
  bool _isInitialized = false;
  bool _hasError = false;

  // position courante de la vidéo
  Duration _currentPosition = Duration.zero;

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  Future<void> _initVideo() async {
    try {
      final url = widget.videoUrl.trim();

      if (url.startsWith('http://') || url.startsWith('https://')) {
        _controller = VideoPlayerController.networkUrl(Uri.parse(url));
      } else {
        _controller = VideoPlayerController.asset(url);
      }

      await _controller.initialize();

      if (!mounted) return;

      // listener pour suivre le temps courant
      _controller.addListener(() {
        if (!mounted) return;
        setState(() {
          _currentPosition = _controller.value.position;
        });
      });

      setState(() {
        _isInitialized = true;
      });

      _controller.play();
    } catch (e) {
      debugPrint('VIDEO ERROR: ${widget.videoUrl} -> $e');
      if (mounted) {
        setState(() {
          _hasError = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget child;

    if (_hasError) {
      child = const Center(
        child: Text(
          'Erreur de lecture vidéo',
          style: TextStyle(color: Colors.white),
        ),
      );
    } else if (!_isInitialized) {
      child = const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    } else {
      child = ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: AspectRatio(
          aspectRatio: _controller.value.aspectRatio,
          child: VideoPlayer(_controller),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 🎥 PLAYER
        Container(
          width: double.infinity,
          height: 220,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(12),
          ),
          child: child,
        ),
        const SizedBox(height: 8),

        // ▶️ CONTROLES
        if (_isInitialized && !_hasError)
          Row(
            children: [
              IconButton(
                icon: Icon(
                  _controller.value.isPlaying
                      ? Icons.pause
                      : Icons.play_arrow,
                ),
                onPressed: () {
                  setState(() {
                    if (_controller.value.isPlaying) {
                      _controller.pause();
                    } else {
                      _controller.play();
                    }
                  });
                },
              ),
              const Text('Lecture de la vidéo'),
            ],
          ),

        const SizedBox(height: 12),

        // 📝 TRANSCRIPTION SYNCHRONISÉE
        SizedBox(
          height: 180,
          child: FutureBuilder<List<TranscriptSegment>>(
            future: TranscriptApi.fetchTranscript(widget.videoId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }
              if (snapshot.hasError) {
                return Center(
                  child: Text('Erreur transcript : ${snapshot.error}'),
                );
              }

              final segments = snapshot.data ?? [];

              if (segments.isEmpty) {
                return const Center(
                  child: Text(
                    'Aucun transcript disponible',
                    style: TextStyle(color: Colors.black54),
                  ),
                );
              }

              final currentSeconds =
                  _currentPosition.inMilliseconds / 1000.0;

              return ListView.builder(
                itemCount: segments.length,
                itemBuilder: (context, index) {
                  final seg = segments[index];

                  final isActive =
                      currentSeconds >= seg.start &&
                          currentSeconds <= seg.end;

                  return Container(
                    color: isActive
                        ? Colors.purple.withOpacity(0.1)
                        : Colors.transparent,
                    child: ListTile(
                      dense: true,
                      title: Text(
                        seg.text,
                        style: TextStyle(
                          fontWeight: isActive
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isActive ? Colors.purple : Colors.black,
                        ),
                      ),
                      subtitle: Text(
                        '${seg.start.toStringAsFixed(1)}s - '
                            '${seg.end.toStringAsFixed(1)}s',
                        style: const TextStyle(fontSize: 12),
                      ),
                      onTap: () {
                        _controller.seekTo(
                          Duration(
                            milliseconds: (seg.start * 1000).toInt(),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
