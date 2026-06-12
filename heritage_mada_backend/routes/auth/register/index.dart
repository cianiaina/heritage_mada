import 'dart:convert';
import 'package:crypt/crypt.dart';
import 'package:dart_frog/dart_frog.dart';
import 'package:heritage_mada_backend/src/database_client.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response(statusCode: 405);
  }

  try {
    final bodyText = await context.request.body();
    final data = jsonDecode(bodyText) as Map<String, dynamic>;

    final name = data['name']?.toString().trim() ?? '';
    final email = data['email']?.toString().trim() ?? '';
    final password = data['password']?.toString() ?? '';

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      return Response.json(
        body: {'error': 'Tous les champs sont obligatoires (Nom, Email, Mot de passe).'},
        statusCode: 400,
      );
    }

    final conn = await DatabaseClient.connection;

    // 1. Vérification de l'email existant
    final existingUser = await conn.execute(
      'SELECT id FROM users WHERE email = \$1',
      parameters: [email],
    );

    if (existingUser.isNotEmpty) {
      return Response.json(
        body: {'error': 'Cette adresse e-mail est déjà utilisée.'},
        statusCode: 409,
      );
    }

    // 2. Hasher le mot de passe
    final hashedPassword = Crypt.sha256(password).toString();

    // 3. Insertion propre dans "password_hash" et "username" conforme à PostgreSQL
    await conn.execute(
      'INSERT INTO users (name, username, email, password_hash, created_at) VALUES (\$1, \$2, \$3, \$4, NOW())',
      parameters: [name, email.split('@')[0], email, hashedPassword],
    );

    return Response.json(
      body: {'message': 'Inscription réussie ! Vous pouvez maintenant vous connecter.'},
      statusCode: 201,
    );
  } catch (e) {
    print('--- CRASH LOGIQUE REGISTER ---');
    print(e);
    return Response.json(body: {'error': 'Erreur interne du serveur : $e'}, statusCode: 500);
  }
}