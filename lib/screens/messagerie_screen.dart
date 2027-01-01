
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'conversation_screen.dart';

class MessagerieScreen extends StatelessWidget {
  const MessagerieScreen({super.key});

  static const Color beige = Color(0xFFF8F4EF);
  static const Color brown = Color(0xFF6B4F3A);
  static const Color secondary = Color(0xFF8A7A6D);
  static const Color textColor = Color(0xFF3E2F25);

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

    return DefaultTabController(
      length: 2,
      child: Scaffold(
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
          bottom: const TabBar(
            labelColor: brown,
            unselectedLabelColor: secondary,
            indicatorColor: brown,
            tabs: [
              Tab(text: 'Conversations'),
              Tab(text: 'Membres'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _conversations(user.uid),
            _membres(user.uid),
          ],
        ),
      ),
    );
  }

  // Liste des conversations
  Widget _conversations(String uid) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('conversations')
          .where('participants', arrayContains: uid)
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

        final docs = snapshot.data?.docs.toList() ?? [];

        if (docs.isEmpty) {
          return const Center(
            child: Text(
              'Aucune conversation pour le moment.',
              style: TextStyle(color: secondary),
            ),
          );
        }

        // Trier les conversations selon la dernière activité
        docs.sort((a, b) {
          final dateA = a.data()['updatedAt'];
          final dateB = b.data()['updatedAt'];

          final millisecondsA = dateA is Timestamp
              ? dateA.millisecondsSinceEpoch
              : 0;

          final millisecondsB = dateB is Timestamp
              ? dateB.millisecondsSinceEpoch
              : 0;

          return millisecondsB.compareTo(millisecondsA);
        });

        return ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: docs.length,
          separatorBuilder: (context, index) =>
              const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final data = docs[index].data();

            final participants = (data['participants'] as List?)
                    ?.map((id) => id.toString())
                    .toList() ??
                [];

            final otherUid = participants.firstWhere(
              (id) => id != uid,
              orElse: () => '',
            );

            if (otherUid.isEmpty) {
              return const SizedBox.shrink();
            }

            final names = data['participantNames'] is Map
                ? Map<String, dynamic>.from(
                    data['participantNames'],
                  )
                : <String, dynamic>{};

            final nom = names[otherUid]?.toString() ?? 'Membre';

            return _carte(
              context,
              nom,
              data['lastMessage']?.toString() ?? 'Conversation',
              otherUid,
            );
          },
        );
      },
    );
  }

  // Liste des membres
  Widget _membres(String uid) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('public_profiles')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text(
              'Erreur de chargement des membres.',
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: brown),
          );
        }

        final membres = snapshot.data?.docs
                .where((doc) => doc.id != uid)
                .toList() ??
            [];

        if (membres.isEmpty) {
          return const Center(
            child: Text(
              'Aucun autre membre disponible.',
              style: TextStyle(color: secondary),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: membres.length,
          separatorBuilder: (context, index) =>
              const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final data = membres[index].data();

            final prenom = data['prenom']?.toString() ?? '';
            final nomFamille = data['nom']?.toString() ?? '';

            final nom = '$prenom $nomFamille'.trim();

            return _carte(
              context,
              nom.isEmpty ? 'Membre' : nom,
              data['role']?.toString() ?? 'Membre',
              membres[index].id,
            );
          },
        );
      },
    );
  }

  // Carte d'un membre ou d'une conversation
  Widget _carte(
    BuildContext context,
    String nom,
    String subtitle,
    String otherUid,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: otherUid.isEmpty
          ? null
          : () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ConversationScreen(
                    nom: nom,
                    autreUid: otherUid,
                  ),
                ),
              );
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
                nom.isNotEmpty ? nom[0].toUpperCase() : 'M',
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
                    nom,
                    style: const TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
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

            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: secondary,
            ),
          ],
        ),
      ),
    );
  }
}
