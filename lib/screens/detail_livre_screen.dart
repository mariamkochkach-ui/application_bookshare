
import 'package:flutter/material.dart';
import 'emprunts_screen.dart';

class DetailLivreScreen extends StatelessWidget {
  final String titre;
  final String auteur;
  final String categorie;

  const DetailLivreScreen({
    super.key,
    required this.titre,
    required this.auteur,
    required this.categorie,
  });

  static const Color beige = Color(0xFFF8F4EF);
  static const Color brown = Color(0xFF6B4F3A);

  void demanderEmprunt(BuildContext context) {
    EmpruntsScreen.demandes.add({
      'titre': titre,
      'auteur': auteur,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: beige,
        elevation: 0,
        title: const Text(
          'Détails du livre',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: brown),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 25),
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
              titre,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: brown,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              auteur,
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF8A7A6D),
              ),
            ),
            const SizedBox(height: 20),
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
                categorie,
                style: const TextStyle(
                  color: brown,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  demanderEmprunt(context);
                },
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
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
