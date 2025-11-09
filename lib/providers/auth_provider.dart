// auth_provider.dart
import 'dart:convert'; // Import for json encoding/decoding
import 'package:flutter/material.dart';
import 'package:sana3ti/services/auth_service.dart';
// ...existing code... (user model import intentionally removed)
import 'package:sana3ti/models/ouvrier.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Import shared_preferences

class AuthProvider with ChangeNotifier {
  Ouvrier? _ouvrier;
  String? _accessToken;
  String? _refreshToken;
  final AuthService _authService = AuthService();
  bool _isLoading = true; // Add a loading state

  bool get isLoading => _isLoading; // Getter for loading state

  Ouvrier? get ouvrier => _ouvrier;
  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;
  bool get isAuthenticated => _ouvrier != null && _accessToken != null;

  Future<bool> register(Map<String, dynamic> userData) async {
    try {
      // This register is for clients, so we don't need to handle it here.
      return false;
    } catch (e) {
      print('Registration failed: $e');
      return false;
    }
  }

  Future<bool> loginOuvrier(String email, String password) async {
    try {
      final response = await _authService.loginOuvrier(email, password);
      final ouvrier = response['ouvrier'] as Ouvrier?;
      final accessToken = response['access_token'] as String?;
      final refreshToken = response['refresh_token'] as String?;

      if (ouvrier != null && accessToken != null && refreshToken != null) {
        _ouvrier = ouvrier;
        _accessToken = accessToken;
        _refreshToken = refreshToken;
        await _saveAuthData(
          json.encode(_ouvrier!.toJson()),
          _accessToken!,
          _refreshToken!,
        );
        // Initialize notification service (register FCM token and websocket)
        try {
          // We don't have a BuildContext here; NotificationService.init requires a context to access provider
          // We'll attempt to initialize later from widgets binding; for now just notify listeners.
        } catch (_) {}
        notifyListeners();
        return true;
      } else {
        throw Exception('Invalid login response from server.');
      }
    } catch (e) {
      print('Ouvrier login failed: $e');
      return false;
    }
  }

  Future<bool> registerOuvrier(Map<String, dynamic> ouvrierData) async {
    try {
      final response = await _authService.registerOuvrier(ouvrierData);
      final ouvrier = response['ouvrier'] as Ouvrier?;
      final accessToken = response['access_token'] as String?;
      final refreshToken = response['refresh_token'] as String?;

      if (ouvrier != null && accessToken != null && refreshToken != null) {
        _ouvrier = ouvrier;
        _accessToken = accessToken;
        _refreshToken = refreshToken;
        await _saveAuthData(
          json.encode(_ouvrier!.toJson()),
          _accessToken!,
          _refreshToken!,
        );
        notifyListeners();
        return true;
      } else {
        throw Exception('Invalid registration response from server.');
      }
    } catch (e) {
      print('Ouvrier registration failed: $e');
      return false;
    }
  }

  void logout() async {
    _ouvrier = null;
    _accessToken = null;
    _refreshToken = null;
    await _clearAuthData(); // Clear saved data
    notifyListeners();
  }

  Future<void> _saveAuthData(
    String ouvrierJson,
    String accessToken,
    String refreshToken,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ouvrier_data', ouvrierJson);
    await prefs.setString('access_token', accessToken);
    await prefs.setString('refresh_token', refreshToken);
  }

  Future<void> _clearAuthData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('ouvrier_data');
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
  }

  Future<void> loadAuthData() async {
    _isLoading = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    final ouvrierJson = prefs.getString('ouvrier_data');
    final accessToken = prefs.getString('access_token');
    final refreshToken = prefs.getString('refresh_token');

    if (ouvrierJson != null && accessToken != null && refreshToken != null) {
      _ouvrier = Ouvrier.fromJson(json.decode(ouvrierJson));
      _accessToken = accessToken;
      _refreshToken = refreshToken;
      // Note: we cannot call NotificationService.init here (no BuildContext).
      // The app's root widget (main.dart) calls NotificationService.init after authProvider.isAuthenticated is true.
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<String?> refreshAccessToken() async {
    if (_refreshToken == null) {
      return null;
    }
    try {
      final newAccessToken = await _authService.refreshToken(_refreshToken!);
      _accessToken = newAccessToken;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('access_token', newAccessToken);
      notifyListeners();
      return newAccessToken;
    } catch (e) {
      print('Failed to refresh access token: $e');
      logout(); // Log out if refresh fails
      return null;
    }
  }
}
