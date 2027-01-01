
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ModererMessagesScreen extends StatelessWidget {
  const ModererMessagesScreen({super.key});

  static const Color beige = Color(0xFFF8F4EF);
  static const Color brown = Color(0xFF6B4F3A);
  static const Color secondary = Color(0xFF8A7A6D);

  Future<void> _supprimerMessage(
    BuildContext context,
    String conversationId,
    String messageId,
  ) async {
    final confirmer = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: beige,
        title: const Text('Supprimer le message'),
        content: const Text(
          'Voulez-vous vraiment supprimer ce message ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Supprimer',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmer != true || !context.mounted) return;

    try {
      await FirebaseFirestore.instance
          .collection('conversations')
          .doc(conversationId)
          .collection('messages')
          .doc(messageId)
          .delete();

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Message supprimé avec succès.'),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur de suppression : $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: beige,
        elevation: 0,
        iconTheme: const IconThemeData(color: brown),
        title: const Text(
          'Modérer les messages',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('conversations')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Erreur de chargement des conversations.',
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: brown),
            );
          }

          final conversations = snapshot.data?.docs ?? [];

          if (conversations.isEmpty) {
            return const Center(
              child: Text(
                'Aucune conversation disponible.',
                style: TextStyle(color: secondary),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: conversations.length,
            itemBuilder: (context, index) {
              final conversation = conversations[index];
              final data = conversation.data();

              final rawNames = data['participantNames'];
              final names = rawNames is Map
                  ? Map<String, dynamic>.from(rawNames)
                  : <String, dynamic>{};

              final rawParticipants = data['participants'];
              final participants = rawParticipants is List
                  ? rawParticipants
                      .whereType<String>()
                      .toList()
                  : <String>[];

              final nom1 = participants.isNotEmpty
                  ? names[participants[0]]?.toString() ?? 'Membre'
                  : 'Membre';

              final nom2 = participants.length > 1
                  ? names[participants[1]]?.toString() ?? 'Membre'
                  : 'Membre';

              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ExpansionTile(
                  iconColor: brown,
                  collapsedIconColor: brown,
                  title: Text(
                    '$nom1 - $nom2',
                    style: const TextStyle(
                      color: brown,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: const Text('Afficher les messages'),
                  children: [
                    _messagesConversation(
                      context,
                      conversation.id,
                      names,
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _messagesConversation(
    BuildContext context,
    String conversationId,
    Map<String, dynamic> names,
  ) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('conversations')
          .doc(conversationId)
          .collection('messages')
          .orderBy('createdAt')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Erreur de chargement des messages.'),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: CircularProgressIndicator(color: brown),
          );
        }

        final messages = snapshot.data?.docs ?? [];

        if (messages.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Aucun message dans cette conversation.',
              style: TextStyle(color: secondary),
            ),
          );
        }

        return Column(
          children: messages.map((message) {
            final data = message.data();
            final senderId = data['senderId']?.toString() ?? '';
            final senderName =
                names[senderId]?.toString() ?? 'Membre';
            final texte = data['text']?.toString() ?? '';

            return ListTile(
              title: Text(
                senderName,
                style: const TextStyle(
                  color: brown,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(texte),
              trailing: IconButton(
                tooltip: 'Supprimer le message',
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                ),
                onPressed: () => _supprimerMessage(
                  context,
                  conversationId,
                  message.id,
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
