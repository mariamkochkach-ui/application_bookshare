
import 'package:flutter/material.dart';
import '../screens/messagerie_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const Color brown = Color(0xFF6B4F3A);
  static const Color beige = Color(0xFFF8F4EF);

  @override
  Widget build(BuildContext context) {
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
            fontSize: 23,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.notifications_none,
              color: brown,
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.person_outline,
              color: brown,
            ),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Bienvenue sur BookShare 👋',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: brown,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Découvrez votre prochain livre préféré.',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF8A7A6D),
              ),
            ),

            const SizedBox(height: 25),

            TextField(
              decoration: InputDecoration(
                hintText: 'Rechercher un livre...',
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

            const SizedBox(height: 28),

            const Text(
              'Catégories',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: brown,
              ),
            ),

            const SizedBox(height: 15),

            SizedBox(
              height: 45,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _category('Roman'),
                  _category('Science'),
                  _category('Histoire'),
                  _category('Informatique'),
                ],
              ),
            ),

            const SizedBox(height: 28),

            const Text(
              'Livres populaires',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: brown,
              ),
            ),

            const SizedBox(height: 15),

            _bookCard(
              title: 'Le Petit Prince',
              author: 'Antoine de Saint-Exupéry',
              category: 'Roman',
              icon: Icons.auto_stories,
            ),

            _bookCard(
              title: 'Les Misérables',
              author: 'Victor Hugo',
              category: 'Classique',
              icon: Icons.menu_book,
            ),

            _bookCard(
              title: 'Clean Code',
              author: 'Robert C. Martin',
              category: 'Informatique',
              icon: Icons.computer,
            ),

            const SizedBox(height: 20),

            // Bouton Messagerie
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const MessagerieScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.message_outlined),
                label: const Text('Ouvrir la messagerie'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: brown,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: brown,
        unselectedItemColor: const Color(0xFF8A7A6D),
        backgroundColor: Colors.white,
        currentIndex: 0,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Catalogue',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark_border),
            label: 'Favoris',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  static Widget _category(String name) {
    return Container(
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: brown,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        name,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
        ),
      ),
    );
  }

  static Widget _bookCard({
    required String title,
    required String author,
    required String category,
    required IconData icon,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 65,
            height: 85,
            decoration: BoxDecoration(
              color: const Color(0xFFEDE2D6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 35,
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
                    color: brown,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  author,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF8A7A6D),
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  category,
                  style: const TextStyle(
                    fontSize: 12,
                    color: brown,
                  ),
                ),
              ],
            ),
          ),

          const Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: brown,
          ),
        ],
      ),
    );
  }
}
