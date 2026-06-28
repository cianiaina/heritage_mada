import 'package:flutter/material.dart';
import '../widgets/place_image.dart';
import 'package:flutter_heritage_mada/services/api_service.dart';
import 'package:flutter_heritage_mada/models/place_model.dart';
import 'package:flutter_heritage_mada/widgets/custom_drawer.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<Place>> _favoritesFuture;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  void _loadFavorites() {
    setState(() {
      _favoritesFuture = _apiService.fetchFavorites().then((rawList) {
        return rawList.map((json) {
          // Sécurité : Si le backend renvoie le nom directement en chaîne brute (ex: f.user_id),
          // on l'adapte pour que ton Place.fromJson ne plante pas sur json['name']['fr']
          final Map<String, dynamic> data = Map<String, dynamic>.from(json as Map);
          if (data['name'] is String) {
            final String textName = data['name'] as String;
            data['name'] = {'fr': textName, 'mg': textName};
          }
          return Place.fromJson(data);
        }).toList();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    const Color terracotta = Color(0xFFA63D40);
    const Color creamBackground = Color(0xFFF8F5F2);
    const Color darkText = Color(0xFF2B2B2B);

    return Scaffold(
      backgroundColor: creamBackground,
      appBar: AppBar(
        backgroundColor: creamBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: darkText, size: 22),
        title: const Text(
          'MES FAVORIS',
          style: TextStyle(color: darkText, fontWeight: FontWeight.w800, fontSize: 16, letterSpacing: 1.5),
        ),
        shape: Border(bottom: BorderSide(color: darkText.withOpacity(0.05))),
      ),
      drawer: const CustomDrawer(currentPage: 'Favoris'),
      body: FutureBuilder<List<Place>>(
        future: _favoritesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(terracotta)),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Erreur : ${snapshot.error}', style: const TextStyle(color: terracotta)),
            );
          }

          final favorites = snapshot.data ?? [];
          if (favorites.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.star_border_rounded, size: 48, color: darkText.withOpacity(0.3)),
                  const SizedBox(height: 12),
                  Text(
                    'Aucun favori enregistré pour le moment.',
                    style: TextStyle(color: darkText.withOpacity(0.5), fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final place = favorites[index];
              return Card(
                color: Colors.white,
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: darkText.withOpacity(0.05)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: PlaceImage(
                          imageUrl: place.imageUrl,
                          width: 70,
                          height: 70,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 70,
                            height: 70,
                            color: terracotta.withOpacity(0.05),
                            child: const Icon(Icons.image_not_supported_rounded, color: terracotta, size: 20),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              place.nameFr.isNotEmpty ? place.nameFr : place.nameMg, // Changé ici pour utiliser nameFr
                              style: const TextStyle(color: terracotta, fontWeight: FontWeight.bold, fontSize: 14),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              place.category,
                              style: TextStyle(color: darkText.withOpacity(0.6), fontWeight: FontWeight.w600, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, color: terracotta, size: 22),
                        onPressed: () {
                          // TODO: Ajouter l'appel API pour retirer des favoris plus tard
                        },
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