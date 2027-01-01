
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'emprunts_screen.dart';

class DetailLivreScreen extends StatefulWidget {
  final String livreId;
  final String titre;
  final String auteur;
  final String categorie;
  final String disponibilite;

  const DetailLivreScreen({
    super.key,
    required this.livreId,
    required this.titre,
    required this.auteur,
    required this.categorie,
    this.disponibilite = 'À vérifier',
  });

  @override
  State<DetailLivreScreen> createState() => _DetailLivreScreenState();
}

class _DetailLivreScreenState extends State<DetailLivreScreen> {
  static const Color beige = Color(0xFFF8F4EF);
  static const Color brown = Color(0xFF6B4F3A);
  static const Color secondary = Color(0xFF8A7A6D);
  static const Color gold = Color(0xFFA67C52);

  int note = 0;
  bool chargement = false;
  bool envoiAvis = false;

  final TextEditingController avisController = TextEditingController();

  // Vérifier si l'utilisateur connecté est un Membre
  Future<bool> estMembre() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return false;

    final document = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    return document.exists && document.data()?['role'] == 'Membre';
  }

  Future<void> demanderEmprunt() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null || !await estMembre()) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cette fonctionnalité est réservée aux membres.'),
        ),
      );
      return;
    }

    if (!mounted) return;

    setState(() {
      chargement = true;
    });

    try {
      await FirebaseFirestore.instance.collection('emprunts').add({
        'uid': user.uid,
        'livreId': widget.livreId,
        'titre': widget.titre,
        'auteur': widget.auteur,
        'statut': 'En attente',
        'dateDemande': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Votre demande a été enregistrée !'),
        ),
      );

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const EmpruntsScreen(),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          chargement = false;
        });
      }
    }
  }

  Future<void> envoyerAvis() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null || !await estMembre()) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cette fonctionnalité est réservée aux membres.'),
        ),
      );
      return;
    }

    if (!mounted) return;

    if (note == 0 || avisController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Veuillez choisir une note et écrire un avis.',
          ),
        ),
      );
      return;
    }

    setState(() {
      envoiAvis = true;
    });

    try {
      await FirebaseFirestore.instance.collection('avis').add({
        'uid': user.uid,
        'livreId': widget.livreId,
        'titreLivre': widget.titre,
        'auteurLivre': widget.auteur,
        'note': note,
        'commentaire': avisController.text.trim(),
        'dateCreation': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      setState(() {
        note = 0;
        avisController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Votre avis a été envoyé avec succès !'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          envoiAvis = false;
        });
      }
    }
  }

  Widget afficherAvis() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('avis')
          .where('livreId', isEqualTo: widget.livreId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text(
            'Erreur lors du chargement des avis.',
            style: TextStyle(color: Colors.red),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: brown),
          );
        }

        final avis = snapshot.data?.docs ?? [];

        if (avis.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Text(
              'Aucun avis pour ce livre.',
              textAlign: TextAlign.center,
              style: TextStyle(color: secondary),
            ),
          );
        }

        return Column(
          children: avis.map((doc) {
            final data = doc.data();

            final int rating =
                (data['note'] as num?)?.toInt() ?? 0;

            final String commentaire =
                data['commentaire']?.toString() ?? '';

            return Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFFE5DCD3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: List.generate(
                      5,
                      (index) => Icon(
                        index < rating
                            ? Icons.star
                            : Icons.star_border,
                        color: gold,
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    commentaire,
                    style: const TextStyle(
                      color: brown,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

  @override
  void dispose() {
    avisController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: beige,
        elevation: 0,
        title: const Text(
          'Fiche Livre',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: brown),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 15),

            Container(
              width: 150,
              height: 190,
              decoration: BoxDecoration(
                color: const Color(0xFFEADFD4),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.menu_book,
                size: 85,
                color: brown,
              ),
            ),

            const SizedBox(height: 25),

            Text(
              widget.titre,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: brown,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              widget.auteur,
              style: const TextStyle(
                fontSize: 16,
                color: secondary,
              ),
            ),

            const SizedBox(height: 18),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFEADFD4),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                widget.categorie,
                style: const TextStyle(
                  color: brown,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 25),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: brown,
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Disponibilité :',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: brown,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.disponibilite,
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        color: secondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Actions réservées aux membres
            if (user != null) ...[
              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: chargement ? null : demanderEmprunt,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: brown,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: chargement
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : const Text(
                          'Demander un emprunt',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 30),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Évaluer ce livre',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: brown,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return IconButton(
                    onPressed: envoiAvis
                        ? null
                        : () {
                            setState(() {
                              note = index + 1;
                            });
                          },
                    icon: Icon(
                      index < note
                          ? Icons.star
                          : Icons.star_border,
                      color: gold,
                      size: 32,
                    ),
                  );
                }),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: avisController,
                maxLines: 3,
                enabled: !envoiAvis,
                decoration: InputDecoration(
                  hintText: 'Écrire un court avis sur ce livre...',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 15),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: envoiAvis ? null : envoyerAvis,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: brown,
                    side: const BorderSide(color: brown),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: envoiAvis
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: brown,
                          ),
                        )
                      : const Text('Envoyer mon avis'),
                ),
              ),
            ],

            const SizedBox(height: 30),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Avis des lecteurs',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: brown,
                ),
              ),
            ),

            const SizedBox(height: 12),

            afficherAvis(),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
