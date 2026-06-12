import 'package:dart_frog/dart_frog.dart';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';

Handler middleware(Handler handler) {
  return (context) async {
    final method = context.request.method;
    final fullPath = context.request.uri.path;

    // 1. GESTION DU CORS GLOBAL (Requêtes de pré-vérification OPTIONS de Chrome)
    if (method == HttpMethod.options) {
      return Response(
        statusCode: 204,
        headers: {
          'Access-Control-Allow-Origin': '*',
          'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
          'Access-Control-Allow-Headers': 'Origin, Content-Type, Accept, Authorization, X-Requested-With',
          'Access-Control-Max-Age': '86400',
        },
      );
    }

    // 2. EXCOURSIONS PUBLIQUES : On traite immédiatement la réponse et on intercepte les crashs
    if (fullPath.startsWith('/auth') || (method == HttpMethod.get && fullPath == '/places')) {
      try {
        final response = await handler(context);
        return _addCorsHeaders(response);
      } catch (e) {
        print('--- CRASH DANS ROUTE PUBLIQUE ---');
        print('Erreur : $e');
        return Response.json(
          body: {'error': 'Erreur interne de la route publique.', 'details': e.toString()},
          statusCode: 500,
          headers: {'Access-Control-Allow-Origin': '*'},
        );
      }
    }

    // 3. VÉRIFICATION DU TOKEN SÉCURISÉ (Pour toutes les autres routes)
    final authHeader = context.request.headers['Authorization'];

    if (authHeader == null || !authHeader.startsWith('Bearer ')) {
      return Response.json(
        body: {'error': "Accès refusé. Jeton d'authentification manquant."},
        statusCode: 401,
        headers: {'Access-Control-Allow-Origin': '*'},
      );
    }

    final token = authHeader.substring(7);

    try {
      // Validation du jeton JWT
      final jwt = JWT.verify(token, SecretKey('CLE_SECRETE_HERITAGE_MADA_2026'));

      // Injection du JWT décodé dans le contexte pour l'associer aux sous-routes
      final updatedContext = context.provide<JWT>(() => jwt);

      final response = await handler(updatedContext);
      return _addCorsHeaders(response);
    } catch (e) {
      print('--- ÉCHEC DE VALIDATION JWT ---');
      print('Erreur : $e');
      print('--------------------------------');

      return Response.json(
        body: {
          'error': "Jeton d'authentification invalide ou expiré.",
          'details': e.toString(),
        },
        statusCode: 401,
        headers: {'Access-Control-Allow-Origin': '*'},
      );
    }
  };
}

/// Injecte systématiquement les en-têtes CORS nécessaires sur les réponses
Response _addCorsHeaders(Response response) {
  return response.copyWith(
    headers: {
      ...response.headers,
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
      'Access-Control-Allow-Headers': 'Origin, Content-Type, Accept, Authorization, X-Requested-With',
    },
  );
}