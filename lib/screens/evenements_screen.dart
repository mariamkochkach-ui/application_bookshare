
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EvenementsScreen extends StatelessWidget {
  const EvenementsScreen({super.key});

  static const Color beige = Color(0xFFF8F4EF);
  static const Color brown = Color(0xFF6B4F3A);
  static const Color secondary = Color(0xFF8A7A6D);

  Future<void> participer(
    BuildContext context,
    String evenementId,
    String titre,
  ) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez vous connecter.'),
        ),
      );
      return;
    }

    try {
      final participationId = '${user.uid}_$evenementId';

      await FirebaseFirestore.instance
          .collection('participations')
          .doc(participationId)
          .set({
        'uid': user.uid,
        'evenementId': evenementId,
        'titreEvenement': titre,
        'dateInscription': FieldValue.serverTimestamp(),
      });

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Votre participation à $titre a été enregistrée !',
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur : $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: beige,
        elevation: 0,
        title: const Text(
          'Événements',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: brown),
      ),
      body: user == null
          ? const Center(
              child: Text('Veuillez vous connecter.'),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(18, 18, 18, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Découvrez nos événements 📚',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: brown,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Participez à la vie de notre bibliothèque.',
                        style: TextStyle(color: secondary),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: StreamBuilder<
                      QuerySnapshot<Map<String, dynamic>>>(
                    stream: FirebaseFirestore.instance
                        .collection('event')
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }

                      if (snapshot.hasError) {
                        return const Center(
                          child: Text(
                            'Erreur de chargement des événements.',
                          ),
                        );
                      }

                      final evenements = snapshot.data?.docs ?? [];

                      if (evenements.isEmpty) {
                        return const Center(
                          child: Text(
                            'Aucun événement disponible.',
                            style: TextStyle(color: brown),
                          ),
                        );
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.all(18),
                        itemCount: evenements.length,
                        itemBuilder: (context, index) {
                          final document = evenements[index];
                          final event = document.data();
                          final evenementId = document.id;
                          final titre =
                              event['titre']?.toString() ?? '';

                          return StreamBuilder<
                              DocumentSnapshot<Map<String, dynamic>>>(
                            stream: FirebaseFirestore.instance
                                .collection('participations')
                                .doc('${user.uid}_$evenementId')
                                .snapshots(),
                            builder: (context, participationSnapshot) {
                              final inscrit =
                                  participationSnapshot.data?.exists ??
                                      false;

                              return Card(
                                color: Colors.white,
                                margin: const EdgeInsets.only(
                                  bottom: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(16),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Icon(
                                        Icons.event,
                                        color: brown,
                                        size: 30,
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        titre,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: brown,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        '📅 ${event['date'] ?? ''}',
                                      ),
                                      Text(
                                        '🕒 ${event['heure'] ?? ''}',
                                      ),
                                      Text(
                                        '📍 ${event['lieu'] ?? ''}',
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        event['description']
                                                ?.toString() ??
                                            '',
                                        style: const TextStyle(
                                          color: secondary,
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton(
                                          onPressed: inscrit ||
                                                  participationSnapshot
                                                          .connectionState ==
                                                      ConnectionState.waiting
                                              ? null
                                              : () => participer(
                                                    context,
                                                    evenementId,
                                                    titre,
                                                  ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: brown,
                                            disabledBackgroundColor:
                                                const Color(0xFF5E8C61),
                                            foregroundColor: Colors.white,
                                            disabledForegroundColor:
                                                Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                          child: Text(
                                            inscrit
                                                ? 'Inscrit(e) ✓'
                                                : 'Participer',
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
