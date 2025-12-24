import 'package:flutter/material.dart';
import 'package:elearn_frontend/video_page.dart';

import '../models/course.dart';
import '../models/video.dart';
import '../services/course_api.dart';
import '../pages/chat_page.dart';

class CourseDetailPage extends StatefulWidget {
  final Course course;

  const CourseDetailPage({super.key, required this.course});

  @override
  State<CourseDetailPage> createState() => _CourseDetailPageState();
}

class _CourseDetailPageState extends State<CourseDetailPage> {
  Video? _selectedVideo;

  @override
  Widget build(BuildContext context) {
    final course = widget.course;

    return Scaffold(
      appBar: AppBar(
        title: Text(course.title),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image du cours
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: course.thumbnailUrl.isNotEmpty
                    ? Image.network(
                  course.thumbnailUrl,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                )
                    : Container(
                  width: double.infinity,
                  height: 200,
                  color: Colors.grey.shade300,
                  child: const Icon(
                    Icons.play_circle_fill,
                    size: 60,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Titre + infos
              Text(
                course.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${course.category} • ${course.level} • ${course.language}',
                style: TextStyle(color: Colors.grey.shade700),
              ),

              const SizedBox(height: 16),

              // Description
              const Text(
                'Description',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(course.description),

              const SizedBox(height: 24),

              Row(
                children: const [
                  Icon(Icons.play_circle_outline),
                  SizedBox(width: 8),
                  Text('3 vidéos • 2h de contenu'),
                ],
              ),

              const SizedBox(height: 24),

              // Player "preview" si vidéo sélectionnée
              if (_selectedVideo != null) ...[
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => VideoPage(
                          videoUrl: _selectedVideo!.videoUrl,
                          videoId: _selectedVideo!.id,
                          startAtSeconds: 7.0,
                        ),
                      ),
                    );
                  },
                  child: SizedBox(
                    height: 220,
                    width: double.infinity,
                    child: VideoPlayerPreview(
                      url: _selectedVideo!.videoUrl,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => VideoPage(
                            videoUrl: _selectedVideo!.videoUrl,
                            videoId: _selectedVideo!.id,
                            startAtSeconds: 7.0,
                          ),
                        ),
                      );
                    },
                    child: const Text('Regarder la vidéo'),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Bouton "Commencer le cours"
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    final videos =
                    await CourseApi.fetchVideosForCourse(course.id);
                    if (videos.isNotEmpty) {
                      setState(() {
                        _selectedVideo = videos.first;
                      });
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Aucune vidéo pour ce cours.'),
                        ),
                      );
                    }
                  },
                  child: const Text('Commencer le cours'),
                ),
              ),

              const SizedBox(height: 12),

              // ======= Bouton CHATBOT =======
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatPage(
                          // pour l’instant, on ne passe que courseId
                          userId: null,          // tu adapteras plus tard
                          courseId: course.id,
                          token: null,           // idem pour le JWT
                        ),
                      ),
                    );
                  },
                  child: const Text('Poser une question au chatbot'),
                ),
              ),

              const SizedBox(height: 24),

              // Liste des vidéos
              const Text(
                'Liste des vidéos',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              FutureBuilder<List<Video>>(
                future: CourseApi.fetchVideosForCourse(course.id),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return const Text(
                      'Erreur lors du chargement des vidéos.',
                    );
                  } else {
                    final videos = snapshot.data ?? [];
                    if (videos.isEmpty) {
                      return const Text(
                        'Aucune vidéo disponible pour ce cours.',
                      );
                    }
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: videos.length,
                      itemBuilder: (context, index) {
                        final video = videos[index];
                        final isSelected = _selectedVideo?.id == video.id;

                        final durationText = video.durationSeconds != null
                            ? '${(video.durationSeconds! ~/ 60)} min'
                            : '';

                        return ListTile(
                          leading: CircleAvatar(
                            child: Text('${video.orderIndex}'),
                          ),
                          title: Text(video.title),
                          subtitle: Text(
                            durationText.isNotEmpty
                                ? '$durationText • ${video.videoUrl}'
                                : video.videoUrl,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          selected: isSelected,
                          onTap: () {
                            setState(() {
                              _selectedVideo = video;
                            });
                          },
                        );
                      },
                    );
                  }
                },
              ),

              const SizedBox(height: 24),

              // Cours similaires
              const Text(
                'Cours similaires',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Column(
                children: CourseApi.mockCourses
                    .where((c) => c.id != course.id)
                    .map(
                      (c) => ListTile(
                    leading: c.thumbnailUrl.isNotEmpty
                        ? Image.network(
                      c.thumbnailUrl,
                      width: 60,
                      fit: BoxFit.cover,
                    )
                        : const Icon(Icons.play_circle_fill),
                    title: Text(c.title),
                    subtitle: Text('${c.category} • ${c.level}'),
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CourseDetailPage(course: c),
                        ),
                      );
                    },
                  ),
                )
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Preview simple
class VideoPlayerPreview extends StatelessWidget {
  final String url;

  const VideoPlayerPreview({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: const Center(
        child: Icon(
          Icons.play_circle_fill,
          color: Colors.white,
          size: 64,
        ),
      ),
    );
  }
}
