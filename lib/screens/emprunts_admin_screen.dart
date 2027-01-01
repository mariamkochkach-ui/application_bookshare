
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EmpruntsAdminScreen extends StatelessWidget {
  const EmpruntsAdminScreen({super.key});

  static const Color beige = Color(0xFFF8F4EF);
  static const Color brown = Color(0xFF6B4F3A);
  static const Color secondary = Color(0xFF8A7A6D);

  Future<void> _changerStatut(
    BuildContext context,
    String empruntId,
    String nouveauStatut,
  ) async {
    try {
      final Map<String, dynamic> modifications = {
        'statut': nouveauStatut,
      };

      if (nouveauStatut == 'Retourné') {
        modifications['dateRetour'] =
            FieldValue.serverTimestamp();
      }

      await FirebaseFirestore.instance
          .collection('emprunts')
          .doc(empruntId)
          .update(modifications);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            nouveauStatut == 'En cours'
                ? 'Emprunt accepté avec succès.'
                : nouveauStatut == 'Refusé'
                    ? 'Demande refusée.'
                    : 'Retour du livre enregistré.',
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    }
  }

  Future<void> _confirmerAction(
    BuildContext context,
    String empruntId,
    String statut,
    String titre,
  ) async {
    final confirmation = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        String message;

        if (statut == 'En cours') {
          message =
              'Voulez-vous accepter la demande de "$titre" ?';
        } else if (statut == 'Refusé') {
          message =
              'Voulez-vous refuser la demande de "$titre" ?';
        } else {
          message =
              'Confirmer le retour du livre "$titre" ?';
        }

        return AlertDialog(
          backgroundColor: beige,
          title: const Text(
            'Confirmation',
            style: TextStyle(
              color: brown,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text(
                'Annuler',
                style: TextStyle(color: secondary),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: brown,
                foregroundColor: Colors.white,
              ),
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: const Text('Confirmer'),
            ),
          ],
        );
      },
    );

    if (confirmation == true && context.mounted) {
      await _changerStatut(
        context,
        empruntId,
        statut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: beige,
        appBar: AppBar(
          backgroundColor: beige,
          elevation: 0,
          iconTheme: const IconThemeData(color: brown),
          title: const Text(
            'Gestion des emprunts',
            style: TextStyle(
              color: brown,
              fontWeight: FontWeight.bold,
            ),
          ),
          bottom: const TabBar(
            labelColor: brown,
            unselectedLabelColor: Colors.grey,
            indicatorColor: brown,
            tabs: [
              Tab(text: 'Demandes'),
              Tab(text: 'En cours'),
              Tab(text: 'Historique'),
            ],
          ),
        ),
        body: StreamBuilder<
            QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('emprunts')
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
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'Erreur de chargement. Vérifiez les permissions Firestore.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: secondary),
                  ),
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
                  context,
                  demandes,
                  'Aucune demande en attente.',
                ),
                _buildList(
                  context,
                  enCours,
                  'Aucun emprunt en cours.',
                ),
                _buildList(
                  context,
                  historique,
                  'Aucun historique disponible.',
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> emprunts,
    String emptyMessage,
  ) {
    if (emprunts.isEmpty) {
      return Center(
        child: Text(
          emptyMessage,
          style: const TextStyle(
            color: brown,
            fontSize: 16,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: emprunts.length,
      itemBuilder: (context, index) {
        final document = emprunts[index];
        final data = document.data();

        final titre =
            data['titre']?.toString() ?? 'Livre sans titre';
        final auteur =
            data['auteur']?.toString() ?? '';
        final statut =
            data['statut']?.toString() ?? 'En attente';
        final uid = data['uid']?.toString() ?? '';

        return Card(
          color: Colors.white,
          margin: const EdgeInsets.only(bottom: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: const BorderSide(
              color: Color(0xFFE5DCD3),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titre,
                  style: const TextStyle(
                    color: brown,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text('Auteur : $auteur'),
                const SizedBox(height: 5),
                Text(
                  'Utilisateur : $uid',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                if (data['dateDemande'] is Timestamp)
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text(
                      'Date de demande : '
                      '${_formatDate(data['dateDemande'])}',
                    ),
                  ),
                if (data['dateRetour'] is Timestamp)
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text(
                      'Date de retour : '
                      '${_formatDate(data['dateRetour'])}',
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  'Statut : $statut',
                  style: const TextStyle(
                    color: brown,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                if (statut == 'En attente')
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          _confirmerAction(
                            context,
                            document.id,
                            'En cours',
                            titre,
                          );
                        },
                        icon: const Icon(Icons.check),
                        label: const Text('Accepter'),
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                        ),
                        onPressed: () {
                          _confirmerAction(
                            context,
                            document.id,
                            'Refusé',
                            titre,
                          );
                        },
                        icon: const Icon(Icons.close),
                        label: const Text('Refuser'),
                      ),
                    ],
                  ),
                if (statut == 'En cours')
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: brown,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        _confirmerAction(
                          context,
                          document.id,
                          'Retourné',
                          titre,
                        );
                      },
                      icon: const Icon(
                        Icons.assignment_turned_in,
                      ),
                      label: const Text(
                        'Enregistrer le retour',
                      ),
                    ),
                  ),
              ],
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
}
