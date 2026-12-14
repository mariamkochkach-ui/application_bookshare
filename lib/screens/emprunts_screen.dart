
import 'package:flutter/material.dart';

class EmpruntsScreen extends StatelessWidget {
  const EmpruntsScreen({super.key});

  static const Color beige = Color(0xFFF8F4EF);
  static const Color brown = Color(0xFF6B4F3A);

  // Liste des demandes d'emprunt
  static final List<Map<String, String>> demandes = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: beige,
        elevation: 0,
        title: const Text(
          'Mes emprunts',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: brown),
      ),
      body: demandes.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.menu_book_outlined,
                    size: 65,
                    color: brown,
                  ),
                  SizedBox(height: 15),
                  Text(
                    'Aucun emprunt pour le moment',
                    style: TextStyle(
                      color: brown,
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: demandes.length,
              itemBuilder: (context, index) {
                final demande = demandes[index];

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
                      demande['titre']!,
                      style: const TextStyle(
                        color: brown,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      '${demande['auteur']}\nStatut : En attente',
                    ),
                    isThreeLine: true,
                    trailing: const Icon(
                      Icons.hourglass_empty,
                      color: brown,
                    ),
                  ),
                );
              },
            ),
    );
  }
}
