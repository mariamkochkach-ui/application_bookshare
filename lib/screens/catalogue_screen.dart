
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'detail_livre_screen.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  static const Color beige = Color(0xFFF8F4EF);
  static const Color brown = Color(0xFF6B4F3A);

  final TextEditingController searchController =
      TextEditingController();

  String recherche = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void ouvrirDetails(Map<String, String> livre) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailLivreScreen(
          livreId: livre['id']!,
          titre: livre['titre']!,
          auteur: livre['auteur']!,
          categorie: livre['categorie']!,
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
        title: const Text(
          'Catalogue',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: brown),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() {
                  recherche = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Rechercher un livre ou un auteur',
                prefixIcon: const Icon(
                  Icons.search,
                  color: brown,
                ),
                suffixIcon: recherche.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          searchController.clear();
                          setState(() {
                            recherche = '';
                          });
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<
                QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('livres')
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
                    child: Text(
                      'Erreur lors du chargement des livres',
                      style: TextStyle(color: brown),
                    ),
                  );
                }

                final documents = snapshot.data?.docs ?? [];

                final livres = documents.map((doc) {
                  final data = doc.data();

                  return <String, String>{
                    'id': doc.id,
                    'titre': data['titre']?.toString() ?? '',
                    'auteur': data['auteur']?.toString() ?? '',
                    'categorie':
                        data['categorie']?.toString() ?? '',
                  };
                }).toList();

                final texte = recherche.toLowerCase().trim();

                final resultats = livres.where((livre) {
                  return livre['titre']!
                          .toLowerCase()
                          .contains(texte) ||
                      livre['auteur']!
                          .toLowerCase()
                          .contains(texte) ||
                      livre['categorie']!
                          .toLowerCase()
                          .contains(texte);
                }).toList();

                if (livres.isEmpty) {
                  return const Center(
                    child: Text(
                      'Aucun livre disponible',
                      style: TextStyle(
                        color: brown,
                        fontSize: 17,
                      ),
                    ),
                  );
                }

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                      child: Row(
                        children: [
                          const Text(
                            'Tous les livres',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: brown,
                            ),
                          ),
                          const Spacer(),
                          Text('${resultats.length} livres'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: resultats.isEmpty
                          ? const Center(
                              child: Text(
                                'Aucun livre trouvé',
                                style: TextStyle(
                                  color: brown,
                                  fontSize: 17,
                                ),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: resultats.length,
                              itemBuilder: (context, index) {
                                final livre = resultats[index];

                                return Card(
                                  color: Colors.white,
                                  margin: const EdgeInsets.only(
                                    bottom: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(15),
                                  ),
                                  child: ListTile(
                                    onTap: () {
                                      ouvrirDetails(livre);
                                    },
                                    leading: const CircleAvatar(
                                      backgroundColor: beige,
                                      child: Icon(
                                        Icons.menu_book,
                                        color: brown,
                                      ),
                                    ),
                                    title: Text(
                                      livre['titre']!,
                                      style: const TextStyle(
                                        color: brown,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '${livre['auteur']}\n'
                                      '${livre['categorie']}',
                                    ),
                                    isThreeLine: true,
                                    trailing: const Icon(
                                      Icons.arrow_forward_ios,
                                      color: brown,
                                      size: 16,
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
