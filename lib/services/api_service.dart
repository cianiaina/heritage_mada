import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // CONFIGURATION POUR CHROME :
  // On utilise localhost pour que le navigateur trouve directement le serveur Dart Frog.
  final Dio _dio = Dio(BaseOptions(baseUrl: 'http://localhost:8080'));
  String? _token;

  // On récupère le jeton stocké sur la machine s'il existe pour reconnecter l'utilisateur
  Future<void> initAuth() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    if (_token != null) {
      // On ajoute automatiquement le jeton dans les en-têtes de toutes les requêtes
      _dio.options.headers['Authorization'] = 'Bearer $_token';
    }
  }

  /// Récupère la liste des patrimoines mis en favoris par l'utilisateur connecté
  Future<List<dynamic>> fetchFavorites() async {
    try {
      // SÉCURITÉ ESSENTIELLE : Si le token n'est pas encore chargé dans l'instance Dio,
      // on force une lecture rapide pour éviter la déconnexion asynchrone au démarrage.
      if (!_dio.options.headers.containsKey('Authorization') || _token == null) {
        await initAuth();
      }

      // L'instance _dio inclut maintenant à coup sûr le Token JWT dans les en-têtes
      final response = await _dio.get('/favorites');
      
      if (response.statusCode == 200) {
        return response.data as List<dynamic>;
      }
      throw Exception('Impossible de charger les favoris (Code: ${response.statusCode})');
    } catch (e) {
      throw Exception('Erreur lors de la récupération des favoris : $e');
    }
  }

  /// NOUVEAU : Récupère la liste des patrimoines visités par l'utilisateur connecté
  Future<List<dynamic>> fetchVisited() async {
    try {
      // Sécurité token asynchrone avant l'appel
      if (!_dio.options.headers.containsKey('Authorization') || _token == null) {
        await initAuth();
      }

      // Cible précisément routes/visites/index.dart en GET
      final response = await _dio.get('/visites');
      
      if (response.statusCode == 200) {
        return response.data as List<dynamic>;
      }
      return [];
    } catch (e) {
      print('Erreur lors du fetch des visites : $e');
      return [];
    }
  }

  // Permet de se connecter avec un email et un mot de passe
  Future<Map<String, dynamic>?> login(String email, String password) async {
    try {
      final response = await _dio.post('/auth/login', data: {'email': email, 'password': password});
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final token = data['token'] as String;
        
        // On sauvegarde le jeton sur la machine
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);
        
        // MODIFICATION : Sauvegarde locale du nom et de l'e-mail pour l'écran Profil
        if (data['user'] != null) {
          final user = data['user'] as Map<String, dynamic>;
          await prefs.setString('user_email', user['email'] ?? email);
          await prefs.setString('user_name', user['name'] ?? 'Francia');
        }
        
        _token = token;
        _dio.options.headers['Authorization'] = 'Bearer $token';
        
        return data['user'] as Map<String, dynamic>;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// NOUVEAU : Envoie la demande de modification du mot de passe au serveur Dart Frog
  Future<Map<String, dynamic>> changePassword(String oldPassword, String newPassword) async {
    try {
      // Sécurité token asynchrone avant l'appel
      if (!_dio.options.headers.containsKey('Authorization') || _token == null) {
        await initAuth();
      }

      final response = await _dio.post(
        '/auth/change-password',
        data: {
          'oldPassword': oldPassword,
          'newPassword': newPassword,
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Mot de passe modifié avec succès !',
        };
      }
      return {'success': false, 'message': 'Une erreur inconnue est survenue.'};
    } on DioException catch (e) {
      // On extrait proprement le message d'erreur renvoyé par le backend Dart Frog
      final serverMessage = e.response?.data?['error'] ?? 'Impossible de modifier le mot de passe.';
      return {'success': false, 'message': serverMessage};
    } catch (e) {
      return {'success': false, 'message': 'Erreur réseau : $e'};
    }
  }

  // Récupère la liste de tous les patrimoines pour les afficher sur la carte
  Future<List<dynamic>> fetchPlaces() async {
    try {
      final response = await _dio.get('/places');
      if (response.statusCode == 200) {
        return response.data as List<dynamic>;
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // Ajoute un nouveau patrimoine historique dans la base de données
  Future<bool> addPlace({
    required String nameFr,
    required String nameMg,
    required String description,
    required double latitude,
    required double longitude,
    String category = 'Patrimoine',
    String imageUrl = '',
  }) async {
    try {
      final response = await _dio.post('/places', data: {
        'nameFr': nameFr,
        'nameMg': nameMg,
        'description': description,
        'latitude': latitude,
        'longitude': longitude,
        'category': category,
        'imageUrl': imageUrl,
      });
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // CORRIGÉ : Utilise maintenant '/favorites' au lieu de '/places/favorites'
  Future<bool> toggleFavorite(int placeId, bool isFavorite) async {
    try {
      // Sécurité token asynchrone avant l'appel
      if (!_dio.options.headers.containsKey('Authorization') || _token == null) {
        await initAuth();
      }

      // L'appel pointe désormais exactement vers routes/favorites/index.dart
      final response = await _dio.post(
        '/favorites',
        data: {'placeId': placeId},
      );
      
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // MODIFIÉ : Pointe désormais sur '/visites' (routes/visites/index.dart)
  Future<bool> markAsVisited(int placeId) async {
    try {
      // Sécurité token asynchrone avant l'appel
      if (!_dio.options.headers.containsKey('Authorization') || _token == null) {
        await initAuth();
      }

      // Changement d'URL appliqué ici pour cibler ta nouvelle route globale
      final response = await _dio.post('/visites', data: {'placeId': placeId});
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
  /// Enregistre un nouvel utilisateur sur le serveur Dart Frog
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/register',
        data: {
          'name': name,
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return {'success': true, 'message': response.data['message'] ?? 'Inscription réussie !'};
      }
      return {'success': false, 'message': 'Une erreur est survenue lors de l\'inscription.'};
    } on DioException catch (e) {
      final serverMessage = e.response?.data?['error'] ?? 'Impossible de finaliser l\'inscription.';
      return {'success': false, 'message': serverMessage};
    } catch (e) {
      return {'success': false, 'message': 'Erreur réseau : $e'};
    }
  }

  // Supprime le jeton et déconnecte complètement l'utilisateur
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    // Nettoyage des informations utilisateur
    await prefs.remove('user_email');
    await prefs.remove('user_name');
    _dio.options.headers.remove('Authorization');
    _token = null;
  }
}