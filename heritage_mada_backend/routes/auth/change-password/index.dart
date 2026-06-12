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
    final jwt = context.read<JWT>();
    final userId = jwt.payload['userId'];

    final bodyText = await context.request.body();
    final data = jsonDecode(bodyText) as Map<String, dynamic>;
    
    final oldPassword = data['oldPassword']?.toString() ?? '';
    final newPassword = data['newPassword']?.toString() ?? '';

    if (oldPassword.isEmpty || newPassword.isEmpty) {
      return Response.json(body: {'error': 'Tous les champs sont obligatoires.'}, statusCode: 400);
    }

    final conn = await DatabaseClient.connection;

    // CORRECTION : Sélection de "password_hash" et utilisation de \$1
    final result = await conn.execute(
      'SELECT password_hash FROM users WHERE id = \$1',
      parameters: [userId],
    );

    if (result.isEmpty) {
      return Response.json(body: {'error': 'Utilisateur introuvable.'}, statusCode: 404);
    }

    // Récupération universelle par index (première ligne, première colonne)
    final currentHashedPassword = result.first[0].toString();

    if (!Crypt(currentHashedPassword).match(oldPassword)) {
      return Response.json(body: {'error': 'Le mot de passe actuel est incorrect.'}, statusCode: 401);
    }

    final newHash = Crypt.sha256(newPassword).toString();
    
    // CORRECTION : Mise à jour de "password_hash" avec \$1 et \$2
    await conn.execute(
      'UPDATE users SET password_hash = \$1 WHERE id = \$2',
      parameters: [newHash, userId],
    );

    return Response.json(body: {'message': 'Mot de passe modifié avec succès !'});
  } catch (e) {
    return Response.json(body: {'error': 'Erreur serveur : $e'}, statusCode: 500);
  }
}