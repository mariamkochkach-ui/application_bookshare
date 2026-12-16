
import 'package:flutter/material.dart';
import 'conversation_screen.dart';

class MessagerieScreen extends StatefulWidget {
  const MessagerieScreen({super.key});

  @override
  State<MessagerieScreen> createState() =>
      _MessagerieScreenState();
}

class _MessagerieScreenState extends State<MessagerieScreen> {
  static const Color beige = Color(0xFFF8F4EF);
  static const Color brown = Color(0xFF6B4F3A);
  static const Color secondary = Color(0xFF8A7A6D);
  static const Color textColor = Color(0xFF3E2F25);

  final TextEditingController searchController =
      TextEditingController();

  final List<Map<String, dynamic>> conversations = [
    {
      'name': 'Sophie Martin',
      'message': 'Bonjour, le livre est disponible !',
      'time': '14:30',
      'initial': 'S',
      'unread': true,
    },
    {
      'name': 'Ahmed Ben Ali',
      'message': 'Merci pour votre réponse.',
      'time': '12:15',
      'initial': 'A',
      'unread': true,
    },
    {
      'name': 'Lina Trabelsi',
      'message': 'Quand pouvons-nous nous rencontrer ?',
      'time': 'Hier',
      'initial': 'L',
      'unread': false,
    },
    {
      'name': 'Yasmine Saidi',
      'message': "J'ai bien reçu le livre.",
      'time': 'Hier',
      'initial': 'Y',
      'unread': false,
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void ouvrirConversation(Map<String, dynamic> conversation) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ConversationScreen(
          nom: conversation['name'],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredConversations =
        conversations.where((conversation) {
      final recherche = searchController.text.toLowerCase();

      return conversation['name']
              .toString()
              .toLowerCase()
              .contains(recherche) ||
          conversation['message']
              .toString()
              .toLowerCase()
              .contains(recherche);
    }).toList();

    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: beige,
        elevation: 0,
        iconTheme: const IconThemeData(color: brown),
        title: const Text(
          'Messagerie',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Vos conversations',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 20),

            TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() {});
              },
              decoration: InputDecoration(
                hintText: 'Rechercher une conversation',
                hintStyle: const TextStyle(color: secondary),
                prefixIcon: const Icon(
                  Icons.search,
                  color: brown,
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 25),

            Expanded(
              child: filteredConversations.isEmpty
                  ? const Center(
                      child: Text(
                        'Aucune conversation trouvée',
                        style: TextStyle(color: secondary),
                      ),
                    )
                  : ListView.separated(
                      itemCount: filteredConversations.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final conversation =
                            filteredConversations[index];

                        return _conversationCard(conversation);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _conversationCard(
      Map<String, dynamic> conversation) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        ouvrirConversation(conversation);
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFE5DCD3),
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: const Color(0xFFEADFD4),
              child: Text(
                conversation['initial'],
                style: const TextStyle(
                  color: brown,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 13),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    conversation['name'],
                    style: const TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    conversation['message'],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: secondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            Column(
              children: [
                Text(
                  conversation['time'],
                  style: const TextStyle(
                    color: secondary,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 8),
                if (conversation['unread'])
                  const CircleAvatar(
                    radius: 5,
                    backgroundColor: brown,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
