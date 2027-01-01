
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AjouterLivreScreen extends StatefulWidget {
  const AjouterLivreScreen({super.key});

  @override
  State<AjouterLivreScreen> createState() => _AjouterLivreScreenState();
}

class _AjouterLivreScreenState extends State<AjouterLivreScreen> {
  static const Color beige = Color(0xFFF8F4EF);
  static const Color brown = Color(0xFF6B4F3A);
  static const Color textColor = Color(0xFF3E2F25);
  static const Color borderColor = Color(0xFFE5DCD3);

  final _formKey = GlobalKey<FormState>();

  final titreController = TextEditingController();
  final auteurController = TextEditingController();
  final isbnController = TextEditingController();
  final codeBarresController = TextEditingController();
  final resumeController = TextEditingController();
  final tagsController = TextEditingController();

  bool isLoading = false;

  @override
  void dispose() {
    titreController.dispose();
    auteurController.dispose();
    isbnController.dispose();
    codeBarresController.dispose();
    resumeController.dispose();
    tagsController.dispose();
    super.dispose();
  }

  Widget buildField({
    required String label,
    required String hint,
    required TextEditingController controller,
    int maxLines = 1,
    bool obligatoire = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: textColor,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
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
            hintText: hint,
            hintStyle: const TextStyle(
              color: Color(0xFFB5A99F),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.all(15),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: brown,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> ajouterLivre() async {
    if (isLoading || !_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception('Vous devez être connecté.');
      }

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!mounted) return;

      if (userDoc.data()?['role'] != 'Bibliothécaire') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Accès refusé : réservé au bibliothécaire.',
            ),
          ),
        );
        return;
      }

      final tags = tagsController.text
          .split(',')
          .map((tag) => tag.trim())
          .where((tag) => tag.isNotEmpty)
          .toList();

      await FirebaseFirestore.instance.collection('livres').add({
        'titre': titreController.text.trim(),
        'auteur': auteurController.text.trim(),
        'isbn': isbnController.text.trim(),
        'codeBarres': codeBarresController.text.trim(),
        'resume': resumeController.text.trim(),
        'tags': tags,
        'categorie': tags.isNotEmpty ? tags.first : '',
        'dateAjout': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Le livre a été ajouté avec succès !'),
        ),
      );

      Navigator.pop(context);
    } on FirebaseException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur Firebase : ${e.message}'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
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
          'Ajouter un livre',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Informations du livre',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Remplissez les informations du nouveau livre.',
                style: TextStyle(
                  color: Color(0xFF8A7A6D),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 25),

              buildField(
                label: 'Titre',
                hint: 'Titre du livre',
                controller: titreController,
                obligatoire: true,
              ),
              const SizedBox(height: 18),

              buildField(
                label: 'Auteur',
                hint: 'Nom de l’auteur',
                controller: auteurController,
                obligatoire: true,
              ),
              const SizedBox(height: 18),

              buildField(
                label: 'ISBN',
                hint: 'Numéro ISBN',
                controller: isbnController,
              ),
              const SizedBox(height: 18),

              buildField(
                label: 'Code-barres',
                hint: 'Code-barres du livre',
                controller: codeBarresController,
              ),
              const SizedBox(height: 20),

              const Text(
                'Image du livre',
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 25),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 38,
                      color: brown,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Ajouter une image',
                      style: TextStyle(
                        color: brown,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              buildField(
                label: 'Résumé',
                hint: 'Résumé du livre...',
                controller: resumeController,
                maxLines: 4,
              ),
              const SizedBox(height: 18),

              buildField(
                label: 'Tags',
                hint: 'Exemple : Roman, Fiction, Aventure',
                controller: tagsController,
              ),
              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: isLoading ? null : ajouterLivre,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: brown,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        brown.withValues(alpha: 0.6),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : const Text(
                          'Ajouter le livre',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
