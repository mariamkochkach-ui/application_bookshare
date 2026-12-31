
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/admin_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Déconnexion automatique au démarrage
  await FirebaseAuth.instance.signOut();

  runApp(const BookShareApp());
}

class BookShareApp extends StatelessWidget {
  const BookShareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, authSnapshot) {
          if (authSnapshot.connectionState ==
              ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }

          final user = authSnapshot.data;

          if (user == null) {
            return const LoginScreen();
          }

          return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .snapshots(),
            builder: (context, userSnapshot) {
              if (userSnapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              if (userSnapshot.hasError) {
                return const Scaffold(
                  body: Center(
                    child: Text(
                      'Erreur de chargement du compte.',
                    ),
                  ),
                );
              }

              if (!userSnapshot.hasData ||
                  !userSnapshot.data!.exists) {
                return const Scaffold(
                  body: Center(
                    child: Text(
                      'Profil utilisateur introuvable.',
                    ),
                  ),
                );
              }

              final data = userSnapshot.data!.data()!;
              final role = data['role'];

              if (role == 'Bibliothécaire') {
                return const AdminScreen();
              }

              if (role == 'Membre') {
                return const HomeScreen();
              }

              return const Scaffold(
                body: Center(
                  child: Text('Rôle utilisateur non reconnu.'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
