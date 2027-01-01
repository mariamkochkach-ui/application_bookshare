
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'catalogue_screen.dart';
import 'evenements_screen.dart';
import 'emprunts_screen.dart';
import 'messagerie_screen.dart';
import 'profil_screen.dart';
import 'login_screen.dart';
import 'detail_livre_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const Color beige = Color(0xFFF8F4EF);
  static const Color brown = Color(0xFF6B4F3A);
  static const Color textColor = Color(0xFF3E2F25);
  static const Color secondary = Color(0xFF8A7A6D);

  Future<void> _deconnexion(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();

      if (!context.mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginScreen(),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur de déconnexion : $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _navigate(BuildContext context, int index) {
    Widget? page;

    switch (index) {
      case 0:
        page = const CatalogueScreen();
        break;
      case 1:
        page = const EmpruntsScreen();
        break;
      case 2:
        page = const EvenementsScreen();
        break;
      case 3:
        page = const MessagerieScreen();
        break;
      case 4:
        page = const ProfilScreen();
        break;
    }

    if (page != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => page!,
        ),
      );
    }
  }

  void _ouvrirLivre(
    BuildContext context,
    Map<String, String> livre,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailLivreScreen(
          livreId: livre['id'] ?? '',
          titre: livre['titre'] ?? '',
          auteur: livre['auteur'] ?? '',
          categorie: livre['categorie'] ?? '',
        ),
      ),
    );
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
        title: const Text(
          'BookShare',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Déconnexion',
            icon: const Icon(
              Icons.logout,
              color: brown,
            ),
            onPressed: () => _deconnexion(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(user.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                final data = snapshot.data?.data();

                final nomFirestore =
                    data?['nomComplet']?.toString().trim() ?? '';

                final nomAuth = user.displayName?.trim() ?? '';

                final nomUtilisateur = nomFirestore.isNotEmpty
                    ? nomFirestore
                    : nomAuth.isNotEmpty
                        ? nomAuth
                        : 'Membre';

                return Text(
                  'Bonjour, $nomUtilisateur',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                );
              },
            ),

            const SizedBox(height: 8),

            const Text(
              "Que souhaitez-vous lire aujourd'hui ?",
              style: TextStyle(
                fontSize: 14,
                color: secondary,
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              'Nouveautés',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),

            const SizedBox(height: 15),

            SizedBox(
              height: 210,
              child: StreamBuilder<
                  QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('livres')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: brown,
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return const Center(
                      child: Text(
                        'Erreur de chargement des livres.',
                        style: TextStyle(color: brown),
                      ),
                    );
                  }

                  final documents = snapshot.data?.docs ?? [];

                  if (documents.isEmpty) {
                    return const Center(
                      child: Text(
                        'Aucun livre disponible.',
                        style: TextStyle(color: secondary),
                      ),
                    );
                  }

                  final livres = documents.take(6).toList();

                  return ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: livres.length,
                    itemBuilder: (context, index) {
                      final document = livres[index];
                      final data = document.data();

                      final livre = <String, String>{
                        'id': document.id,
                        'titre': data['titre']?.toString() ?? '',
                        'auteur': data['auteur']?.toString() ?? '',
                        'categorie':
                            data['categorie']?.toString() ?? '',
                      };

                      return _bookCard(context, livre);
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              'Événements à venir',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),

            const SizedBox(height: 15),

            StreamBuilder<
                QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('event')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: brown,
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return const Text(
                    'Erreur de chargement des événements.',
                    style: TextStyle(color: secondary),
                  );
                }

                final evenements = snapshot.data?.docs ?? [];

                if (evenements.isEmpty) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text(
                      'Aucun événement disponible.',
                      style: TextStyle(color: secondary),
                    ),
                  );
                }

                final evenement = evenements.first.data();

                return _eventCard(
                  context,
                  evenement['titre']?.toString() ?? '',
                  evenement['date']?.toString() ?? '',
                  evenement['heure']?.toString() ?? '',
                );
              },
            ),

            const SizedBox(height: 20),

            Center(
              child: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const EvenementsScreen(),
                    ),
                  );
                },
                child: const Text(
                  'Voir tous les événements',
                  style: TextStyle(
                    color: brown,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: brown,
        unselectedItemColor: secondary,
        type: BottomNavigationBarType.fixed,
        onTap: (index) => _navigate(context, index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_outlined),
            label: 'Catalogue',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.book_outlined),
            label: 'Mes Emprunts',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.event_outlined),
            label: 'Événements',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.message_outlined),
            label: 'Messages',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _bookCard(
    BuildContext context,
    Map<String, String> livre,
  ) {
    return InkWell(
      onTap: () => _ouvrirLivre(context, livre),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 145,
        margin: const EdgeInsets.only(right: 15),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFE5DCD3),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 95,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFEADFD4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.menu_book,
                size: 40,
                color: brown,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              livre['titre'] ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),

            const SizedBox(height: 3),

            Text(
              livre['auteur'] ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: secondary,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Voir détails',
              style: TextStyle(
                fontSize: 11,
                color: brown,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _eventCard(
    BuildContext context,
    String title,
    String date,
    String heure,
  ) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const EvenementsScreen(),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: brown,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.event,
              color: Colors.white,
              size: 35,
            ),

            const SizedBox(width: 15),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    '$date  •  $heure',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
