class Video {
  final int id;
  final String title;
  final String videoUrl;
  final int orderIndex;
  final int durationSeconds;

  Video({
    required this.id,
    required this.title,
    required this.videoUrl,
    required this.orderIndex,
    required this.durationSeconds,
  });

  factory Video.fromJson(Map<String, dynamic> json) {
    return Video(
      id: json['id'] as int,
      title: json['title'] as String,
      videoUrl: json['videoUrl'] as String,
      orderIndex: json['orderIndex'] as int,
      durationSeconds: json['durationSeconds'] as int, // le backend doit l’envoyer
    );
  }
}
