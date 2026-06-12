import 'dart:convert';
import 'package:dart_frog/dart_frog.dart';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:heritage_mada_backend/src/database_client.dart';

Future<Response> onRequest(RequestContext context) async {
  final method = context.request.method;

  if (method == HttpMethod.get) {
    return _handleGet(context);
  } else if (method == HttpMethod.post) {
    return _handlePost(context);
  } else {
    return Response(statusCode: 405);
  }
}

// 1. GESTION DE L'AFFICHAGE (GET /favorites)
Future<Response> _handleGet(RequestContext context) async {
  try {
    final jwt = context.read<JWT>();
    final userId = jwt.payload['userId'];

    final conn = await DatabaseClient.connection;
    
    // Requête SQL alignée avec tes vraies colonnes : name (jsonb) et coordinates
    final result = await conn.execute(
      '''
      SELECT p.id, p.name, p.description, p.description_mg, 
             p.category, p.image_url, p.coordinates
      FROM places p
      INNER JOIN favorites f ON p.id = f.place_id
      WHERE f.user_id = \$1
      ''',
      parameters: [userId],
    );

    final favoritesList = result.map((row) {
      final rowMap = row.toColumnMap();
      
      // Extraction et décodage sécurisé du champ jsonb 'name'
      String nameFr = '';
      String nameMg = '';
      final rawName = rowMap['name'];
      
      if (rawName != null) {
        if (rawName is Map) {
          nameFr = rawName['fr']?.toString() ?? '';
          nameMg = rawName['mg']?.toString() ?? '';
        } else if (rawName is String) {
          try {
            final parsedName = jsonDecode(rawName) as Map<String, dynamic>;
            nameFr = parsedName['fr']?.toString() ?? '';
            nameMg = parsedName['mg']?.toString() ?? '';
          } catch (_) {}
        }
      }

      // Extraction de la latitude et longitude depuis la chaîne 'coordinates' (ex: "-18.91,47.52")
      double latitude = 0.0;
      double longitude = 0.0;
      final rawCoords = rowMap['coordinates']?.toString();
      if (rawCoords != null && rawCoords.contains(',')) {
        try {
          final parts = rawCoords.split(',');
          latitude = double.parse(parts[0].trim());
          longitude = double.parse(parts[1].trim());
        } catch (_) {}
      }

      return {
        'id': rowMap['id'],
        'nameFr': nameFr,
        'nameMg': nameMg,
        'description': rowMap['description'] ?? '',
        'descriptionMg': rowMap['description_mg'] ?? '',
        'category': rowMap['category'] ?? 'Patrimoine',
        'imageUrl': rowMap['image_url'] ?? '',
        'latitude': latitude,
        'longitude': longitude,
        'isFavorite': true,
        'isVisited': false,
      };
    }).toList();

    return Response.json(body: favoritesList);
  } catch (e, stack) {
    print('--- ERREUR GET FAVORITES ---');
    print(e);
    print(stack);
    return Response.json(body: {'error': e.toString()}, statusCode: 500);
  }
}

// 2. GESTION DU BOUTON FAVORIS (POST /favorites)
Future<Response> _handlePost(RequestContext context) async {
  try {
    final jwt = context.read<JWT>();
    final userId = jwt.payload['userId'];

    final bodyText = await context.request.body();
    final data = jsonDecode(bodyText) as Map<String, dynamic>;
    final placeId = data['placeId'] ?? data['place_id'];

    if (placeId == null) {
      return Response.json(body: {'error': 'Le champ placeId est requis.'}, statusCode: 400);
    }

    final conn = await DatabaseClient.connection;

    // Vérifier si le favori existe déjà
    final checkResult = await conn.execute(
      'SELECT 1 FROM favorites WHERE user_id = \$1 AND place_id = \$2',
      parameters: [userId, placeId],
    );

    if (checkResult.isNotEmpty) {
      // Toggle Off : Suppression
      await conn.execute(
        'DELETE FROM favorites WHERE user_id = \$1 AND place_id = \$2',
        parameters: [userId, placeId],
      );
      return Response.json(body: {'isFavorite': false, 'message': 'Favori retiré'});
    } else {
      // Toggle On : Ajout
      await conn.execute(
        'INSERT INTO favorites (user_id, place_id) VALUES (\$1, \$2)',
        parameters: [userId, placeId],
      );
      return Response.json(body: {'isFavorite': true, 'message': 'Favori ajouté'});
    }
  } catch (e, stack) {
    print('--- ERREUR POST FAVORITES ---');
    print(e);
    print(stack);
    return Response.json(body: {'error': e.toString()}, statusCode: 500);
  }
}