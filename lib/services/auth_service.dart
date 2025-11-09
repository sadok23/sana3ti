// auth_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:sana3ti/models/user.dart'; // Assuming you have a User model
import 'package:sana3ti/models/ouvrier.dart'; // Import Ouvrier model
import 'package:sana3ti/services/api_service.dart'; // Assuming you have an ApiService

class AuthService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _apiService.post(
      '/api/client-login/', // Use the client login endpoint
      {'email': email, 'password': password},
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['user'] != null) {
        return {
          'user': User.fromJson(data['user']), // Return full user object
          'access_token': data['token'],
          'refresh_token':
              data['refresh'], // Assuming refresh token is returned
        };
      } else {
        throw Exception(
          'Failed to login client: User data is null in response.',
        );
      }
    } else {
      throw Exception('Failed to login: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    final response = await _apiService.post(
      '/api/register-client/', // This is the endpoint we just created in Django
      userData,
    );

    if (response.statusCode == 201) {
      final data = json.decode(response.body);
      // Assuming your Django registration API returns user data and a token
      return {
        'user': User.fromJson(
          data['user']['user'],
        ), // Adjusted to match the Django view's response structure
        'access_token': data['token'],
        'refresh_token': data['refresh'], // Assuming refresh token is returned
      };
    } else {
      throw Exception('Failed to register: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> registerOuvrier(
    Map<String, dynamic> ouvrierData,
  ) async {
    final response = await _apiService.post(
      '/api/register-ouvrier/', // New worker registration endpoint
      ouvrierData,
    );

    if (response.statusCode == 201) {
      final data = json.decode(response.body);
      return {
        'ouvrier': Ouvrier.fromJson(
          data['ouvrier'],
        ), // Return full ouvrier object
        'access_token': data['token'],
        'refresh_token': data['refresh'], // Assuming refresh token is returned
      };
    } else {
      throw Exception('Failed to register ouvrier: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> loginOuvrier(
    String email,
    String password,
  ) async {
    final response = await _apiService.post(
      '/api/ouvrier-login/', // New worker login endpoint
      {'email': email, 'password': password},
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['ouvrier'] != null) {
        return {
          'ouvrier': Ouvrier.fromJson(
            data['ouvrier'],
          ), // Return full ouvrier object
          'access_token': data['token'],
          'refresh_token': data['refresh'], // Assuming refresh token is returned
        };
      } else {
        throw Exception(
          'Failed to login ouvrier: Ouvrier data is null in response.',
        );
      }
    } else {
      throw Exception('Failed to login ouvrier: ${response.body}');
    }
  }

  Future<String> refreshToken(String refreshToken) async {
    final response = await _apiService.post('/api/token/refresh/', {
      'refresh': refreshToken,
    });

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['access'];
    } else {
      throw Exception('Failed to refresh token: ${response.body}');
    }
  }
}
