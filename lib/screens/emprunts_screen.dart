
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EmpruntsScreen extends StatelessWidget {
  const EmpruntsScreen({super.key});

  static const Color beige = Color(0xFFF8F4EF);
  static const Color brown = Color(0xFF6B4F3A);
  static const Color secondary = Color(0xFF8A7A6D);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: beige,
        appBar: AppBar(
          backgroundColor: beige,
          elevation: 0,
          iconTheme: const IconThemeData(color: brown),
          title: const Text(
            'Mes emprunts',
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
              Tab(text: 'Demandes'),
              Tab(text: 'En cours'),
              Tab(text: 'Historique'),
            ],
          ),
        ),
        body: user == null
            ? const Center(
                child: Text('Veuillez vous connecter.'),
              )
            : TabBarView(
                children: [
                  _buildDemandes(user.uid),
                  _buildEmptyState(
                    Icons.menu_book_outlined,
                    'Aucun emprunt en cours',
                  ),
                  _buildEmptyState(
                    Icons.history,
                    'Aucun historique disponible',
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildDemandes(String uid) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('emprunts')
          .where('uid', isEqualTo: uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return const Center(
            child: Text(
              'Erreur de chargement des demandes.',
            ),
          );
        }

        final demandes = snapshot.data?.docs ?? [];

        if (demandes.isEmpty) {
          return _buildEmptyState(
            Icons.menu_book_outlined,
            'Aucune demande pour le moment',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: demandes.length,
          itemBuilder: (context, index) {
            final demande = demandes[index].data();

            return Card(
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: beige,
                  child: Icon(
                    Icons.menu_book,
                    color: brown,
                  ),
                ),
                title: Text(
                  demande['titre'] ?? '',
                  style: const TextStyle(
                    color: brown,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  '${demande['auteur'] ?? ''}\n'
                  'Statut : ${demande['statut'] ?? 'En attente'}',
                ),
                isThreeLine: true,
                trailing: const Icon(
                  Icons.hourglass_empty,
                  color: brown,
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState(IconData icon, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 65,
            color: brown,
          ),
          const SizedBox(height: 15),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: brown,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
