
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ConversationScreen extends StatefulWidget {
  final String nom;
  final String autreUid;

  const ConversationScreen({
    super.key,
    required this.nom,
    required this.autreUid,
  });

  @override
  State<ConversationScreen> createState() =>
      _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  static const Color beige = Color(0xFFF8F4EF);
  static const Color brown = Color(0xFF6B4F3A);
  static const Color secondary = Color(0xFF8A7A6D);

  final TextEditingController messageController =
      TextEditingController();

  bool envoi = false;

  String get conversationId {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return '';

    final ids = [user.uid, widget.autreUid]..sort();

    return '${ids[0]}_${ids[1]}';
  }

  CollectionReference<Map<String, dynamic>> get messagesCollection {
    return FirebaseFirestore.instance
        .collection('conversations')
        .doc(conversationId)
        .collection('messages');
  }

  Future<void> envoyerMessage() async {
    final texte = messageController.text.trim();
    final user = FirebaseAuth.instance.currentUser;

    if (texte.isEmpty || user == null || envoi) return;

    if (user.uid == widget.autreUid) return;

    setState(() {
      envoi = true;
    });

    try {
      final profile = await FirebaseFirestore.instance
          .collection('public_profiles')
          .doc(user.uid)
          .get();

      final profileData = profile.data();

      final nomActuel = profile.exists
          ? '${profileData?['prenom'] ?? ''} '
              '${profileData?['nom'] ?? ''}'.trim()
          : 'Membre';

      // Garder les participants dans le même ordre
      final participants = [user.uid, widget.autreUid]..sort();

      final conversationRef = FirebaseFirestore.instance
          .collection('conversations')
          .doc(conversationId);

      final batch = FirebaseFirestore.instance.batch();

      batch.set(
        conversationRef,
        {
          'participants': participants,
          'participantNames': {
            user.uid: nomActuel,
            widget.autreUid: widget.nom,
          },
          'lastMessage': texte,
          'lastSenderId': user.uid,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      batch.set(
        messagesCollection.doc(),
        {
          'senderId': user.uid,
          'text': texte,
          'createdAt': FieldValue.serverTimestamp(),
        },
      );

      await batch.commit();

      if (!mounted) return;

      messageController.clear();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur d’envoi : $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          envoi = false;
        });
      }
    }
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('Veuillez vous connecter.'),
        ),
      );
    }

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
            child: StreamBuilder<
                QuerySnapshot<Map<String, dynamic>>>(
              stream: messagesCollection
                  .orderBy('createdAt')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                    child: Text(
                      'Erreur de chargement des messages.',
                    ),
                  );
                }

                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: brown,
                    ),
                  );
                }

                final messages = snapshot.data?.docs ?? [];

                if (messages.isEmpty) {
                  return const Center(
                    child: Text(
                      'Commencez votre conversation.',
                      style: TextStyle(color: secondary),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final data = messages[index].data();

                    final sent = data['senderId'] == user.uid;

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
                          data['text']?.toString() ?? '',
                          style: TextStyle(
                            color: sent ? Colors.white : brown,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    );
                  },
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
                    enabled: !envoi,
                    textCapitalization:
                        TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: 'Écrire un message...',
                      filled: true,
                      fillColor: beige,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (_) => envoyerMessage(),
                  ),
                ),

                const SizedBox(width: 10),

                IconButton(
                  onPressed: envoi ? null : envoyerMessage,
                  icon: envoi
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: brown,
                          ),
                        )
                      : const Icon(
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
