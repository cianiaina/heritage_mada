import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_heritage_mada/services/api_service.dart';
import 'package:flutter_heritage_mada/widgets/custom_drawer.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ApiService _apiService = ApiService();
  final _formKey = GlobalKey<FormState>();

  // Contrôleurs des champs
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Variables d'état
  String _userName = 'Francia';
  String _userEmail = 'andriambeloniainaf@gmail.com'; // Valeur par défaut
  String _userRole = 'USER'; // Nouvelle variable d'état pour le rôle
  bool _isLoading = false;
  bool _obscureOld = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // Récupération locale des données utilisateur
  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('user_name') ?? 'Francia';
      _userEmail = prefs.getString('user_email') ?? 'andriambeloniainaf@gmail.com';
      
      // Détermination intelligente du rôle si non stocké par le login
      String? savedRole = prefs.getString('user_role');
      if (savedRole != null) {
        _userRole = savedRole.toUpperCase();
      } else {
        // Logique de secours basée sur l'adresse email actuelle
        _userRole = (_userEmail.trim() == 'test@gmail.com') ? 'ADMIN' : 'USER';
      }
    });
  }

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Traitement de la modification du mot de passe
  Future<void> _submitChangePassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final result = await _apiService.changePassword(
      _oldPasswordController.text,
      _newPasswordController.text,
    );

    setState(() => _isLoading = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']),
          backgroundColor: result['success'] ? const Color(0xFF5E8C61) : const Color(0xFFA63D40),
        ),
      );

      if (result['success']) {
        // Réinitialisation des champs après validation
        _oldPasswordController.clear();
        _newPasswordController.clear();
        _confirmPasswordController.clear();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    // Ajustement responsive de la largeur du contenu central
    final double contentWidth = screenWidth > 600 ? 550 : screenWidth;

    // Détermination dynamique des couleurs et du texte du badge selon le rôle
    final bool isAdmin = _userRole == 'ADMIN';
    final Color badgeColor = isAdmin ? const Color(0xFFA63D40) : const Color(0xFF5E8C61);
    final String badgeText = isAdmin ? 'Administrateur' : 'Utilisateur';

    return Scaffold(
      backgroundColor: const Color(0xFFF8F5F2),
      appBar: AppBar(
        title: const Text('Mon Profil', style: TextStyle(color: Color(0xFF2B2B2B), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF2B2B2B)),
      ),
      drawer: const CustomDrawer(currentPage: 'Profil'),
      body: Center(
        child: SizedBox(
          width: contentWidth,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- SECTION CARTE D'IDENTITÉ UTILISATEUR ---
                  Center(
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: const Color(0xFFA63D40).withOpacity(0.1),
                          child: CircleAvatar(
                            radius: 44,
                            backgroundColor: const Color(0xFFA63D40),
                            child: Text(
                              _userName.isNotEmpty ? _userName[0].toUpperCase() : 'F', 
                              style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(_userName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF2B2B2B))),
                        Text(_userEmail, style: const TextStyle(fontSize: 14, color: Colors.grey)),
                        const SizedBox(height: 8),
                        
                        // Badge dynamique et responsive du rôle (Rouge pour ADMIN, Vert pour USER)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: badgeColor.withOpacity(0.15), 
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            badgeText, 
                            style: TextStyle(
                              color: badgeColor, 
                              fontSize: 12, 
                              fontWeight: FontWeight.bold
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  const Text('SÉCURITÉ DU COMPTE', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.1)),
                  const SizedBox(height: 12),

                  // --- FORMULAIRE CHANGER LE MOT DE PASSE ---
                  Card(
                    color: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Colors.black12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Changer le mot de passe', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2B2B2B))),
                          const SizedBox(height: 16),
                          
                          // Ancien mot de passe
                          TextFormField(
                            controller: _oldPasswordController,
                            obscureText: _obscureOld,
                            decoration: InputDecoration(
                              labelText: 'Mot de passe actuel',
                              prefixIcon: const Icon(Icons.lock_outline_rounded, color: Color(0xFFA63D40)),
                              suffixIcon: IconButton(
                                icon: Icon(_obscureOld ? Icons.visibility_off_rounded : Icons.visibility_rounded),
                                onPressed: () => setState(() => _obscureOld = !_obscureOld),
                              ),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            validator: (val) => val == null || val.isEmpty ? 'Veuillez saisir votre mot de passe actuel' : null,
                          ),
                          const SizedBox(height: 16),

                          // Nouveau mot de passe
                          TextFormField(
                            controller: _newPasswordController,
                            obscureText: _obscureNew,
                            decoration: InputDecoration(
                              labelText: 'Nouveau mot de passe',
                              prefixIcon: const Icon(Icons.vpn_key_outlined, color: Color(0xFFA63D40)),
                              suffixIcon: IconButton(
                                icon: Icon(_obscureNew ? Icons.visibility_off_rounded : Icons.visibility_rounded),
                                onPressed: () => setState(() => _obscureNew = !_obscureNew),
                              ),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            validator: (val) {
                              if (val == null || val.isEmpty) return 'Veuillez renseigner un nouveau mot de passe';
                              if (val.length < 6) return 'Le mot de passe doit faire au moins 6 caractères';
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // Confirmation
                          TextFormField(
                            controller: _confirmPasswordController,
                            obscureText: _obscureConfirm,
                            decoration: InputDecoration(
                              labelText: 'Confirmer le nouveau mot de passe',
                              prefixIcon: const Icon(Icons.check_circle_outline_rounded, color: Color(0xFFA63D40)),
                              suffixIcon: IconButton(
                                icon: Icon(_obscureConfirm ? Icons.visibility_off_rounded : Icons.visibility_rounded),
                                onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                              ),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            validator: (val) {
                              if (val != _newPasswordController.text) return 'Les mots de passe ne correspondent pas';
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),

                          // Bouton de validation dynamique
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFA63D40),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                elevation: 0,
                              ),
                              onPressed: _isLoading ? null : _submitChangePassword,
                              child: _isLoading
                                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                                  : const Text('Mettre à jour le mot de passe', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}