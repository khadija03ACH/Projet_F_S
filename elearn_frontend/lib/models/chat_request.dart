class ChatRequest {
  final int? userId;
  final int? courseId;
  final String message;

  ChatRequest({this.userId, this.courseId, required this.message});

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'courseId': courseId,
    'message': message,
  };
}
