import 'dart:convert';
import 'package:dart_frog/dart_frog.dart';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:heritage_mada_backend/src/database_client.dart';

Future<Response> onRequest(RequestContext context) async {
  final conn = await DatabaseClient.connection;

  // --------------------------------------------------------
  // SI ON VEUT JUSTE LIRE LA LISTE DES PATRIMOINES (GET)
  // --------------------------------------------------------
  if (context.request.method == HttpMethod.get) {
    try {
      // On va chercher tous les sites enregistrés dans la table places
      final results = await conn.execute(
        'SELECT id, name, description, description_mg, category, image_url, coordinates FROM public.places',
      );

      final places = results.map((resultRow) {
        // On transforme la ligne SQL en dictionnaire pour lire facilement avec les noms des colonnes
        final row = resultRow.toColumnMap();

        final id = row['id'];
        final nameData = row['name'];
        // Si le nom est du texte brut, on le décode pour retrouver le dictionnaire {"fr": "...", "mg": "..."}
        final nameJson = nameData is String ? jsonDecode(nameData) : nameData;

        return {
          'id': id,
          'name': nameJson,
          'description': row['description'] ?? '',
          'description_mg': row['description_mg'] ?? '',
          'category': row['category'] ?? 'Patrimoine',
          'image_url': row['image_url'] ?? '',
          'coordinates': row['coordinates'] ?? '', // Format "POINT(longitude latitude)"
        };
      }).toList();

      // On renvoie toute la liste sous forme de JSON à l'application Flutter
      return Response.json(body: places);
    } catch (e) {
      return Response.json(
        body: {'error': 'Erreur lors de la récupération : $e'},
        statusCode: 500,
      );
    }
  }

  // --------------------------------------------------------
  // SI ON VEUT AJOUTER UN NOUVEAU PATRIMOINE (POST)
  // --------------------------------------------------------
  if (context.request.method == HttpMethod.post) {
    try {
      // On récupère le jeton JWT que le middleware a validé pour savoir qui est connecté
      final jwt = context.read<JWT>();
      final payload = jwt.payload as Map<String, dynamic>;
      final userId = payload['userId'];

      // On récupère les données envoyées par le formulaire de l'application Flutter
      final body = await context.request.json() as Map<String, dynamic>;
      
      final nameFr = body['nameFr'] as String;
      final nameMg = body['nameMg'] as String;
      final description = body['description'] as String;
      final descriptionMg = body['descriptionMg'] ?? '';
      final category = body['category'] ?? 'Patrimoine';
      final imageUrl = body['imageUrl'] ?? '';
      final latitude = body['latitude'] as double;
      final longitude = body['longitude'] as double;

      // On prépare le champ 'name' pour qu'il soit stocké en JSONB {"fr": "...", "mg": "..."}
      final nameJsonB = jsonEncode({'fr': nameFr, 'mg': nameMg});
      
      // On transforme les coordonnées reçues au format géographique POINT de PostgreSQL
      final pointWKT = 'POINT($longitude $latitude)';

      // On insère le tout proprement dans la base de données
      await conn.execute(
        'INSERT INTO public.places (name, description, description_mg, category, image_url, coordinates) '
        'VALUES (\$1, \$2, \$3, \$4, \$5, \$6)',
        parameters: [nameJsonB, description, descriptionMg, category, imageUrl, pointWKT],
      );

      return Response.json(
        body: {'success': true, 'message': 'Patrimoine historique ajouté avec succès !'},
        statusCode: 201,
      );
    } catch (e) {
      return Response.json(
        body: {'error': 'Erreur lors de l\'insertion : $e'},
        statusCode: 500,
      );
    }
  }

  // Si quelqu'un essaie de faire du PUT ou du DELETE sur cette URL, on lui dit que c'est interdit
  return Response(statusCode: 405);
}