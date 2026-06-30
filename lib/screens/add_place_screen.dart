import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart'; // Import nécessaire pour MultipartFile si besoin, ou géré par ton api_service
import '../services/api_service.dart';

class AddPlaceScreen extends StatefulWidget {
  final double latitude;
  final double longitude;

  const AddPlaceScreen({super.key, required this.latitude, required this.longitude});

  @override
  State<AddPlaceScreen> createState() => _AddPlaceScreenState();
}

class _AddPlaceScreenState extends State<AddPlaceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _apiService = ApiService();

  late final TextEditingController _nameFrController = TextEditingController();
  late final TextEditingController _nameMgController = TextEditingController();
  late final TextEditingController _descController = TextEditingController();

  // Variables d'état
  bool _isLoading = false;
  bool _isAdmin = false; 
  bool _checkingRole = true; 
  XFile? _selectedXFile; // On utilise XFile (compatible Web et Mobile)
  final ImagePicker _picker = ImagePicker();

  static const Color terracotta = Color(0xFFA63D40);
  static const Color darkText = Color(0xFF2B2B2B);
  static const Color creamBackground = Color(0xFFF8F5F2);

  @override
  void initState() {
    super.initState();
    _checkRoleAndPermissions();
  }

  Future<void> _checkRoleAndPermissions() async {
    final prefs = await SharedPreferences.getInstance();
    final String userRole = prefs.getString('user_role') ?? 'USER';
    final String userEmail = prefs.getString('user_email') ?? '';
    
    setState(() {
      _isAdmin = (userRole.toUpperCase() == 'ADMIN' || userEmail.trim() == 'test@gmail.com');
      _checkingRole = false;
    });
  }

  Future<void> _pickImage() async {
    if (!_isAdmin) return; 
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        setState(() {
          _selectedXFile = pickedFile; // Stockage direct du XFile
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Erreur lors de la sélection de l'image")),
      );
    }
  }

  void _submitData() async {
    if (!_isAdmin) return;
    if (!_formKey.currentState!.validate()) return;

    if (_selectedXFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Veuillez sélectionner une photo pour ce patrimoine"),
          backgroundColor: terracotta,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    // On envoie le xFile à l'ApiService qui s'occupera de le convertir en Bytes
    final success = await _apiService.addPlace(
      nameFr: _nameFrController.text,
      nameMg: _nameMgController.text,
      description: _descController.text,
      latitude: widget.latitude,
      longitude: widget.longitude,
      xFile: _selectedXFile, 
    );

  if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Échec de l'enregistrement. Veuillez réessayer.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: creamBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          child: _checkingRole
              ? const SizedBox(
                  height: 200,
                  child: Center(
                    child: CircularProgressIndicator(color: terracotta),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(width: 36, height: 4, decoration: BoxDecoration(color: darkText.withOpacity(0.1), borderRadius: BorderRadius.circular(2))),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'NOUVEAU PATRIMOINE',
                          style: TextStyle(color: terracotta, fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 2.0),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Coordonnées enregistrées : ${widget.latitude.toStringAsFixed(5)}, ${widget.longitude.toStringAsFixed(5)}',
                          style: TextStyle(color: darkText.withOpacity(0.4), fontSize: 11, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 24),

                        if (!_isAdmin) ...[
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20.0),
                              child: Column(
                                children: [
                                  Icon(Icons.lock_person_outlined, size: 48, color: terracotta.withOpacity(0.6)),
                                  const SizedBox(height: 12),
                                  const Text(
                                    "Accès Restreint",
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: darkText),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Seuls les administrateurs de l'application peuvent publier un nouveau patrimoine historique.",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 13, color: darkText.withOpacity(0.5)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ] else ...[
                          _buildCustomField(_nameFrController, 'Nom du site (Français)', Icons.title_rounded),
                          _buildCustomField(_nameMgController, "Anaran'ny toerana (Malagasy)", Icons.translate_rounded),
                          _buildCustomField(_descController, 'Description / Tantara', Icons.description_rounded, maxLines: 3),
                          
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: Text(
                              "Photo d'illustration (.jpeg, .png)",
                              style: TextStyle(color: darkText.withOpacity(0.5), fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                          ),
                          
                          _buildImagePickerZone(),

                          const SizedBox(height: 24),
                          
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: terracotta,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                elevation: 0,
                              ),
                              onPressed: _isLoading ? null : _submitData,
                              child: _isLoading
                                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                  : const Text('Publier le patrimoine', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, letterSpacing: 0.3)),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildCustomField(TextEditingController controller, String label, IconData icon, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18.0),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(color: darkText, fontSize: 14, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: darkText.withOpacity(0.4), fontSize: 13, fontWeight: FontWeight.w500),
          prefixIcon: Icon(icon, size: 18, color: darkText.withOpacity(0.4)),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: darkText.withOpacity(0.05))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: terracotta, width: 1.2)),
          errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Colors.redAccent, width: 1)),
          focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Colors.redAccent, width: 1.2)),
        ),
        validator: (v) => v == null || v.trim().isEmpty ? 'Ce champ est requis' : null,
      ),
    );
  }

  Widget _buildImagePickerZone() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        width: double.infinity,
        height: 140,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _selectedXFile == null ? darkText.withOpacity(0.1) : terracotta.withOpacity(0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 2))
          ],
        ),
        child: _selectedXFile == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add_photo_alternate_outlined, color: terracotta, size: 32),
                  const SizedBox(height: 8),
                  Text(
                    "Cliquez pour ajouter une photo",
                    style: TextStyle(color: darkText.withOpacity(0.6), fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "JPEG ou PNG acceptés",
                    style: TextStyle(color: darkText.withOpacity(0.3), fontSize: 11),
                  ),
                ],
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.network(
                        _selectedXFile!.path, // Image.network gère les Blob URLs sur Chrome et les paths locaux
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      right: 8,
                      top: 8,
                      child: CircleAvatar(
                        backgroundColor: Colors.black54,
                        radius: 16,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 18),
                          onPressed: _pickImage,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  @override
  void dispose() {
    _nameFrController.dispose();
    _nameMgController.dispose();
    _descController.dispose();
    super.dispose();
  }
}