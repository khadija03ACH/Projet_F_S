import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/chat_request.dart';
import '../models/chat_response.dart';

class ChatApi {
  static const _baseUrl = 'http://localhost:8080/api/chat';

  static Future<ChatResponse> sendMessage(ChatRequest req, String? token) async {
    final res = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode(req.toJson()),
    );

    if (res.statusCode == 200) {
      return ChatResponse.fromJson(jsonDecode(res.body));
    } else {
      throw Exception('Erreur chat: ${res.statusCode} ${res.body}');
    }
  }
}
