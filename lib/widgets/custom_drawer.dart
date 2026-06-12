import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart'; // Ajuste ce chemin vers ton ApiService

class CustomDrawer extends StatefulWidget {
  const CustomDrawer({required this.currentPage, super.key});

  // Permet de surligner graphiquement la page active
  final String currentPage;

  @override
  State<CustomDrawer> createState() => _CustomDrawerState();
}

class _CustomDrawerState extends State<CustomDrawer> {
  final ApiService _apiService = ApiService();
  String _userName = 'Chargement...';
  String _userEmail = '';

  // Couleurs de la charte graphique HeritageMada
  static const Color terracotta = Color(0xFFA63D40);
  static const Color beigeBackground = Color(0xFFF7F5F0); // Blanc cassé / Presque opaque
  static const Color darkText = Color(0xFF2B2B2B);
  static const Color sageGreen = Color(0xFF5E8C61);

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  /// Charge dynamiquement le nom et l'email de l'utilisateur connecté
  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('user_name') ?? 'Utilisateur';
      _userEmail = prefs.getString('user_email') ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      // Fond beige clair opaque avec coins arrondis et ombre légère
      child: Container(
        color: beigeBackground,
        child: SafeArea(
          child: Column(
            children: [
              // --- EN-TÊTE DU MENU (PROFIL DYNAMIQUE) ---
              _buildDrawerHeader(),
              const Divider(color: Colors.black12, height: 1),

              // --- LISTE DES OPTIONS DE NAVIGATION ---
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  children: [
                    _buildDrawerItem(
                      icon: Icons.home_rounded,
                      title: 'Accueil',
                      isActive: widget.currentPage == 'Accueil',
                      onTap: () => Navigator.pushReplacementNamed(context, '/home'),
                    ),
                    _buildDrawerItem(
                      icon: Icons.explore_rounded,
                      title: 'Explorer les patrimoines',
                      isActive: widget.currentPage == 'Explorer',
                      onTap: () => Navigator.pushReplacementNamed(context, '/explore'),
                    ),
                    _buildDrawerItem(
                      icon: Icons.star_rounded,
                      title: 'Mes favoris',
                      isActive: widget.currentPage == 'Favoris',
                      onTap: () => Navigator.pushReplacementNamed(context, '/favorites'),
                    ),
                    _buildDrawerItem(
                      icon: Icons.check_circle_rounded,
                      title: 'Patrimoines visités',
                      isActive: widget.currentPage == 'Visites',
                      onTap: () => Navigator.pushReplacementNamed(context, '/visited'),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: Divider(color: Colors.black12, height: 1),
                    ),
                    _buildDrawerItem(
                      icon: Icons.person_rounded,
                      title: 'Mon profil',
                      isActive: widget.currentPage == 'Profil',
                      onTap: () => Navigator.pushReplacementNamed(context, '/profile'),
                    ),
                    _buildDrawerItem(
                      icon: Icons.settings_rounded,
                      title: 'Paramètres',
                      isActive: widget.currentPage == 'Parametres',
                      onTap: () => Navigator.pushReplacementNamed(context, '/settings'),
                    ),
                  ],
                ),
              ),

              // --- PIED DU MENU (DÉCONNEXION) ---
              const Divider(color: Colors.black12, height: 1),
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: _buildLogoutButton(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget de l'en-tête du profil mis à jour dynamiquement
  Widget _buildDrawerHeader() {
    // Récupère la première lettre du nom pour l'avatar (ex: 'F' pour Francia)
    final initialLetter = _userName.isNotEmpty ? _userName[0].toUpperCase() : 'U';

    return Container(
      padding: const EdgeInsets.all(20),
      width: double.infinity,
      color: terracotta.withOpacity(0.05),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: terracotta,
            child: Text(
              initialLetter,
              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _userName, // CORRECTION : Affiche le vrai nom au lieu de 'Francia' en dur
                  style: const TextStyle(color: darkText, fontSize: 16, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  _userEmail.isNotEmpty ? _userEmail : 'Abonné', // Optionnel : affiche l'email ou un rôle sous le nom
                  style: const TextStyle(color: sageGreen, fontSize: 12, fontWeight: FontWeight.w500),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Élément de liste réutilisable avec effet de surbrillance
  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: ListTile(
        leading: Icon(
          icon,
          color: isActive ? terracotta : darkText.withOpacity(0.7),
          size: 22,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isActive ? terracotta : darkText,
            fontSize: 14,
            fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
          ),
        ),
        tileColor: isActive ? terracotta.withOpacity(0.1) : Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        onTap: onTap,
        dense: true,
      ),
    );
  }

  // Bouton Déconnexion avec boite de dialogue de confirmation intégrée
  Widget _buildLogoutButton(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.logout_rounded, color: terracotta, size: 22),
      title: const Text(
        'Déconnexion',
        style: TextStyle(color: terracotta, fontSize: 14, fontWeight: FontWeight.bold),
      ),
      tileColor: terracotta.withOpacity(0.05),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      onTap: () {
        showDialog<void>(
          context: context,
          builder: (BuildContext dialogContext) {
            return AlertDialog(
              backgroundColor: beigeBackground,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              title: const Text('Déconnexion', style: TextStyle(color: darkText, fontWeight: FontWeight.bold)),
              content: const Text('Voulez-vous vraiment vous déconnecter de l\'application ?', style: TextStyle(color: darkText)),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Annuler', style: TextStyle(color: darkText)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: terracotta),
                  onPressed: () async {
                    Navigator.of(dialogContext).pop();
                    await _apiService.logout();
                    if (context.mounted) {
                      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                    }
                  },
                  child: const Text('Se déconnecter', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }
}