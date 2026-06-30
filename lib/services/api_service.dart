import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart'; // AJOUTÉ : Pour manipuler XFile sur le Web et Mobile

class ApiService {
  // CONFIGURATION POUR CHROME :
  // On utilise localhost pour que le navigateur trouve directement le serveur Dart Frog.
  //final Dio _dio = Dio(BaseOptions(baseUrl: 'http://localhost:8080'));
  final Dio _dio = Dio(BaseOptions(baseUrl: 'http://192.168.1.102:8080'));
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
      if (!_dio.options.headers.containsKey('Authorization') || _token == null) {
        await initAuth();
      }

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
      if (!_dio.options.headers.containsKey('Authorization') || _token == null) {
        await initAuth();
      }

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
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);
        
        if (data['user'] != null) {
          final user = data['user'] as Map<String, dynamic>;
          await prefs.setString('user_email', user['email'] ?? email);
          await prefs.setString('user_name', user['name'] ?? 'Francia');
          // Optionnel : Sauvegarde du rôle s'il est renvoyé par le serveur lors du login
          if (user['role'] != null) {
            await prefs.setString('user_role', user['role']);
          }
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

  /// Envoie la demande de modification du mot de passe au serveur Dart Frog
  Future<Map<String, dynamic>> changePassword(String oldPassword, String newPassword) async {
    try {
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

  /// MODIFIÉ : Ajoute un nouveau patrimoine compatible Web (Chrome) et Mobile sans erreur Namespace
  Future<bool> addPlace({
    required String nameFr,
    required String nameMg,
    required String description,
    required double latitude,
    required double longitude,
    String category = 'Patrimoine',
    required XFile? xFile, // Changé de File? imageFile à XFile? xFile pour compatibilité universelle
  }) async {
    try {
      if (!_dio.options.headers.containsKey('Authorization') || _token == null) {
        await initAuth();
      }

      // Préparation des données textuelles et numériques
      final Map<String, dynamic> formDataMap = {
        'nameFr': nameFr,
        'nameMg': nameMg,
        'description': description,
        'latitude': latitude,
        'longitude': longitude,
        'category': category,
      };

      // CORRIGÉ POUR LE WEB : Lecture sous forme d'octets binaires (bytes)
      if (xFile != null) {
        final bytes = await xFile.readAsBytes();
        
        formDataMap['image'] = MultipartFile.fromBytes(
          bytes,
          filename: xFile.name, // Nom original du fichier fourni par l'image_picker
        );
      }

      final FormData formData = FormData.fromMap(formDataMap);

      // Envoi Multipart au serveur Dart Frog
      final response = await _dio.post(
        '/places',
        data: formData,
      );

      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      print("Erreur lors de l'ajout du patrimoine : $e");
      return false;
    }
  }

  // Utilise maintenant '/favorites' au lieu de '/places/favorites'
  Future<bool> toggleFavorite(int placeId, bool isFavorite) async {
    try {
      if (!_dio.options.headers.containsKey('Authorization') || _token == null) {
        await initAuth();
      }

      final response = await _dio.post(
        '/favorites',
        data: {'placeId': placeId},
      );
      
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // Pointe désormais sur '/visites' (routes/visites/index.dart)
  Future<bool> markAsVisited(int placeId) async {
    try {
      if (!_dio.options.headers.containsKey('Authorization') || _token == null) {
        await initAuth();
      }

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
    await prefs.remove('user_email');
    await prefs.remove('user_name');
    await prefs.remove('user_role');
    _dio.options.headers.remove('Authorization');
    _token = null;
  }
}