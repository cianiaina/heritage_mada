import 'package:flutter/material.dart';
import 'package:flutter_heritage_mada/widgets/custom_drawer.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isMalgache = false;
  bool _notificationsEnabled = true;

  static const Color terracotta = Color(0xFFA63D40);
  static const Color darkText = Color(0xFF2B2B2B);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5F2),
      appBar: AppBar(
        title: const Text(
          'Paramètres',
          style: TextStyle(color: darkText, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: darkText),
      ),
      drawer: const CustomDrawer(currentPage: 'Parametres'),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          const Text(
            'Préférences de l\'application',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey),
          ),
          const SizedBox(height: 12),

          Card(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Colors.black12),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  activeColor: terracotta,
                  title: const Text('Traduire en Malagasy (Fiteny gasy)',
                      style: TextStyle(fontWeight: FontWeight.w600, color: darkText)),
                  subtitle: const Text('Bascule l\'affichage des noms et descriptions'),
                  value: _isMalgache,
                  onChanged: (bool value) => setState(() => _isMalgache = value),
                ),
                const Divider(height: 1, color: Colors.black12),
                SwitchListTile(
                  activeColor: terracotta,
                  title: const Text('Notifications géolocalisées',
                      style: TextStyle(fontWeight: FontWeight.w600, color: darkText)),
                  subtitle: const Text('Alerte lorsqu\'un patrimoine est à proximité'),
                  value: _notificationsEnabled,
                  onChanged: (bool value) => setState(() => _notificationsEnabled = value),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),
          const Text(
            'À propos',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey),
          ),
          const SizedBox(height: 12),

          Card(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Colors.black12),
            ),
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.info_outline_rounded, color: terracotta),
                  title: Text('Version de l\'application',
                      style: TextStyle(fontWeight: FontWeight.w600, color: darkText)),
                  trailing: Text('1.0.0',
                      style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                ),
                const Divider(height: 1, color: Colors.black12),
                ListTile(
                  leading: const Icon(Icons.shield_outlined, color: terracotta),
                  title: const Text('Politique de confidentialité',
                      style: TextStyle(fontWeight: FontWeight.w600, color: darkText)),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  PAGE POLITIQUE DE CONFIDENTIALITÉ
// ─────────────────────────────────────────────
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const Color terracotta = Color(0xFFA63D40);
  static const Color darkText = Color(0xFF2B2B2B);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5F2),
      appBar: AppBar(
        title: const Text(
          'Politique de confidentialité',
          style: TextStyle(color: darkText, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: darkText),
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête
            Row(
              children: [
                Icon(Icons.shield_outlined, color: terracotta, size: 32),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'HeritageMada',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: terracotta,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 6),
            Text(
              'Dernière mise à jour : juin 2026',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            SizedBox(height: 24),

            _Section(
              titre: '1. Présentation',
              contenu:
                  'HeritageMada est une application mobile dédiée à la découverte et à la valorisation du patrimoine culturel et historique de Madagascar. Elle est développée dans le cadre d\'un projet académique de Licence 3 Informatique à l\'ÉMIT (École de Management et d\'Innovation Technologique).',
            ),

            _Section(
              titre: '2. Données collectées',
              contenu:
                  'Lors de votre inscription, nous collectons les informations suivantes :\n\n'
                  '• Nom d\'utilisateur\n'
                  '• Adresse e-mail\n'
                  '• Mot de passe (stocké sous forme chiffrée avec bcrypt)\n\n'
                  'Lors de l\'utilisation de l\'application, nous enregistrons :\n\n'
                  '• Les lieux marqués comme favoris\n'
                  '• Les lieux marqués comme visités',
            ),

            _Section(
              titre: '3. Utilisation des données',
              contenu:
                  'Vos données sont utilisées exclusivement pour :\n\n'
                  '• Permettre votre authentification et la gestion de votre compte\n'
                  '• Sauvegarder vos favoris et votre historique de visites\n'
                  '• Personnaliser votre expérience dans l\'application\n\n'
                  'Vos données ne sont jamais vendues, partagées ou transmises à des tiers.',
            ),

            _Section(
              titre: '4. Stockage et sécurité',
              contenu:
                  'Vos données sont stockées dans une base de données PostgreSQL sécurisée. '
                  'L\'authentification est sécurisée par des jetons JWT (JSON Web Token) '
                  'avec une durée de validité de 7 jours. '
                  'Votre mot de passe n\'est jamais stocké en clair.',
            ),

            _Section(
              titre: '5. Données de localisation',
              contenu:
                  'L\'application affiche une carte des sites patrimoniaux à titre informatif. '
                  'Votre position géographique personnelle n\'est pas collectée ni transmise '
                  'à nos serveurs sans votre consentement explicite.',
            ),

            _Section(
              titre: '6. Vos droits',
              contenu:
                  'Vous disposez des droits suivants concernant vos données personnelles :\n\n'
                  '• Droit d\'accès à vos informations\n'
                  '• Droit de modification de votre mot de passe\n'
                  '• Droit à la suppression de votre compte sur demande\n\n'
                  'Pour exercer ces droits, contactez-nous via les coordonnées ci-dessous.',
            ),

            _Section(
              titre: '7. Contact',
              contenu:
                  'Pour toute question relative à cette politique de confidentialité :\n\n'
                  'Développeur : Francia Cianiaina\n'
                  'Établissement : ÉMIT — École de Management et d\'Innovation Technologique\n'
                  'Antananarivo, Madagascar',
            ),

            SizedBox(height: 32),
            Center(
              child: Text(
                '© 2026 HeritageMada — Tous droits réservés',
                style: TextStyle(fontSize: 12, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// Widget réutilisable pour chaque section
class _Section extends StatelessWidget {
  final String titre;
  final String contenu;

  const _Section({required this.titre, required this.contenu});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titre,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFFA63D40),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            contenu,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF2B2B2B),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}