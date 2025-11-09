import 'package:sana3ti/models/client.dart';
import 'package:sana3ti/models/ouvrier.dart';
import 'package:sana3ti/models/photo.dart';

class Demande {
  final int id;
  final Client client;
  final String categorie;
  final String description;
  final List<Photo> photos;
  final String adresse;
  final double? latitude;
  final double? longitude;
  final DateTime dateHeure;
  final double prix;
  final String modePaiement;
  final String statut;
  final int commandeCount; // New field for number of commands
  final bool hasCurrentOuvrierCommande; // New field

  Demande({
    required this.id,
    required this.client,
    required this.categorie,
    required this.description,
    required this.photos,
    required this.adresse,
    this.latitude,
    this.longitude,
    required this.dateHeure,
    required this.prix,
    required this.modePaiement,
    required this.statut,
    this.commandeCount = 0, // Initialize with a default value
    this.hasCurrentOuvrierCommande = false, // Initialize with a default value
  });

  factory Demande.fromJson(Map<String, dynamic> json) {
    return Demande(
      id: json['id'],
      client: Client.fromJson(json['client']),
      categorie: json['categorie'],
      description: json['description'],
      photos: (json['photos'] as List)
          .map((photoJson) => Photo.fromJson(photoJson))
          .toList(),
      adresse: json['adresse'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      dateHeure: DateTime.parse(json['dateHeure']),
      prix: json['prix'],
      modePaiement: json['modePaiement'],
      statut: json['statut'],
      commandeCount: json['commande_count'] ?? 0, // Parse the new field
      hasCurrentOuvrierCommande:
          json['has_current_ouvrier_commande'] ?? false, // Parse the new field
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client': client.toJson(),
      'categorie': categorie,
      'description': description,
      'photos': photos.map((photo) => photo.toJson()).toList(),
      'adresse': adresse,
      'latitude': latitude,
      'longitude': longitude,
      'dateHeure': dateHeure.toIso8601String(),
      'prix': prix,
      'modePaiement': modePaiement,
      'statut': statut,
      'commande_count': commandeCount,
      'has_current_ouvrier_commande': hasCurrentOuvrierCommande,
    };
  }
}
