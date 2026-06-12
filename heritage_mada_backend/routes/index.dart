import 'package:dart_frog/dart_frog.dart';
import 'package:heritage_mada_backend/src/database_client.dart';

Future<Response> onRequest(RequestContext context) async {
  // On accepte uniquement le GET pour tester facilement depuis un navigateur
  // sans être bloqué par la vérification JWT du middleware
  if (context.request.method != HttpMethod.get) {
    return Response(statusCode: 405);
  }

  try {
    // Récupération de l'instance de connexion
    final conn = await DatabaseClient.connection;
    
    // Exécution d'une requête de ping pour valider que PostgreSQL répond bien
    await conn.execute('SELECT 1');
    
    return Response(
      body: 'Connexion à PostgreSQL réussie et active !',
      headers: {'Content-Type': 'text/plain; charset=utf-8'},
    );
  } catch (e) {
    // Retourne l'erreur proprement en cas de problème de connexion
    return Response(
      body: 'Erreur de connexion à la base de données : $e',
      statusCode: 500,
      headers: {'Content-Type': 'text/plain; charset=utf-8'},
    );
  }
}