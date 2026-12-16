
import 'package:flutter/material.dart';

class ConversationScreen extends StatefulWidget {
  final String nom;

  const ConversationScreen({
    super.key,
    required this.nom,
  });

  @override
  State<ConversationScreen> createState() =>
      _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  static const Color beige = Color(0xFFF8F4EF);
  static const Color brown = Color(0xFF6B4F3A);
 

  final TextEditingController messageController =
      TextEditingController();

  final List<Map<String, dynamic>> messages = [
    {
      'text': 'Bonjour, comment puis-je vous aider ?',
      'sent': false,
    },
    {
      'text': 'Bonjour, je souhaite avoir des informations.',
      'sent': true,
    },
  ];

  void envoyerMessage() {
    final texte = messageController.text.trim();

    if (texte.isEmpty) return;

    setState(() {
      messages.add({
        'text': texte,
        'sent': true,
      });
    });

    messageController.clear();
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: beige,
        elevation: 0,
        iconTheme: const IconThemeData(color: brown),
        title: Text(
          widget.nom,
          style: const TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final message = messages[index];
                final sent = message['sent'] as bool;

                return Align(
                  alignment: sent
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    constraints: const BoxConstraints(
                      maxWidth: 280,
                    ),
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: sent ? brown : Colors.white,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(
                      message['text'] as String,
                      style: TextStyle(
                        color: sent ? Colors.white : brown,
                        fontSize: 14,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: messageController,
                    decoration: InputDecoration(
                      hintText: 'Écrire un message...',
                      filled: true,
                      fillColor: beige,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  onPressed: envoyerMessage,
                  icon: const Icon(
                    Icons.send,
                    color: brown,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
