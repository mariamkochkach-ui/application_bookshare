
import 'package:flutter/material.dart';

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

  final TextEditingController nameController =
      TextEditingController(text: 'Mariam Kochkach');

  final TextEditingController emailController =
      TextEditingController(text: 'mariam@gmail.com');

  final TextEditingController phoneController =
      TextEditingController();

  String oldName = 'Mariam Kochkach';
  String oldEmail = 'mariam@gmail.com';
  String oldPhone = '';

  bool isEditing = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  void saveProfile() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        oldName = nameController.text.trim();
        oldEmail = emailController.text.trim();
        oldPhone = phoneController.text.trim();
        isEditing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil modifié avec succès !'),
          backgroundColor: Color(0xFF5E8C61),
        ),
      );
    }
  }

  void editProfile() {
    setState(() {
      nameController.text = oldName;
      emailController.text = oldEmail;
      phoneController.text = oldPhone;
      isEditing = true;
    });
  }

  void cancelEditing() {
    setState(() {
      nameController.text = oldName;
      emailController.text = oldEmail;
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
      body: SingleChildScrollView(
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
                oldName,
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
                  controller: emailController,
                  label: 'Adresse email',
                  icon: Icons.email_outlined,
                  validator: (value) {
                    if (value == null ||
                        !value.contains('@') ||
                        !value.contains('.')) {
                      return 'Adresse email invalide';
                    }
                    return null;
                  },
                ),
                _editField(
                  controller: phoneController,
                  label: 'Téléphone',
                  icon: Icons.phone_outlined,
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
                  oldPhone.isEmpty ? 'Non renseigné' : oldPhone,
                ),
                _infoCard(
                  Icons.calendar_month_outlined,
                  'Date d’inscription',
                  'Décembre 2026',
                ),
              ],

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: isEditing ? saveProfile : editProfile,
                  icon: Icon(
                    isEditing ? Icons.save : Icons.edit,
                  ),
                  label: Text(
                    isEditing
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
                    onPressed: cancelEditing,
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
