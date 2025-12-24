import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/course.dart';
import '../models/video.dart';
import 'auth_storage.dart';

class CourseApi {
  static const String _baseUrl = 'http://localhost:8080/api';

  // ---------------- COURS ----------------

  static Future<List<Course>> fetchCourses() async {
    try {
      final token = await AuthStorage.getToken();
      final response = await http.get(
        Uri.parse('$_baseUrl/courses'),
        headers: {
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((e) => Course.fromJson(e)).toList();
      }
    } catch (_) {}

    return _mockCourses;
  }

  static Future<List<Course>> fetchRecommendedCourses(int userId) async {
    try {
      final token = await AuthStorage.getToken();
      final response = await http.get(
        Uri.parse('$_baseUrl/users/$userId/recommendations'),
        headers: {
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((e) => Course.fromJson(e)).toList();
      }
    } catch (_) {}

    return _mockCourses.take(2).toList();
  }

  // ---------------- VIDEOS ----------------

  static Future<List<Video>> fetchVideosForCourse(int courseId) async {
    // TODO: quand ton backend /api/courses/{id}/videos sera prêt,
    // remplace cette partie par un appel HTTP.

    if (courseId == 1) {
      return [
        Video(
          id: 1,
          title: 'Introduction à Flutter',
          videoUrl: 'assets/videos/flutter_test.mp4',
          orderIndex: 1,
          durationSeconds: 600, // 10 min
        ),
        Video(
          id: 2,
          title: 'Les Widgets',
          videoUrl: 'assets/videos/flutter_test.mp4',
          orderIndex: 2,
          durationSeconds: 900, // 15 min
        ),
        Video(
          id: 3,
          title: 'Navigation',
          videoUrl: 'assets/videos/flutter_package.mp4',
          orderIndex: 3,
          durationSeconds: 750, // 12 min 30
        ),
      ];
    }

    // autres cours sans vidéos mockées pour l’instant
    return [];
  }

  // ---------------- MOCK ----------------

  static List<Course> get mockCourses => _mockCourses;

  static final List<Course> _mockCourses = [
    Course(
      id: 1,
      title: 'Flutter pour débutants',
      description: 'Apprends à créer des apps Flutter.',
      level: 'Débutant',
      language: 'Français',
      category: 'Programmation',
      thumbnailUrl:
      'https://images.unsplash.com/photo-1518770660439-4636190af475',
    ),
    Course(
      id: 2,
      title: 'Spring Boot',
      description: 'Créer des APIs REST.',
      level: 'Débutant',
      language: 'Français',
      category: 'Programmation',
      thumbnailUrl:
      'https://images.unsplash.com/photo-1555949963-ff9fe0c870eb',
    ),
  ];
}
