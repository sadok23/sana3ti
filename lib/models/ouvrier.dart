import 'package:sana3ti/models/user.dart';
import 'package:sana3ti/models/photo.dart';
import 'package:sana3ti/models/portefeuille.dart';

enum ThemeChoice { dark, light }

class Ouvrier {
  final String id;
  final User user;
  final String rib;
  final double? latitude;
  final double? longitude;
  final bool notification;
  final String? fcmToken;
  final ThemeChoice theme;
  final String categorie;
  final List<Photo> galerie;
  final String? description;
  final bool enLigne;
  final int nbMissions;
  final double tauxSucces;
  final Portefeuille portefeuille;

  Ouvrier({
    required this.id,
    required this.user,
    required this.rib,
    this.latitude,
    this.longitude,
    required this.notification,
    this.fcmToken,
    required this.theme,
    required this.categorie,
    required this.galerie,
    this.description,
    required this.enLigne,
    required this.nbMissions,
    required this.tauxSucces,
    required this.portefeuille,
  });

  factory Ouvrier.fromJson(Map<String, dynamic> json) {
    return Ouvrier(
      id: json['id'].toString(),
      user: User.fromJson(json['user']),
      rib: json['rib'],
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      notification: json['notification'],
      fcmToken: json['fcm_token'],
      theme: ThemeChoice.values.firstWhere((e) => e.toString().split('.').last == json['theme']),
      categorie: json['categorie'],
      galerie: (json['galerie'] as List<dynamic>)
          .map((e) => Photo.fromJson(e as Map<String, dynamic>))
          .toList(),
      description: json['description'],
      enLigne: json['enLigne'],
      nbMissions: json['nbMissions'],
      tauxSucces: (json['tauxSucces'] as num).toDouble(),
      portefeuille: Portefeuille.fromJson(json['portefeuille']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user': user.toJson(),
      'rib': rib,
      'latitude': latitude,
      'longitude': longitude,
      'notification': notification,
      'fcm_token': fcmToken,
      'theme': theme.toString().split('.').last,
      'categorie': categorie,
      'galerie': galerie.map((e) => e.toJson()).toList(),
      'description': description,
      'enLigne': enLigne,
      'nbMissions': nbMissions,
      'tauxSucces': tauxSucces,
      'portefeuille': portefeuille.toJson(),
    };
  }
}
