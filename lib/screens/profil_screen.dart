
import 'package:flutter/material.dart';

class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  static const Color beige = Color(0xFFF8F4EF);
  static const Color brown = Color(0xFF6B4F3A);
  static const Color secondaryBrown = Color(0xFFA67C52);
  static const Color textBrown = Color(0xFF3E2F25);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: beige,
        elevation: 0,
        title: const Text(
          'Mon Profil',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 15),

            const CircleAvatar(
              radius: 55,
              backgroundColor: Color(0xFFE5DCD3),
              child: Icon(
                Icons.person,
                size: 65,
                color: brown,
              ),
            ),

            const SizedBox(height: 15),

            const Text(
              'Mariam Kochkach',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: textBrown,
              ),
            ),

            const SizedBox(height: 5),

            const Text(
              'Membre BookShare',
              style: TextStyle(
                color: secondaryBrown,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 30),

            _infoCard(
              Icons.email_outlined,
              'Adresse email',
              'mariam@gmail.com',
            ),

            _infoCard(
              Icons.phone_outlined,
              'Téléphone',
              'Votre numéro de téléphone',
            ),

            _infoCard(
              Icons.calendar_month_outlined,
              'Date d’inscription',
              'Décembre 2026',
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Modification bientôt disponible'),
                    ),
                  );
                },
                icon: const Icon(Icons.edit),
                label: const Text('Modifier mon profil'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: brown,
                  side: const BorderSide(color: brown),
                  padding: const EdgeInsets.all(15),
                ),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.logout),
                label: const Text('Retour'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: brown,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _infoCard(
    IconData icon,
    String title,
    String value,
  ) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: Icon(icon, color: secondaryBrown, size: 28),
        title: Text(
          title,
          style: const TextStyle(
            color: textBrown,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(value),
      ),
    );
  }
}
