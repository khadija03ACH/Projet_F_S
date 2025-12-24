import 'video.dart';

class Course {
  final int id;
  final String title;
  final String description;
  final String level;
  final String language;
  final String category;
  final String thumbnailUrl;
  final List<Video> videos;

  Course({
    required this.id,
    required this.title,
    required this.description,
    required this.level,
    required this.language,
    required this.category,
    required this.thumbnailUrl,
    this.videos = const [],
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] ?? '',
      level: json['level'] ?? '',
      language: json['language'] ?? '',
      category: json['category'] ?? '',
      thumbnailUrl: json['thumbnailUrl'] ?? '',
      videos: (json['videos'] as List<dynamic>? ?? [])
          .map((e) => Video.fromJson(e))
          .toList(),
    );
  }
}
