
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class GererLivresScreen extends StatelessWidget {
  const GererLivresScreen({super.key});

  static const Color beige = Color(0xFFF8F4EF);
  static const Color brown = Color(0xFF6B4F3A);
  static const Color textColor = Color(0xFF3E2F25);
  static const Color secondaryText = Color(0xFF8A7A6D);

  Future<void> _modifierLivre(
    BuildContext context,
    String id,
    Map<String, dynamic> livre,
  ) async {
    final titreController = TextEditingController(
      text: livre['titre']?.toString() ?? '',
    );
    final auteurController = TextEditingController(
      text: livre['auteur']?.toString() ?? '',
    );
    final isbnController = TextEditingController(
      text: livre['isbn']?.toString() ?? '',
    );
    final codeBarresController = TextEditingController(
      text: livre['codeBarres']?.toString() ?? '',
    );
    final resumeController = TextEditingController(
      text: livre['resume']?.toString() ?? '',
    );
    final tagsController = TextEditingController(
      text: livre['tags'] is List
          ? (livre['tags'] as List).join(', ')
          : '',
    );

    final formKey = GlobalKey<FormState>();

    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          bool loading = false;

          return StatefulBuilder(
            builder: (dialogStateContext, setDialogState) {
              return AlertDialog(
                backgroundColor: beige,
                title: const Text(
                  'Modifier le livre',
                  style: TextStyle(
                    color: brown,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                content: SizedBox(
                  width: 450,
                  child: SingleChildScrollView(
                    child: Form(
                      key: formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _champ(
                            titreController,
                            'Titre',
                            obligatoire: true,
                          ),
                          _champ(
                            auteurController,
                            'Auteur',
                            obligatoire: true,
                          ),
                          _champ(isbnController, 'ISBN'),
                          _champ(
                            codeBarresController,
                            'Code-barres',
                          ),
                          _champ(
                            resumeController,
                            'Résumé',
                            maxLines: 3,
                          ),
                          _champ(
                            tagsController,
                            'Tags séparés par des virgules',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: loading
                        ? null
                        : () => Navigator.pop(dialogContext),
                    child: const Text(
                      'Annuler',
                      style: TextStyle(color: secondaryText),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: brown,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: loading
                        ? null
                        : () async {
                            if (!formKey.currentState!.validate()) {
                              return;
                            }

                            setDialogState(() {
                              loading = true;
                            });

                            try {
                              final tags = tagsController.text
                                  .split(',')
                                  .map((tag) => tag.trim())
                                  .where((tag) => tag.isNotEmpty)
                                  .toList();

                              await FirebaseFirestore.instance
                                  .collection('livres')
                                  .doc(id)
                                  .update({
                                'titre': titreController.text.trim(),
                                'auteur': auteurController.text.trim(),
                                'isbn': isbnController.text.trim(),
                                'codeBarres':
                                    codeBarresController.text.trim(),
                                'resume': resumeController.text.trim(),
                                'tags': tags,
                                'categorie': tags.isNotEmpty
                                    ? tags.first
                                    : '',
                              });

                              if (!dialogContext.mounted) return;

                              Navigator.pop(dialogContext);

                              if (!context.mounted) return;

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Livre modifié avec succès.',
                                  ),
                                ),
                              );
                            } catch (e) {
                              if (!dialogStateContext.mounted) return;

                              setDialogState(() {
                                loading = false;
                              });

                              if (!context.mounted) return;

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Erreur : $e'),
                                ),
                              );
                            }
                          },
                    child: loading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Enregistrer'),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      titreController.dispose();
      auteurController.dispose();
      isbnController.dispose();
      codeBarresController.dispose();
      resumeController.dispose();
      tagsController.dispose();
    }
  }

  Future<void> _supprimerLivre(
    BuildContext context,
    String id,
    String titre,
  ) async {
    final confirmer = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: beige,
        title: const Text(
          'Supprimer le livre',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Voulez-vous vraiment supprimer "$titre" ?',
          style: const TextStyle(color: textColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'Annuler',
              style: TextStyle(color: secondaryText),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmer != true || !context.mounted) return;

    try {
      await FirebaseFirestore.instance
          .collection('livres')
          .doc(id)
          .delete();

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Livre supprimé avec succès.'),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    }
  }

  static Widget _champ(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
    bool obligatoire = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: obligatoire
            ? (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Ce champ est obligatoire';
                }
                return null;
              }
            : null,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: beige,
        elevation: 0,
        foregroundColor: brown,
        title: const Text(
          'Gérer les livres',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('livres')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: brown),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Erreur de chargement des livres.',
                style: TextStyle(color: textColor),
              ),
            );
          }

          final livres = snapshot.data?.docs ?? [];

          if (livres.isEmpty) {
            return const Center(
              child: Text(
                'Aucun livre disponible.',
                style: TextStyle(
                  color: secondaryText,
                  fontSize: 16,
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: livres.length,
            itemBuilder: (context, index) {
              final document = livres[index];
              final livre = document.data();

              final titre =
                  livre['titre']?.toString() ?? 'Sans titre';

              final auteur =
                  livre['auteur']?.toString() ?? 'Auteur inconnu';

              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                  side: const BorderSide(
                    color: Color(0xFFE5DCD3),
                  ),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  leading: const CircleAvatar(
                    backgroundColor: beige,
                    child: Icon(
                      Icons.menu_book,
                      color: brown,
                    ),
                  ),
                  title: Text(
                    titre,
                    style: const TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    auteur,
                    style: const TextStyle(color: secondaryText),
                  ),
                  trailing: Wrap(
                    spacing: 0,
                    children: [
                      IconButton(
                        tooltip: 'Modifier',
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: brown,
                        ),
                        onPressed: () => _modifierLivre(
                          context,
                          document.id,
                          livre,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Supprimer',
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        onPressed: () => _supprimerLivre(
                          context,
                          document.id,
                          titre,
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
