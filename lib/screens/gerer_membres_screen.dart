
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class GererMembresScreen extends StatelessWidget {
  const GererMembresScreen({super.key});

  static const Color beige = Color(0xFFF8F4EF);
  static const Color brown = Color(0xFF6B4F3A);
  static const Color secondary = Color(0xFF8A7A6D);
  static const Color textColor = Color(0xFF3E2F25);

  Future<void> _changerRole(
    BuildContext context,
    String userId,
    String role,
  ) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .update({'role': role});

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Rôle modifié : $role')),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: beige,
        elevation: 0,
        iconTheme: const IconThemeData(color: brown),
        title: const Text(
          'Gérer les membres',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Erreur de chargement des membres.'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: brown),
            );
          }

          final membres = snapshot.data?.docs ?? [];

          if (membres.isEmpty) {
            return const Center(
              child: Text(
                'Aucun membre trouvé.',
                style: TextStyle(color: secondary),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: membres.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final membre = membres[index];
              final data = membre.data();

              final prenom = data['prenom']?.toString() ?? '';
              final nom = data['nom']?.toString() ?? '';
              final nomComplet = '$prenom $nom'.trim();
              final email = data['email']?.toString() ?? '';
              final role = data['role']?.toString() ?? 'Membre';

              final estUtilisateurActuel =
                  membre.id == currentUserId;

              return Card(
                color: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                  side: const BorderSide(
                    color: Color(0xFFE5DCD3),
                  ),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFEADFD4),
                    child: Icon(Icons.person, color: brown),
                  ),
                  title: Text(
                    nomComplet.isEmpty ? 'Membre' : nomComplet,
                    style: const TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(email),
                        const SizedBox(height: 4),
                        Text(
                          'Rôle : $role',
                          style: const TextStyle(
                            color: brown,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (estUtilisateurActuel)
                          const Text(
                            'Votre compte',
                            style: TextStyle(
                              color: secondary,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                  trailing: estUtilisateurActuel
                      ? const Icon(
                          Icons.lock_outline,
                          color: secondary,
                        )
                      : PopupMenuButton<String>(
                          icon: const Icon(
                            Icons.more_vert,
                            color: brown,
                          ),
                          onSelected: (nouveauRole) {
                            if (nouveauRole != role) {
                              _changerRole(
                                context,
                                membre.id,
                                nouveauRole,
                              );
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'Membre',
                              child: Text('Définir comme Membre'),
                            ),
                            const PopupMenuItem(
                              value: 'Bibliothécaire',
                              child: Text(
                                'Définir comme Bibliothécaire',
                              ),
                            ),
                          ],
                        ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
