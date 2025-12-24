import 'course.dart';

class ChatResponse {
  final String answer;
  final List<Course> suggestedCourses;

  ChatResponse({required this.answer, required this.suggestedCourses});

  factory ChatResponse.fromJson(Map<String, dynamic> json) {
    final list = (json['suggestedCourses'] as List? ?? [])
        .map((e) => Course.fromJson(e))
        .toList();
    return ChatResponse(
      answer: json['answer'] ?? '',
      suggestedCourses: list,
    );
  }
}
