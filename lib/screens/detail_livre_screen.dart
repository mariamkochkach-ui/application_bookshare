
import 'package:flutter/material.dart';
import 'emprunts_screen.dart';

class DetailLivreScreen extends StatefulWidget {
  final String titre;
  final String auteur;
  final String categorie;
  final String disponibilite;

  const DetailLivreScreen({
    super.key,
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

  int note = 0;
  final TextEditingController avisController = TextEditingController();

  void demanderEmprunt() {
    EmpruntsScreen.demandes.add({
      'titre': widget.titre,
      'auteur': widget.auteur,
    });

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
  }

  void envoyerAvis() {
    if (note == 0 || avisController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez choisir une note et écrire un avis.'),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Votre avis est prêt.'),
      ),
    );
  }

  @override
  void dispose() {
    avisController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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

            // Couverture du livre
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

            // Titre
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

            // Auteur
            Text(
              widget.auteur,
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF8A7A6D),
              ),
            ),

            const SizedBox(height: 18),

            // Catégorie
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

            // Disponibilité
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
                        color: Color(0xFF8A7A6D),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // Demande d'emprunt
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: demanderEmprunt,
                style: ElevatedButton.styleFrom(
                  backgroundColor: brown,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Demander un emprunt',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Évaluation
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
                  onPressed: () {
                    setState(() {
                      note = index + 1;
                    });
                  },
                  icon: Icon(
                    index < note ? Icons.star : Icons.star_border,
                    color: const Color(0xFFA67C52),
                    size: 32,
                  ),
                );
              }),
            ),

            const SizedBox(height: 15),

            // Avis
            TextField(
              controller: avisController,
              maxLines: 3,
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
                onPressed: envoyerAvis,
                style: OutlinedButton.styleFrom(
                  foregroundColor: brown,
                  side: const BorderSide(color: brown),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text('Envoyer mon avis'),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
