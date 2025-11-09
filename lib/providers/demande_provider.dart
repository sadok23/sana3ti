import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:sana3ti/models/demande.dart';
import 'package:sana3ti/services/api_service.dart'; // Import ApiService
import 'package:sana3ti/providers/auth_provider.dart'; // Import AuthProvider
// Import NotificationService

class DemandeProvider with ChangeNotifier {
  late ApiService _apiService; // Make it late and non-final
  final List<Demande> _demandes = [];
  bool _isLoading = false;

  // Constructor to initialize ApiService with context
  DemandeProvider({BuildContext? context}) {
    _apiService = ApiService(context: context);
  }

  List<Demande> get demandes => _demandes;
  bool get isLoading => _isLoading;

void addDemande(Demande demande) {
  _demandes.insert(0, demande); // Add new demand to the top
  // Removed the call to NotificationService.playNotificationSound() as it's no longer used.
  notifyListeners();
}

  Future<void> fetchInitialDemands(String? accessToken) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.get('/api/demandes/', token: accessToken); // Assuming this endpoint returns all demands
      print('DemandeProvider: API Response Status Code: ${response.statusCode}');
      print('DemandeProvider: API Response Body: ${response.body}');
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        print('DemandeProvider: Raw API Response Data: ${json.encode(data)}'); // Added debug print
        _demandes.clear(); // Clear existing demands before adding new ones
        _demandes.addAll(data.map((json) => Demande.fromJson(json)).toList());
        print('DemandeProvider: Successfully loaded ${_demandes.length} demands.');
        // Filter and print demands with "en attente" status for debugging
        final List<Demande> enAttenteDemands = _demandes.where((demande) => demande.statut == 'en attente').toList();
        print('DemandeProvider: Demands with "en attente" status: ${enAttenteDemands.length}');
        for (var d in enAttenteDemands) {
          print('  - Demande ID: ${d.id}, Statut: ${d.statut}, Date: ${d.dateHeure}');
        }
      } else {
        print('DemandeProvider: Failed to load demands: ${response.body}');
      }
    } catch (e) {
      print('DemandeProvider: Error fetching demands: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
