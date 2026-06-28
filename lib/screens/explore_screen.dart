import 'package:flutter/material.dart';
import '../widgets/place_image.dart';
import 'package:flutter_heritage_mada/models/place_model.dart';
import 'package:flutter_heritage_mada/services/api_service.dart';
import 'package:flutter_heritage_mada/widgets/custom_drawer.dart'; // Ajuste si nécessaire

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<dynamic>> _placesFuture;
  
  // Gestion du filtre de catégorie actif
  String _selectedCategory = 'Tout';
  final List<String> _categories = ['Tout', 'Patrimoine', 'Palais', 'Histoire', 'Nature'];

  @override
  void initState() {
    super.initState();
    _placesFuture = _apiService.fetchPlaces();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5F2),
      appBar: AppBar(
        title: const Text(
          'Explorer Madagascar',
          style: TextStyle(color: Color(0xFF2B2B2B), fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF2B2B2B)),
      ),
      drawer: const CustomDrawer(currentPage: 'Explorer'),
      body: Column(
        children: [
          // 1. BARRE HORIZONTALE DES CATÉGORIES
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = _selectedCategory == category;
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: FilterChip(
                    label: Text(category),
                    selected: isSelected,
                    selectedColor: const Color(0xFFA63D40),
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : const Color(0xFF2B2B2B),
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    ),
                    backgroundColor: Colors.white,
                    checkmarkColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    side: BorderSide(
                      color: isSelected ? Colors.transparent : Colors.black12,
                    ),
                    onSelected: (bool selected) {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                  ),
                );
              },
            ),
          ),

          // 2. GRILLE DES MONUMENTS (CONSUME TON API)
          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: _placesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFA63D40)),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Erreur de chargement : ${snapshot.error}',
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                }

                final rawData = snapshot.data ?? [];
                
                // Conversion sécurisée en objets Place
                List<Place> allPlaces = rawData
                    .map((json) => Place.fromJson(json as Map<String, dynamic>))
                    .toList();

                // Application du filtre de catégorie dynamique
                if (_selectedCategory != 'Tout') {
                  allPlaces = allPlaces
                      .where((place) => place.category.toLowerCase() == _selectedCategory.toLowerCase())
                      .toList();
                }

                if (allPlaces.isEmpty) {
                  return const Center(
                    child: Text(
                      'Aucun patrimoine dans cette catégorie.',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,         // 2 colonnes côte à côte
                    crossAxisSpacing: 14,       // Espace horizontal
                    mainAxisSpacing: 14,        // Espace vertical
                    childAspectRatio: 0.82,     // Proportion des cartes
                  ),
                  itemCount: allPlaces.length,
                  itemBuilder: (context, index) {
                    final place = allPlaces[index];
                    return GestureDetector(
                      onTap: () {
                        // Ici, tu pourras ouvrir ton BottomSheet de détails complets
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Clic sur : ${place.nameFr}')),
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 6,
                              offset: Offset(0, 3),
                            )
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Image du monument avec bord arrondi supérieur
                            Expanded(
                              child: ClipRRect(
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                child: place.imageUrl.isNotEmpty
                                    ? PlaceImage(
                                        imageUrl: place.imageUrl,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) =>
                                            Container(
                                          color: Colors.grey[200],
                                          child: const Icon(Icons.broken_image, color: Colors.grey),
                                        ),
                                      )
                                    : Container(
                                        color: Colors.grey[200],
                                        child: const Icon(Icons.image, color: Colors.grey, size: 40),
                                      ),
                              ),
                            ),
                            
                            // Informations textuelles en bas de carte
                            Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    place.nameFr,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: Color(0xFF2B2B2B),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    place.category,
                                    style: const TextStyle(
                                      color: Color(0xFF5E8C61),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}