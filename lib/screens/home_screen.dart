
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'catalogue_screen.dart';
import 'evenements_screen.dart';
import 'emprunts_screen.dart';
import 'messagerie_screen.dart';
import 'profil_screen.dart';
import 'login_screen.dart';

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
    switch (index) {
      case 0:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const CatalogueScreen(),
          ),
        );
        break;

      case 1:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const EmpruntsScreen(),
          ),
        );
        break;

      case 2:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const EvenementsScreen(),
          ),
        );
        break;

      case 3:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const MessagerieScreen(),
          ),
        );
        break;

      case 4:
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const ProfilScreen(),
          ),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final nomUtilisateur =
        user?.displayName?.trim().isNotEmpty == true
            ? user!.displayName!
            : 'Membre';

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
            Text(
              'Bonjour, $nomUtilisateur 👋',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              "Que souhaitez-vous lire aujourd'hui ?",
              style: TextStyle(
                fontSize: 14,
                color: secondary,
              ),
            ),

            const SizedBox(height: 25),

            TextField(
              decoration: InputDecoration(
                hintText: 'Rechercher un livre',
                prefixIcon: const Icon(
                  Icons.search,
                  color: brown,
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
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
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _bookCard(
                    'Le Petit Prince',
                    'Antoine de Saint-Exupéry',
                    true,
                  ),
                  _bookCard(
                    'L’Alchimiste',
                    'Paulo Coelho',
                    true,
                  ),
                  _bookCard(
                    'Les Misérables',
                    'Victor Hugo',
                    false,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              'Recommandés pour vous',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),

            const SizedBox(height: 15),

            _recommendedCard(
              'Une vie',
              'Guy de Maupassant',
            ),

            const SizedBox(height: 15),

            _recommendedCard(
              'L’Étranger',
              'Albert Camus',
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

            _eventCard(
              'Club de lecture',
              'Samedi 15h',
            ),

            const SizedBox(height: 30),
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
    String title,
    String author,
    bool available,
  ) {
    return Container(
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
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),

          const SizedBox(height: 3),

          Text(
            author,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              color: secondary,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            available ? 'Disponible' : 'Indisponible',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: available
                  ? const Color(0xFF5E8C61)
                  : const Color(0xFFB85C5C),
            ),
          ),
        ],
      ),
    );
  }

  Widget _recommendedCard(
    String title,
    String author,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE5DCD3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 65,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFFEADFD4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.book,
              color: brown,
            ),
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  author,
                  style: const TextStyle(
                    fontSize: 13,
                    color: secondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _eventCard(
    String title,
    String date,
  ) {
    return Container(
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

          Column(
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
                date,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
