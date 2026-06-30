import 'dart:convert';
import 'package:crypt/crypt.dart';
import 'package:dart_frog/dart_frog.dart';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:heritage_mada_backend/src/database_client.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response(statusCode: 405);
  }

  try {
    final bodyText = await context.request.body();
    final data = jsonDecode(bodyText) as Map<String, dynamic>;

    final email = data['email']?.toString().trim() ?? '';
    final password = data['password']?.toString() ?? '';

    if (email.isEmpty || password.isEmpty) {
      return Response.json(body: {'error': 'Email et mot de passe requis.'}, statusCode: 400);
    }

    final conn = await DatabaseClient.connection;

    // MODIFICATION : On ajoute "role" à la sélection SQL
    final result = await conn.execute(
      'SELECT id, name, email, password_hash, role FROM users WHERE email = \$1',
      parameters: [email],
    );

    if (result.isEmpty) {
      return Response.json(body: {'error': 'Identifiants invalides.'}, statusCode: 401);
    }

    final row = result.first;
    final dbId = row[0];
    final dbName = row[1] ?? 'Utilisateur'; 
    final dbEmail = row[2].toString();
    final dbHashedPassword = row[3].toString(); 
    final dbRole = row[4]?.toString() ?? 'USER'; // MODIFICATION : Extraction du rôle (index 4)

    // Vérification du mot de passe avec Crypt
    if (!Crypt(dbHashedPassword).match(password)) {
      return Response.json(body: {'error': 'Identifiants invalides.'}, statusCode: 401);
    }

    // Génération du Token JWT
    final jwt = JWT({'userId': dbId});
    final token = jwt.sign(SecretKey('CLE_SECRETE_HERITAGE_MADA_2026'), expiresIn: const Duration(days: 7));

    // MODIFICATION : On inclut désormais 'role' dans la réponse JSON envoyée à Flutter
    return Response.json(body: {
      'token': token,
      'user': {
        'id': dbId,
        'name': dbName,
        'email': dbEmail,
        'role': dbRole, // Transmis proprement à Flutter !
      }
    });
  } catch (e) {
    print('--- CRASH LOGIQUE LOGIN ---');
    print(e);
    return Response.json(body: {'error': 'Erreur interne du serveur : $e'}, statusCode: 500);
  }
}