
import 'package:flutter/material.dart';

class EvenementsScreen extends StatefulWidget {
  const EvenementsScreen({super.key});

  @override
  State<EvenementsScreen> createState() =>
      _EvenementsScreenState();
}

class _EvenementsScreenState extends State<EvenementsScreen> {
  static const Color beige = Color(0xFFF8F4EF);
  static const Color brown = Color(0xFF6B4F3A);
  static const Color secondary = Color(0xFF8A7A6D);

  final Set<String> participations = {};

  final List<Map<String, String>> evenements = [
    {
      'titre': 'Club de lecture',
      'date': 'Samedi 20 décembre 2026',
      'heure': '15:00',
      'lieu': 'Bibliothèque centrale',
      'description':
          'Un moment de partage autour de nos livres préférés.',
    },
    {
      'titre': 'Rencontre avec un auteur',
      'date': 'Mardi 23 décembre 2026',
      'heure': '10:00',
      'lieu': 'Salle de lecture',
      'description':
          'Découvrez le parcours et les œuvres d’un auteur.',
    },
    {
      'titre': 'Atelier d’écriture',
      'date': 'Samedi 27 décembre 2026',
      'heure': '14:00',
      'lieu': 'Espace culturel',
      'description':
          'Développez votre créativité à travers l’écriture.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: beige,
        elevation: 0,
        title: const Text(
          'Événements',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: brown),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Découvrez nos événements 📚',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: brown,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Participez à la vie de notre bibliothèque.',
            style: TextStyle(color: secondary),
          ),
          const SizedBox(height: 20),

          ...evenements.map((event) {
            final titre = event['titre']!;
            final inscrit = participations.contains(titre);

            return Card(
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.event,
                      color: brown,
                      size: 30,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      titre,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: brown,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text('📅 ${event['date']}'),
                    Text('🕒 ${event['heure']}'),
                    Text('📍 ${event['lieu']}'),
                    const SizedBox(height: 10),
                    Text(
                      event['description']!,
                      style: const TextStyle(color: secondary),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: inscrit
                            ? null
                            : () {
                                setState(() {
                                  participations.add(titre);
                                });

                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Votre participation à $titre a été enregistrée !',
                                    ),
                                  ),
                                );
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: brown,
                          disabledBackgroundColor:
                              const Color(0xFF5E8C61),
                          foregroundColor: Colors.white,
                          disabledForegroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          inscrit ? 'Inscrit(e) ✓' : 'Participer',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
