
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class GererEvenementsScreen extends StatefulWidget {
  const GererEvenementsScreen({super.key});

  @override
  State<GererEvenementsScreen> createState() =>
      _GererEvenementsScreenState();
}

class _GererEvenementsScreenState
    extends State<GererEvenementsScreen> {
  static const Color beige = Color(0xFFF8F4EF);
  static const Color brown = Color(0xFF6B4F3A);
  static const Color secondary = Color(0xFF8A7A6D);

  final CollectionReference<Map<String, dynamic>> _events =
      FirebaseFirestore.instance.collection('event');

  Future<void> _ouvrirFormulaire({
    String? id,
    Map<String, dynamic>? evenement,
  }) async {
    final titreController = TextEditingController(
      text: evenement?['titre']?.toString() ?? '',
    );
    final dateController = TextEditingController(
      text: evenement?['date']?.toString() ?? '',
    );
    final heureController = TextEditingController(
      text: evenement?['heure']?.toString() ?? '',
    );
    final lieuController = TextEditingController(
      text: evenement?['lieu']?.toString() ?? '',
    );
    final descriptionController = TextEditingController(
      text: evenement?['description']?.toString() ?? '',
    );

    final formKey = GlobalKey<FormState>();

    try {
      final enregistrer = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: beige,
            title: Text(
              id == null
                  ? 'Ajouter un événement'
                  : 'Modifier l’événement',
              style: const TextStyle(
                color: brown,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _champ(titreController, 'Titre'),
                    _champ(dateController, 'Date'),
                    _champ(heureController, 'Heure'),
                    _champ(lieuController, 'Lieu'),
                    _champ(
                      descriptionController,
                      'Description',
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
            ),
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
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    Navigator.pop(dialogContext, true);
                  }
                },
                child: const Text('Enregistrer'),
              ),
            ],
          );
        },
      );

      if (enregistrer != true || !mounted) return;

      final donnees = {
        'titre': titreController.text.trim(),
        'date': dateController.text.trim(),
        'heure': heureController.text.trim(),
        'lieu': lieuController.text.trim(),
        'description': descriptionController.text.trim(),
      };

      if (id == null) {
        await _events.add({
          ...donnees,
          'dateAjout': FieldValue.serverTimestamp(),
        });
      } else {
        await _events.doc(id).update(donnees);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            id == null
                ? 'Événement ajouté avec succès.'
                : 'Événement modifié avec succès.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    } finally {
      titreController.dispose();
      dateController.dispose();
      heureController.dispose();
      lieuController.dispose();
      descriptionController.dispose();
    }
  }

  Widget _champ(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Veuillez remplir ce champ.';
          }
          return null;
        },
      ),
    );
  }

  Future<void> _supprimerEvenement(String id) async {
    final confirmer = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: beige,
        title: const Text(
          'Supprimer l’événement',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          'Voulez-vous vraiment supprimer cet événement ?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text(
              'Annuler',
              style: TextStyle(color: secondary),
            ),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text(
              'Supprimer',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmer != true || !mounted) return;

    try {
      await _events.doc(id).delete();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Événement supprimé avec succès.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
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
        iconTheme: const IconThemeData(color: brown),
        title: const Text(
          'Gérer les événements',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: brown,
        foregroundColor: Colors.white,
        onPressed: () => _ouvrirFormulaire(),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _events.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: brown),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Erreur de chargement des événements.',
                style: TextStyle(color: secondary),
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
            padding: const EdgeInsets.all(16),
            itemCount: evenements.length,
            itemBuilder: (context, index) {
              final document = evenements[index];
              final event = document.data();

              final titre = event['titre']?.toString() ?? '';
              final date = event['date']?.toString() ?? '';
              final heure = event['heure']?.toString() ?? '';
              final lieu = event['lieu']?.toString() ?? '';
              final description =
                  event['description']?.toString() ?? '';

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
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Date : $date'),
                      Text('Heure : $heure'),
                      Text('Lieu : $lieu'),
                      const SizedBox(height: 6),
                      Text(
                        description,
                        style: const TextStyle(color: secondary),
                      ),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            tooltip: 'Modifier',
                            onPressed: () => _ouvrirFormulaire(
                              id: document.id,
                              evenement: event,
                            ),
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: brown,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Supprimer',
                            onPressed: () =>
                                _supprimerEvenement(document.id),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                          ),
                        ],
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
