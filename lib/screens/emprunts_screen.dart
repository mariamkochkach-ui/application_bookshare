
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
            : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('emprunts')
                    .where('uid', isEqualTo: user.uid)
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
                        'Erreur de chargement des emprunts.',
                      ),
                    );
                  }

                  final emprunts = snapshot.data?.docs ?? [];

                  final demandes = emprunts.where((doc) {
                    return doc.data()['statut'] == 'En attente';
                  }).toList();

                  final enCours = emprunts.where((doc) {
                    return doc.data()['statut'] == 'En cours';
                  }).toList();

                  final historique = emprunts.where((doc) {
                    final statut = doc.data()['statut'];
                    return statut == 'Retourné' ||
                        statut == 'Refusé';
                  }).toList();

                  return TabBarView(
                    children: [
                      _buildList(
                        demandes,
                        'Aucune demande pour le moment',
                      ),
                      _buildList(
                        enCours,
                        'Aucun emprunt en cours',
                      ),
                      _buildList(
                        historique,
                        'Aucun historique disponible',
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }

  Widget _buildList(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> emprunts,
    String emptyMessage,
  ) {
    if (emprunts.isEmpty) {
      return _buildEmptyState(
        Icons.menu_book_outlined,
        emptyMessage,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: emprunts.length,
      itemBuilder: (context, index) {
        final data = emprunts[index].data();
        final statut = data['statut']?.toString() ?? 'En attente';

        IconData statusIcon;
        Color statusColor;

        switch (statut) {
          case 'En cours':
            statusIcon = Icons.menu_book;
            statusColor = Colors.blue;
            break;
          case 'Retourné':
            statusIcon = Icons.check_circle_outline;
            statusColor = Colors.green;
            break;
          case 'Refusé':
            statusIcon = Icons.cancel_outlined;
            statusColor = Colors.red;
            break;
          default:
            statusIcon = Icons.hourglass_empty;
            statusColor = brown;
        }

        return Card(
          color: Colors.white,
          margin: const EdgeInsets.only(bottom: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(15),
            leading: const CircleAvatar(
              backgroundColor: beige,
              child: Icon(
                Icons.menu_book,
                color: brown,
              ),
            ),
            title: Text(
              data['titre']?.toString() ?? 'Livre sans titre',
              style: const TextStyle(
                color: brown,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data['auteur']?.toString() ?? ''),
                  const SizedBox(height: 5),
                  Text(
                    'Statut : $statut',
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (data['dateDemande'] is Timestamp)
                    Text(
                      'Date de demande : '
                      '${_formatDate(data['dateDemande'])}',
                    ),
                  if (data['dateRetour'] is Timestamp)
                    Text(
                      'Date de retour : '
                      '${_formatDate(data['dateRetour'])}',
                    ),
                ],
              ),
            ),
            isThreeLine: true,
            trailing: Icon(
              statusIcon,
              color: statusColor,
            ),
          ),
        );
      },
    );
  }

  String _formatDate(dynamic value) {
    if (value is! Timestamp) return '';

    final date = value.toDate();

    return '${date.day}/${date.month}/${date.year}';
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
