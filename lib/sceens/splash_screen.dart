import 'package:flutter/material.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F4EF),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Book icon
            Icon(
              Icons.menu_book_rounded,
              size: 80,
              color: Color(0xFF6B4F3A),
            ),

            const SizedBox(height: 20),

            // App name
            const Text(
              'BookShare',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6B4F3A),
              ),
            ),

            const SizedBox(height: 8),

            // Subtitle
            const Text(
              'Votre bibliothèque, partout avec vous',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF8A7A6D),
              ),
            ),
          ],
        ),
      ),
    );
  }
}