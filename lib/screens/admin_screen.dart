
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'ajouter_livre_screen.dart';
import 'emprunts_admin_screen.dart';
import 'gerer_livres_screen.dart';
import 'gerer_membres_screen.dart';
import 'gerer_evenements_screen.dart';
import 'moderer_messages_screen.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  static const Color beige = Color(0xFFF8F4EF);
  static const Color brown = Color(0xFF6B4F3A);

  Future<void> _deconnexion(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur de déconnexion : $e')),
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
        title: const Text(
          'Espace Bibliothécaire',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Déconnexion',
            icon: const Icon(Icons.logout, color: brown),
            onPressed: () => _deconnexion(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Bienvenue dans votre espace de gestion',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: brown,
            ),
          ),
          const SizedBox(height: 25),

          _adminItem(
            context,
            icon: Icons.add_box_outlined,
            title: 'Ajouter un livre',
            subtitle: 'Ajouter un livre au catalogue',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AjouterLivreScreen(),
                ),
              );
            },
          ),

          _adminItem(
            context,
            icon: Icons.library_books_outlined,
            title: 'Gérer les livres',
            subtitle: 'Consulter, modifier et supprimer des livres',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const GererLivresScreen(),
                ),
              );
            },
          ),

          _adminItem(
            context,
            icon: Icons.people_outline,
            title: 'Gérer les membres',
            subtitle: 'Consulter et gérer les membres',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const GererMembresScreen(),
                ),
              );
            },
          ),

          _adminItem(
            context,
            icon: Icons.assignment_outlined,
            title: 'Emprunts et retours',
            subtitle: 'Valider les emprunts et les retours',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const EmpruntsAdminScreen(),
                ),
              );
            },
          ),

          _adminItem(
            context,
            icon: Icons.message_outlined,
            title: 'Modérer les messages',
            subtitle: 'Consulter et supprimer les messages inappropriés',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ModererMessagesScreen(),
                ),
              );
            },
          ),

          _adminItem(
            context,
            icon: Icons.event_outlined,
            title: 'Publier les événements',
            subtitle: 'Ajouter, modifier et supprimer les événements',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const GererEvenementsScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _adminItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(15),
        leading: Icon(icon, color: brown, size: 30),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: brown,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
        ),
        onTap: onTap,
      ),
    );
  }
}
