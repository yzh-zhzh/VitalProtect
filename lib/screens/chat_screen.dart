import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  
  // Start with a welcome message
  final List<Map<String, String>> _messages = [
    {"role": "assistant", "content": "Hello! I am ready to help."},
  ];
  
  bool _isTyping = false; // State to handle the "..." animation

  // --- API KEY ---
  static const apiKey = 'AIzaSyA4AoDwKf0upabc_fenbp6mw48gREKPYnE';

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    // 1. Add User Message
    setState(() {
      _messages.add({"role": "user", "content": text});
      _isTyping = true; // Start typing animation
    });
    _controller.clear();

    try {
      final url = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=${apiKey.trim()}'
      );

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "contents": [{
            "parts": [{"text": text}]
          }]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        String aiText = "I'm listening, but I have no response.";
        
        if (data['candidates'] != null && 
            data['candidates'].isNotEmpty &&
            data['candidates'][0]['content'] != null &&
            data['candidates'][0]['content']['parts'] != null) {
           aiText = data['candidates'][0]['content']['parts'][0]['text'];
        }
        
        setState(() {
          _messages.add({"role": "assistant", "content": aiText});
          _isTyping = false; // Stop typing
        });
      } else {
        print("API Error: ${response.body}");
        setState(() {
          _messages.add({"role": "assistant", "content": "Error ${response.statusCode}: ${response.body}"});
          _isTyping = false;
        });
      }
    } catch (e) {
      setState(() {
        _messages.add({"role": "assistant", "content": "Connection Exception: $e"});
        _isTyping = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("AI Assistant")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              // +1 item count if typing to show the bubble
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                // If index is out of bounds of _messages, it means we render the "Typing" bubble
                if (index == _messages.length) {
                  return const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 4),
                      child: TypingIndicatorBubble(), // Custom Widget below
                    ),
                  );
                }

                final msg = _messages[index];
                final isUser = msg['role'] == 'user';
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(12),
                    constraints: const BoxConstraints(maxWidth: 300), // Prevent super wide bubbles
                    decoration: BoxDecoration(
                      color: isUser ? Colors.teal : Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      msg['content']!,
                      style: TextStyle(
                        color: isUser ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          
          // Input Area
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    // KEY CHANGES FOR SCROLLABLE TEXTFIELD:
                    minLines: 1,
                    maxLines: 4, // Allows growing up to 4 lines, then scrolls
                    keyboardType: TextInputType.multiline,
                    decoration: InputDecoration(
                      hintText: "Ask health questions...",
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FloatingActionButton(
                  mini: true,
                  onPressed: () => _sendMessage(_controller.text),
                  child: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Simple Widget to animate "..."
class TypingIndicatorBubble extends StatefulWidget {
  const TypingIndicatorBubble({super.key});

  @override
  State<TypingIndicatorBubble> createState() => _TypingIndicatorBubbleState();
}

class _TypingIndicatorBubbleState extends State<TypingIndicatorBubble> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          int dots = (_controller.value * 3).floor() + 1;
          return Text("Thinking${'.' * dots}", style: const TextStyle(color: Colors.black54));
        },
      ),
    );
  }
}