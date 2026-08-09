import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  // Pass à 'false' pour connecter ton vrai backend
  static const bool isMock = true; 

  static const String baseUrl = 'https://ton-backend.com/api'; 
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // ---------------------------------------------------------------------------
  // JSON DE SIMULATION (MOCKS)
  // ---------------------------------------------------------------------------
  static const Map<String, dynamic> mockRegisterJson = {
    "status": "success",
    "message": "Utilisateur créé avec succès",
    "data": {
      "id": 1,
      "name": "Jean Dupont",
      "email": "jean.dupont@example.com"
    }
  };

  static const Map<String, dynamic> mockLoginJson = {
    "status": "success",
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkplYW4gRHVwb250IiwiaWF0IjoxNTE2MjM5MDIyfQ.SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c",
    "user": {
      "id": 1,
      "name": "Jean Dupont",
      "email": "jean.dupont@example.com"
    }
  };

  static const Map<String, dynamic> mockProfileJson = {
    "id": 1,
    "name": "Jean Dupont",
    "email": "jean.dupont@example.com"
  };

  static const Map<String, dynamic> mockUpdateProfileJson = {
    "status": "success",
    "message": "Profil mis à jour avec succès",
    "user": {
      "id": 1,
      "name": "Jean Dupont Updated",
      "email": "jean.dupont@example.com"
    }
  };

  // ---------------------------------------------------------------------------
  // GESTION DU TOKEN SÉCURISÉ
  // ---------------------------------------------------------------------------
  Future<void> saveToken(String token) async {
    await _storage.write(key: 'jwt_token', value: token);
  }

  Future<String?> getToken() async {
    return await _storage.read(key: 'jwt_token');
  }

  Future<void> deleteToken() async {
    await _storage.delete(key: 'jwt_token');
  }

  // ---------------------------------------------------------------------------
  // APPELS API
  // ---------------------------------------------------------------------------

  // 1. Inscription (POST /api/register)
  Future<bool> register(String name, String email, String password) async {
    if (isMock) {
      // Simulation du délai réseau
      await Future.delayed(const Duration(milliseconds: 800));
      
      // Simulation de traitement avec le payload d'entrée
      final payload = {
        'name': name,
        'email': email,
        'password': password,
      };
      print('--> Mock POST /api/register - Payload: ${jsonEncode(payload)}');
      print('<-- Mock Response: ${jsonEncode(mockRegisterJson)}');

      return mockRegisterJson['status'] == 'success';
    }

    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
      }),
    );
    return response.statusCode == 200 || response.statusCode == 201;
  }

  // 2. Connexion (POST /api/login)
  Future<bool> login(String email, String password) async {
    if (isMock) {
      await Future.delayed(const Duration(milliseconds: 800));

      final payload = {
        'email': email,
        'password': password,
      };
      print('--> Mock POST /api/login - Payload: ${jsonEncode(payload)}');
      print('<-- Mock Response: ${jsonEncode(mockLoginJson)}');

      if (mockLoginJson['status'] == 'success') {
        String token = mockLoginJson['token'];
        await saveToken(token);
        return true;
      }
      return false;
    }

    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      String token = data['token'];
      await saveToken(token);
      return true;
    }
    return false;
  }

  // 3. Obtenir le profil (GET /api/profile)
  Future<Map<String, dynamic>?> getProfile() async {
    String? token = await getToken();
    if (token == null) return null;

    if (isMock) {
      await Future.delayed(const Duration(milliseconds: 600));

      print('--> Mock GET /api/profile - Header Auth: Bearer $token');
      print('<-- Mock Response: ${jsonEncode(mockProfileJson)}');

      return mockProfileJson;
    }

    final response = await http.get(
      Uri.parse('$baseUrl/profile'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return null;
  }

  // 4. Modifier le profil (PUT /api/profile)
  Future<bool> updateProfile(String name, String email, String? password) async {
    String? token = await getToken();
    if (token == null) return false;

    final Map<String, dynamic> body = {
      'name': name,
      'email': email,
    };
    if (password != null && password.isNotEmpty) {
      body['password'] = password;
    }

    if (isMock) {
      await Future.delayed(const Duration(milliseconds: 800));

      print('--> Mock PUT /api/profile - Header Auth: Bearer $token');
      print('--> Payload: ${jsonEncode(body)}');
      print('<-- Mock Response: ${jsonEncode(mockUpdateProfileJson)}');

      return mockUpdateProfileJson['status'] == 'success';
    }

    final response = await http.put(
      Uri.parse('$baseUrl/profile'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );

    return response.statusCode == 200;
  }

  // 5. Déconnexion
  Future<void> logout() async {
    await deleteToken();
  }
}