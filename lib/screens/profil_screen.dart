
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  static const Color beige = Color(0xFFF8F4EF);
  static const Color brown = Color(0xFF6B4F3A);
  static const Color secondaryBrown = Color(0xFFA67C52);
  static const Color textBrown = Color(0xFF3E2F25);

  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  String oldName = '';
  String oldEmail = '';
  String oldPhone = '';
  String dateInscription = 'Non disponible';

  bool isEditing = false;
  bool isLoading = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
      return;
    }

    try {
      final document = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final data = document.data();

      String name = user.displayName ?? '';

      if (name.isEmpty && data != null) {
        name = data['nomComplet'] ??
            '${data['prenom'] ?? ''} ${data['nom'] ?? ''}'.trim();
      }

      final email = user.email ?? '';
      final phone = data?['telephone'] ?? '';

      String date = 'Non disponible';

      if (data?['dateCreation'] is Timestamp) {
        final dateTime =
            (data!['dateCreation'] as Timestamp).toDate();

        date =
            '${dateTime.day.toString().padLeft(2, '0')}/'
            '${dateTime.month.toString().padLeft(2, '0')}/'
            '${dateTime.year}';
      }

      if (!mounted) return;

      setState(() {
        oldName = name;
        oldEmail = email;
        oldPhone = phone.toString();
        dateInscription = date;

        nameController.text = name;
        phoneController.text = phone.toString();

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur de chargement du profil : $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  Future<void> saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    setState(() {
      isSaving = true;
    });

    try {
      final newName = nameController.text.trim();
      final newPhone = phoneController.text.trim();

      // Séparer le prénom et le nom
      final nameParts = newName.split(RegExp(r'\s+'));

      final prenom = nameParts.first;
      final nom = nameParts.skip(1).join(' ');

      // Préparer les références Firestore
      final usersRef = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid);

      final publicProfileRef = FirebaseFirestore.instance
          .collection('public_profiles')
          .doc(user.uid);

      // Mettre à jour les deux collections ensemble
      final batch = FirebaseFirestore.instance.batch();

      batch.update(usersRef, {
        'prenom': prenom,
        'nom': nom,
        'nomComplet': newName,
        'telephone': newPhone,
      });

      batch.update(publicProfileRef, {
        'prenom': prenom,
        'nom': nom,
      });

      await batch.commit();

      // Mettre à jour le nom dans Firebase Authentication
      await user.updateDisplayName(newName);

      if (!mounted) return;

      setState(() {
        oldName = newName;
        oldPhone = newPhone;

        isEditing = false;
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil modifié avec succès !'),
          backgroundColor: Color(0xFF5E8C61),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de la modification : $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void editProfile() {
    setState(() {
      nameController.text = oldName;
      phoneController.text = oldPhone;
      isEditing = true;
    });
  }

  void cancelEditing() {
    setState(() {
      nameController.text = oldName;
      phoneController.text = oldPhone;
      isEditing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: beige,
        elevation: 0,
        iconTheme: const IconThemeData(color: brown),
        title: const Text(
          'Mon Profil',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: brown),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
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

                    Text(
                      oldName.isEmpty ? 'Utilisateur' : oldName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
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

                    if (isEditing) ...[
                      _editField(
                        controller: nameController,
                        label: 'Nom complet',
                        icon: Icons.person_outline,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Veuillez saisir votre nom';
                          }
                          return null;
                        },
                      ),

                      _editField(
                        controller: phoneController,
                        label: 'Téléphone',
                        icon: Icons.phone_outlined,
                      ),

                      _infoCard(
                        Icons.email_outlined,
                        'Adresse email',
                        oldEmail,
                      ),
                    ] else ...[
                      _infoCard(
                        Icons.email_outlined,
                        'Adresse email',
                        oldEmail,
                      ),

                      _infoCard(
                        Icons.phone_outlined,
                        'Téléphone',
                        oldPhone.isEmpty
                            ? 'Non renseigné'
                            : oldPhone,
                      ),

                      _infoCard(
                        Icons.calendar_month_outlined,
                        'Date d’inscription',
                        dateInscription,
                      ),
                    ],

                    const SizedBox(height: 25),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: isSaving
                            ? null
                            : isEditing
                                ? saveProfile
                                : editProfile,
                        icon: isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Icon(
                                isEditing ? Icons.save : Icons.edit,
                              ),
                        label: Text(
                          isSaving
                              ? 'Enregistrement...'
                              : isEditing
                                  ? 'Enregistrer les modifications'
                                  : 'Modifier mon profil',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: brown,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.all(15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    if (isEditing)
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: isSaving ? null : cancelEditing,
                          child: const Text('Annuler'),
                        ),
                      ),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Retour'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: brown,
                          side: const BorderSide(color: brown),
                          padding: const EdgeInsets.all(15),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _editField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: secondaryBrown),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(
              color: Color(0xFFE5DCD3),
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoCard(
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
        leading: Icon(
          icon,
          color: secondaryBrown,
          size: 28,
        ),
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
