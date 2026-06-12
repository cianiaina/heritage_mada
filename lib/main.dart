import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_heritage_mada/services/api_service.dart';
import 'package:flutter_heritage_mada/screens/login_screen.dart';
import 'package:flutter_heritage_mada/screens/register_screen.dart'; // AJOUT DE L'IMPORT ICI !
import 'package:flutter_heritage_mada/screens/places_map_screen.dart'; 
import 'package:flutter_heritage_mada/screens/favorites_screen.dart';
// CORRIGÉ : Ajout du "c" manquant à screen si ton fichier s'appelle bien ainsi
import 'package:flutter_heritage_mada/screens/visited_sreen.dart'; 
import 'package:flutter_heritage_mada/screens/explore_screen.dart';
import 'package:flutter_heritage_mada/screens/profile_screen.dart';
import 'package:flutter_heritage_mada/screens/settings_screen.dart';

void main() async {
  // Indispensable pour exécuter du code asynchrone (SharedPreferences) avant le runApp
  WidgetsFlutterBinding.ensureInitialized();

  // Initialisation du service API et restauration du token si l'utilisateur s'est déjà connecté
  final apiService = ApiService();
  await apiService.initAuth();

  // Vérification de la présence d'un token pour décider de l'écran de démarrage
  final prefs = await SharedPreferences.getInstance();
  final bool isConnected = prefs.containsKey('auth_token');

  runApp(HeritageMadaApp(isConnected: isConnected));
}

class HeritageMadaApp extends StatelessWidget {
  final bool isConnected;

  const HeritageMadaApp({required this.isConnected, super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HeritageMada',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFA63D40)), // Thème rouge terracotta
        useMaterial3: true,
      ),
      
      // Point de départ dynamique basé sur l'état de connexion
      initialRoute: isConnected ? '/home' : '/login',
      
      // Déclaration de toutes les routes de l'application liées au CustomDrawer
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(), 
        '/home': (context) => const PlacesMapScreen(),
        '/explore': (context) => const ExploreScreen(),
        '/favorites': (context) => const FavoritesScreen(),
        '/visited': (context) => const VisitedScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/settings': (context) => const SettingsScreen(),
      },
    );
  }
}

// Widget temporaire pour éviter les erreurs d'écrans manquants au clic sur le Drawer
class PlaceholderScreen extends StatelessWidget {
  final String title;
  const PlaceholderScreen({required this.title, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2B2B2B))),
        backgroundColor: const Color(0xFFF8F5F2),
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.construction_rounded, size: 64, color: Color(0xFFA63D40)),
            const SizedBox(height: 16),
            Text(
              'L\'écran "$title" est en cours de création !',
              style: const TextStyle(fontSize: 16, color: Color(0xFF2B2B2B), fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFA63D40)),
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              label: const Text('Retour à la carte', style: TextStyle(color: Colors.white)),
              onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
            )
          ],
        ),
      ),
    );
  }
}