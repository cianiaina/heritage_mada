import 'package:flutter/material.dart';
import '../widgets/place_image.dart';
import 'package:flutter_heritage_mada/models/place_model.dart';
import '../services/api_service.dart';

class PlaceDetailsBottomSheet extends StatefulWidget {
  final Place place;
  const PlaceDetailsBottomSheet({super.key, required this.place});

  @override
  State<PlaceDetailsBottomSheet> createState() => _PlaceDetailsBottomSheetState();
}

class _PlaceDetailsBottomSheetState extends State<PlaceDetailsBottomSheet> {
  final _apiService = ApiService();
  late bool _isFavorite;
  late bool _isVisited;

  @override
  void initState() {
    super.initState();
    // Utilisation des nouvelles propriétés optionnelles sans casser ton modèle d'origine
    _isFavorite = widget.place.isFavorite ?? false; 
    _isVisited = widget.place.isVisited ?? false;
  }

  void _handleFavoriteToggle() async {
    setState(() => _isFavorite = !_isFavorite);
    final success = await _apiService.toggleFavorite(widget.place.id, _isFavorite);
    if (!success) {
      // En cas de problème de connexion, on remet discrètement l'ancien état (Rollback)
      setState(() => _isFavorite = !_isFavorite); 
    }
  }

  void _handleVisitedToggle() async {
    if (_isVisited) return; // Action définitive
    setState(() => _isVisited = true);
    final success = await _apiService.markAsVisited(widget.place.id);
    if (!success) {
      setState(() => _isVisited = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Application rigoureuse de tes constantes de style HeritageMada
    const Color terracotta = Color(0xFFA63D40);
    const Color darkText = Color(0xFF2B2B2B);
    const Color accentGreen = Color(0xFF5E8C61);
    const Color creamBg = Color(0xF8F5F2);

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (_, scrollController) => Container(
        decoration: const BoxDecoration(
          color: creamBg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          controller: scrollController,
          physics: const ClampingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Section Image & Icône Coeur Moderne
              if (widget.place.imageUrl.isNotEmpty)
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                      child: PlaceImage(
                        imageUrl: widget.place.imageUrl,
                        height: 220,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    // Coeur favori avec animation d'échelle fluide
                    Positioned(
                      top: 16,
                      right: 16,
                      child: GestureDetector(
                        onTap: _handleFavoriteToggle,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))],
                          ),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
                            child: Icon(
                              _isFavorite ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                              key: ValueKey<bool>(_isFavorite),
                              color: _isFavorite ? terracotta : darkText.withOpacity(0.6),
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Ligne des Badges contextuels
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: accentGreen.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            widget.place.category.toUpperCase(),
                            style: const TextStyle(color: accentGreen, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 0.5),
                          ),
                        ),
                        const SizedBox(width: 8),
                        
                        // Badge moderne "Déjà visité" avec fondu d'apparition
                        if (_isVisited)
                          AnimatedOpacity(
                            duration: const Duration(milliseconds: 300),
                            opacity: _isVisited ? 1.0 : 0.0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: terracotta.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.check_circle_outline_rounded, size: 14, color: terracotta),
                                  SizedBox(width: 4),
                                  Text(
                                    'DÉJÀ VISITÉ',
                                    style: TextStyle(color: terracotta, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 0.5),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    
                    // Titres linguistiques (Français / Malagasy)
                    Text(
                      widget.place.nameFr,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: darkText),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.place.nameMg,
                      style: TextStyle(fontSize: 16, color: darkText.withOpacity(0.6), fontStyle: FontStyle.italic),
                    ),
                    const Divider(height: 30, thickness: 1, color: Colors.black12),
                    
                    // Réutilisation de tes composants d'accordéons d'historique existants
                    _buildHistoryTile('Historique (En français)', widget.place.description, Icons.history, terracotta, darkText),
                    const SizedBox(height: 12),
                    _buildHistoryTile(
                      "Tantara (Amin'ny teny malagasy)",
                      widget.place.descriptionMg.isNotEmpty ? widget.place.descriptionMg : 'Tsy misy dika teny malagasy.',
                      Icons.g_translate,
                      terracotta,
                      darkText,
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Bouton d'action épuré "Marquer comme visité"
                    if (!_isVisited)
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: terracotta, width: 1.2),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            foregroundColor: terracotta,
                          ),
                          onPressed: _handleVisitedToggle,
                          icon: const Icon(Icons.pin_drop_outlined, size: 18),
                          label: const Text('Marquer comme visité', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Ton composant d'accordéon existant reste strictement inchangé
  Widget _buildHistoryTile(String title, String content, IconData icon, Color iconColor, Color textColor) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: Colors.black12, width: 1)),
      child: Theme(
        data: ThemeData().copyWith(dividerColor: Colors.transparent, splashColor: iconColor.withOpacity(0.03), highlightColor: Colors.transparent),
        child: ExpansionTile(
          leading: Icon(icon, color: iconColor),
          title: Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textColor)),
          iconColor: iconColor,
          collapsedIconColor: iconColor,
          textColor: textColor,
          collapsedTextColor: textColor,
          childrenPadding: const EdgeInsets.all(16),
          expandedAlignment: Alignment.topLeft,
          children: [
            Text(content, style: TextStyle(fontSize: 15, height: 1.5, color: textColor.withOpacity(0.85))),
          ],
        ),
      ),
    );
  }
}