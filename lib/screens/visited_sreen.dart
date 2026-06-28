import 'package:flutter/material.dart';
import '../widgets/place_image.dart';
import 'package:flutter_heritage_mada/models/place_model.dart';
import 'package:flutter_heritage_mada/services/api_service.dart';

class VisitedScreen extends StatefulWidget {
  const VisitedScreen({super.key});

  @override
  State<VisitedScreen> createState() => _VisitedScreenState();
}

class _VisitedScreenState extends State<VisitedScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<dynamic>> _visitedFuture;

  @override
  void initState() {
    super.initState();
    // Charge les patrimoines visités depuis la route /visites du backend
    _visitedFuture = _apiService.fetchVisited();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5F2),
      appBar: AppBar(
        title: const Text(
          'Patrimoines visités',
          style: TextStyle(color: Color(0xFF2B2B2B), fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF2B2B2B)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
        ),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _visitedFuture,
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
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Erreur lors du chargement : ${snapshot.error}',
                  style: const TextStyle(color: Colors.red),
                 textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final data = snapshot.data ?? [];
          if (data.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.explore_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Vous n\'avez visité aucun patrimoine pour le moment.',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          // Transformation sécurisée avec notre modèle Place blindé contre le Null
          final visitedPlaces = data
              .map((json) => Place.fromJson(json as Map<String, dynamic>))
              .toList();

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: visitedPlaces.length,
            itemBuilder: (context, index) {
              final place = visitedPlaces[index];
              return Card(
                color: Colors.white,
                elevation: 1,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      // Image miniature avec fallback si vide
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: place.imageUrl.isNotEmpty
                            ? PlaceImage(
                                imageUrl: place.imageUrl,
                                width: 70,
                                height: 70,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                  width: 70,
                                  height: 70,
                                  color: Colors.grey[200],
                                  child: const Icon(Icons.broken_image, color: Colors.grey),
                                ),
                              )
                            : Container(
                                width: 70,
                                height: 70,
                                color: Colors.grey[200],
                                child: const Icon(Icons.image_not_supported, color: Colors.grey),
                              ),
                      ),
                      const SizedBox(width: 16),
                      // Informations textuelles
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              place.nameFr,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2B2B2B),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              place.category,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF5E8C61),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Badge "Visité" vert élégant
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF5E8C61).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle, size: 16, color: Color(0xFF5E8C61)),
                            SizedBox(width: 4),
                            Text(
                              'Visité',
                              style: TextStyle(
                                color: Color(0xFF5E8C61),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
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
    );
  }
}