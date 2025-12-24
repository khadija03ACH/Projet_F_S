import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import 'services/transcript_api.dart';
import 'models/transcript_segment.dart';

class WordTiming {
  final String text;
  final double start; // secondes
  final double end;   // secondes

  WordTiming(this.text, this.start, this.end);
}

class VideoPage extends StatefulWidget {
  final String videoUrl;
  final int videoId;

  const VideoPage({
    super.key,
    required this.videoUrl,
    required this.videoId, required double startAtSeconds,
  });

  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> {
  VideoPlayerController? _controller;
  bool _isReady = false;

  late Future<List<TranscriptSegment>> _transcriptFuture;
  List<WordTiming> _wordTimings = [];

  @override
  void initState() {
    super.initState();
    _initVideo();
    _transcriptFuture = TranscriptApi.fetchTranscript(widget.videoId);
  }

  Future<void> _initVideo() async {
    if (widget.videoUrl.startsWith('assets/')) {
      _controller = VideoPlayerController.asset(widget.videoUrl);
    } else {
      _controller =
          VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
    }

    await _controller!.initialize();
    if (!mounted) return;

    setState(() => _isReady = true);
    _controller!.play();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes;
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Widget _buildSyncedText(Duration position) {
    final currentSec = position.inMilliseconds / 1000.0;

    final spans = <TextSpan>[];

    for (final wt in _wordTimings) {
      final isActive =
          currentSec >= wt.start && currentSec < wt.end;
      spans.add(
        TextSpan(
          text: '${wt.text} ',
          style: TextStyle(
            backgroundColor:
            isActive ? Colors.yellow : Colors.transparent,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            color: Colors.black,
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 14, height: 1.4),
          children: spans,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return Scaffold(
      appBar: AppBar(title: const Text('Lecture de la vidéo')),
      body: Column(
        children: [
          // ------------------ VIDEO ------------------
          if (!_isReady || controller == null)
            const Expanded(
              child: Center(child: CircularProgressIndicator()),
            )
          else
            Expanded(
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: controller.value.aspectRatio,
                        child: VideoPlayer(controller),
                      ),
                    ),
                  ),

                  ValueListenableBuilder<VideoPlayerValue>(
                    valueListenable: controller,
                    builder: (context, value, child) {
                      final position = value.position;
                      final duration = value.duration;
                      final maxSeconds =
                      duration.inSeconds > 0 ? duration.inSeconds : 1;

                      return Column(
                        children: [
                          Slider(
                            min: 0,
                            max: maxSeconds.toDouble(),
                            value: position.inSeconds
                                .clamp(0, maxSeconds)
                                .toDouble(),
                            onChanged: (v) {
                              controller.seekTo(
                                Duration(seconds: v.toInt()),
                              );
                            },
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                Text(_formatDuration(position)),
                                Text(_formatDuration(duration)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),

          // ------------------ TRANSCRIPT ------------------
          Container(
            height: 200,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              border: Border(
                top: BorderSide(color: Colors.grey[300]!),
              ),
            ),
            child: FutureBuilder<List<TranscriptSegment>>(
              future: _transcriptFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError ||
                    !snapshot.hasData ||
                    snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text('Aucun transcript disponible'),
                  );
                }

                if (_wordTimings.isEmpty) {
                  _wordTimings = snapshot.data!
                      .map(
                        (seg) => WordTiming(
                      seg.text,
                      seg.start,
                      seg.end,
                    ),
                  )
                      .toList();
                }

                // 👇 ICI LA MAGIE
                return ValueListenableBuilder<VideoPlayerValue>(
                  valueListenable: controller!,
                  builder: (context, value, child) {
                    return _buildSyncedText(value.position);
                  },
                );
              },
            ),
          ),
        ],
      ),

      floatingActionButton: _isReady && controller != null
          ? FloatingActionButton(
        onPressed: () {
          controller.value.isPlaying
              ? controller.pause()
              : controller.play();
          setState(() {});
        },
        child: Icon(
          controller.value.isPlaying
              ? Icons.pause
              : Icons.play_arrow,
        ),
      )
          : null,
    );
  }
}
