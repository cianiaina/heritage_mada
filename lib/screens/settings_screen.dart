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
          
          // Section Langue & Notification
          Card(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Colors.black12)),
            child: Column(
              children: [
                SwitchListTile(
                  activeColor: terracotta,
                  title: const Text('Traduire en Malagasy (Fiteny gasy)', style: TextStyle(fontWeight: FontWeight.w600, color: darkText)),
                  subtitle: const Text('Bascule l\'affichage des noms et descriptions'),
                  value: _isMalgache,
                  onChanged: (bool value) {
                    setState(() {
                      _isMalgache = value;
                    });
                  },
                ),
                const Divider(height: 1, color: Colors.black12),
                SwitchListTile(
                  activeColor: terracotta,
                  title: const Text('Notifications géolocalisées', style: TextStyle(fontWeight: FontWeight.w600, color: darkText)),
                  subtitle: const Text('Alerte lorsqu\'un patrimoine est à proximité'),
                  value: _notificationsEnabled,
                  onChanged: (bool value) {
                    setState(() {
                      _notificationsEnabled = value;
                    });
                  },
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

          // Section Version & légal
          Card(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Colors.black12)),
            child: const Column(
              children: [
                ListTile(
                  leading: Icon(Icons.info_outline_rounded, color: terracotta),
                  title: Text('Version de l\'application', style: TextStyle(fontWeight: FontWeight.w600, color: darkText)),
                  trailing: Text('1.0.0', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                ),
                Divider(height: 1, color: Colors.black12),
                ListTile(
                  leading: Icon(Icons.shield_outlined, color: terracotta),
                  title: Text('Politique de confidentialité', style: TextStyle(fontWeight: FontWeight.w600, color: darkText)),
                  trailing: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}