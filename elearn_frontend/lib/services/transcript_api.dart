import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/transcript_segment.dart';

class TranscriptApi {
  static Future<List<TranscriptSegment>> fetchTranscript(int videoId) async {
    final response = await http.get(
      Uri.parse('http://localhost:8080/api/transcripts/$videoId'),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data
          .map((e) => TranscriptSegment.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Erreur serveur: ${response.statusCode}');
    }
  }
}
