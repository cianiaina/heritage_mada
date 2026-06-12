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

// 1. RÉCUPÉRER LES LIEUX VISITÉS (GET /places/visits)
Future<Response> _handleGet(RequestContext context) async {
  try {
    final jwt = context.read<JWT>();
    final userId = jwt.payload['userId'];

    final conn = await DatabaseClient.connection;
    
    // On fait un INNER JOIN sur la table 'visits' en extrayant proprement le jsonb 'name' et les coordonnées
    final result = await conn.execute(
      '''
      SELECT p.id, p.name, p.description, p.description_mg, 
             p.category, p.image_url, p.coordinates
      FROM places p
      INNER JOIN visits v ON p.id = v.place_id
      WHERE v.user_id = \$1
      ''',
      parameters: [userId],
    );

    final visitsList = result.map((row) {
      final rowMap = row.toColumnMap();
      
      // Décodage sécurisé du champ jsonb 'name' (comme pour les favoris)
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

      // Extraction sécurisée des coordonnées depuis le format textuel de PostGIS
      double latitude = 0.0;
      double longitude = 0.0;
      final rawCoords = rowMap['coordinates']?.toString();
      if (rawCoords != null && rawCoords.contains('POINT')) {
        try {
          final clean = rawCoords.replaceAll('POINT(', '').replaceAll(')', '').split(' ');
          longitude = double.parse(clean[0].trim());
          latitude = double.parse(clean[1].trim());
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
        'isFavorite': false, // Sera évalué côté Flutter ou via une sous-requête si besoin
        'isVisited': true,   // Forcé à true puisqu'on est dans l'onglet des visites
      };
    }).toList();

    return Response.json(body: visitsList);
  } catch (e, stack) {
    print('--- ERREUR GET VISITS ---');
    print(e);
    print(stack);
    return Response.json(body: {'error': e.toString()}, statusCode: 500);
  }
}

// 2. MARQUER COMME VISITÉ (POST /places/visits)
Future<Response> _handlePost(RequestContext context) async {
  try {
    final jwt = context.read<JWT>();
    final userId = jwt.payload['userId'];

    final bodyText = await context.request.body();
    final data = jsonDecode(bodyText) as Map<String, dynamic>;
    final placeId = data['placeId'] ?? data['place_id'];

    if (placeId == null) {
      return Response.json(body: {'error': 'Le champ placeId est requis'}, statusCode: 400);
    }

    final conn = await DatabaseClient.connection;

    final check = await conn.execute(
      'SELECT 1 FROM visits WHERE user_id = \$1 AND place_id = \$2',
      parameters: [userId, placeId],
    );

    if (check.isEmpty) {
      await conn.execute(
        'INSERT INTO visits (user_id, place_id) VALUES (\$1, \$2)',
        parameters: [userId, placeId],
      );
    }

    return Response.json(body: {'is_visited': true, 'message': 'Lieu marqué comme visité !'});
  } catch (e, stack) {
    print('--- ERREUR POST VISITS ---');
    print(e);
    print(stack);
    return Response.json(body: {'error': e.toString()}, statusCode: 500);
  }
}