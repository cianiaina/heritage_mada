class Place {
  final int id;
  final String nameFr;
  final String nameMg;
  final String description;
  final String descriptionMg; 
  final String category;      
  final String imageUrl;      
  final double longitude;
  final double latitude;

  // Propriétés optionnelles pour suivre l'état de l'utilisateur connecté
  final bool? isFavorite;
  final bool? isVisited;

  Place({
    required this.id,
    required this.nameFr,
    required this.nameMg,
    required this.description,
    required this.descriptionMg,
    required this.category,
    required this.imageUrl,
    required this.longitude,
    required this.latitude,
    this.isFavorite = false,
    this.isVisited = false, 
  });

  factory Place.fromJson(Map<String, dynamic> json) {
    // 1. GESTION DES COORDONNÉES DOUBLE FORMAT (PostGIS POINT ou Latitude/Longitude directes)
    double lat = 0.0;
    double lng = 0.0;

    if (json['coordinates'] != null) {
      // Format de /places : "POINT(47.5323 -18.9221)"
      final coordsString = json['coordinates'] as String;
      final cleanCoords = coordsString
          .replaceAll('POINT(', '')
          .replaceAll(')', '')
          .split(' ');
      lng = double.tryParse(cleanCoords[0]) ?? 0.0;
      lat = double.tryParse(cleanCoords[1]) ?? 0.0;
    } else {
      // Format de /favorites : directement des propriétés numériques
      lat = (json['latitude'] as num?)?.toDouble() ?? 0.0;
      lng = (json['longitude'] as num?)?.toDouble() ?? 0.0;
    }

    // 2. GESTION DU NOM DOUBLE FORMAT (Objet imbriqué json['name']['fr'] ou clés à plat json['nameFr'])
    String frName = '';
    String mgName = '';

    if (json['name'] != null && json['name'] is Map) {
      // Format de /places
      frName = json['name']['fr'] as String? ?? '';
      mgName = json['name']['mg'] as String? ?? '';
    } else {
      // Format de /favorites ou fallback à plat
      frName = json['nameFr'] as String? ?? json['name']?.toString() ?? '';
      mgName = json['nameMg'] as String? ?? json['name']?.toString() ?? '';
    }

    return Place(
      id: json['id'] as int,
      nameFr: frName,
      nameMg: mgName,
      // Supporte à la fois snake_case (/places) et camelCase (/favorites)
      description: (json['description'] ?? json['descriptionFr']) as String? ?? '',
      descriptionMg: (json['description_mg'] ?? json['descriptionMg']) as String? ?? '', 
      category: json['category'] as String? ?? 'Patrimoine',    
      imageUrl: (json['image_url'] ?? json['imageUrl']) as String? ?? '',            
      longitude: lng,
      latitude: lat,
      // Supporte les deux formats d'état utilisateur
      isFavorite: (json['is_favorite'] ?? json['isFavorite']) as bool? ?? false,
      isVisited: (json['is_visited'] ?? json['isVisited']) as bool? ?? false,
    );
  }
}