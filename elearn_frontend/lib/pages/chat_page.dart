import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../models/chat_request.dart';
import '../services/chat_api.dart';
import '../models/course.dart';

class ChatPage extends StatefulWidget {
  final int? userId;
  final int? courseId;
  final String? token;

  const ChatPage({
    super.key,
    this.userId,
    this.courseId,
    this.token,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _inputCtrl = TextEditingController();
  final List<ChatMessage> _messages = [];
  List<Course> _lastSuggested = [];
  bool _sending = false;
  bool _isBotTyping = false;

  Future<void> _send() async {
    final text = _inputCtrl.text.trim();
    if (text.isEmpty || _sending) return;

    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
      _inputCtrl.clear();
      _sending = true;
      _isBotTyping = true;
    });

    try {
      final req = ChatRequest(
        userId: widget.userId,
        courseId: widget.courseId,
        message: text,
      );

      final resp = await ChatApi.sendMessage(req, widget.token);

      // Ici tu pourras logger la réponse brute dans ChatApi.sendMessage

      setState(() {
        _isBotTyping = false;
        _messages.add(ChatMessage(text: resp.answer, isUser: false));
        _lastSuggested = resp.suggestedCourses;
      });
    } catch (e) {
      setState(() {
        _isBotTyping = false;
        _messages.add(
          ChatMessage(
            text: "Oups, je n'arrive pas à répondre pour le moment.",
            isUser: false,
          ),
        );
      });
    } finally {
      setState(() => _sending = false);
    }
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1976D2),
        elevation: 0.5,
        title: const Text(
          'Chatbot E-Learn',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white, // ← couleur du texte
          ),
        ),
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 8.0),
            child: Icon(Icons.more_vert),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length + (_isBotTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (_isBotTyping && index == _messages.length) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 16, bottom: 16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                          bottomLeft: Radius.circular(4),
                          bottomRight: Radius.circular(16),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation(
                                Colors.grey[600]!,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Bot tape...',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final msg = _messages[index];
                final isUser = msg.isUser;
                final alignment = isUser
                    ? Alignment.centerRight
                    : Alignment.centerLeft;
                final bubbleColor = isUser
                    ? const Color(0xFF1976D2)
                    : Colors.grey.shade200;
                final textColor =
                isUser ? Colors.white : Colors.black87;
                final radius = BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: isUser
                      ? const Radius.circular(18)
                      : const Radius.circular(4),
                  bottomRight: isUser
                      ? const Radius.circular(4)
                      : const Radius.circular(18),
                );

                return Align(
                  alignment: alignment,
                  child: Container(
                    margin:
                    const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: bubbleColor,
                      borderRadius: radius,
                    ),
                    child: Text(
                      msg.text,
                      style: TextStyle(color: textColor),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_lastSuggested.isNotEmpty)
            SizedBox(
              height: 130,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                itemCount: _lastSuggested.length,
                itemBuilder: (context, index) {
                  final course = _lastSuggested[index];
                  return GestureDetector(
                    onTap: () {},
                    child: Container(
                      width: 220,
                      margin:
                      const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                        BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black
                                .withOpacity(0.05),
                            blurRadius: 4,
                            offset:
                            const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            course.title,
                            maxLines: 1,
                            overflow:
                            TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Expanded(
                            child: Text(
                              course.description ?? '',
                              maxLines: 3,
                              overflow:
                              TextOverflow.ellipsis,
                              style:
                              const TextStyle(
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 8.0,
              vertical: 8.0,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputCtrl,
                    enabled: !_sending, // important
                    onSubmitted: (_) => _send(),
                    decoration: const InputDecoration(
                      hintText:
                      'Pose une question ou demande un cours...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _sending ? null : _send,
                  icon: _sending
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child:
                    CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                      : const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
