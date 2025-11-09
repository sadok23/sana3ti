// api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart'; // Import provider
import 'package:sana3ti/providers/auth_provider.dart'; // Import AuthProvider
import 'package:flutter/material.dart'; // Import for BuildContext

class ApiService {
  final String _baseUrl =
      'http://10.0.2.2:8000'; // Replace with your Django API base URL

  String get baseUrl => _baseUrl; // Public getter for _baseUrl

  // Add a BuildContext to the ApiService constructor
  final BuildContext? context;
  ApiService({this.context});

  Future<http.Response> _sendRequest(
    String method,
    String endpoint, {
    String? token,
    Map<String, dynamic>? data,
  }) async {
    final uri = Uri.parse('$_baseUrl$endpoint');
    final headers = _getHeaders(token);
    http.Response response;

    switch (method) {
      case 'GET':
        response = await http.get(uri, headers: headers);
        break;
      case 'POST':
        response = await http.post(
          uri,
          headers: headers,
          body: json.encode(data),
        );
        break;
      case 'PUT':
        response = await http.put(
          uri,
          headers: headers,
          body: json.encode(data),
        );
        break;
      case 'DELETE':
        response = await http.delete(uri, headers: headers);
        break;
      default:
        throw Exception('Unsupported HTTP method');
    }
    return response;
  }

  Future<http.Response> _handleResponse(
    String method,
    String endpoint, {
    String? token,
    Map<String, dynamic>? data,
  }) async {
    http.Response response = await _sendRequest(
      method,
      endpoint,
      token: token,
      data: data,
    );

    if (response.statusCode == 401 && context != null) {
      // Token might be expired, try to refresh
      final authProvider = Provider.of<AuthProvider>(context!, listen: false);
      final newAccessToken = await authProvider.refreshAccessToken();

      if (newAccessToken != null) {
        // Retry the original request with the new token
        response = await _sendRequest(
          method,
          endpoint,
          token: newAccessToken,
          data: data,
        );
      } else {
        // If refresh failed, force logout
        authProvider.logout();
      }
    }
    return response;
  }

  Future<http.Response> get(String endpoint, {String? token}) async {
    return _handleResponse('GET', endpoint, token: token);
  }

  Future<http.Response> post(
    String endpoint,
    Map<String, dynamic> data, {
    String? token,
  }) async {
    return _handleResponse('POST', endpoint, token: token, data: data);
  }

  Future<http.Response> put(
    String endpoint,
    Map<String, dynamic> data, {
    String? token,
  }) async {
    return _handleResponse('PUT', endpoint, token: token, data: data);
  }

  Future<http.Response> delete(String endpoint, {String? token}) async {
    return _handleResponse('DELETE', endpoint, token: token);
  }

  Map<String, String> _getHeaders(String? token) {
    final Map<String, String> headers = {'Content-Type': 'application/json'};
    if (token != null) {
      headers['Authorization'] =
          'Bearer $token'; // Using Bearer token for JWT authentication
    }
    return headers;
  }

  Future<http.Response> updateExpiredDemandes() async {
    return await post('/api/demandes/update_expired_demandes/', {});
  }

  Future<http.Response> getOuvrierMissions(int ouvrierId, String token) async {
    return await get('/api/ouvriers/$ouvrierId/my_missions/', token: token);
  }

  Future<http.Response> updateDemandeStatus(int ouvrierId, int demandeId, String newStatus, String token) async {
    return await post(
      '/api/ouvriers/$ouvrierId/update_demande_status/',
      {'demande_id': demandeId, 'new_status': newStatus},
      token: token,
    );
  }

  Future<http.Response> getOuvrierFinancialSummary(int ouvrierId, String token) async {
    return await get('/api/ouvriers/$ouvrierId/financial_summary/', token: token);
  }

  Future<http.Response> getPosts(String token) async {
    return await get('/api/posts/', token: token);
  }

  Future<http.Response> likePost(int postId, String token) async {
    return await post('/api/posts/$postId/like/', {}, token: token);
  }
}
