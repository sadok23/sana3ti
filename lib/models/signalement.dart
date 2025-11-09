import 'package:sana3ti/models/commande.dart';
import 'package:sana3ti/models/client.dart';

class Signalement {
  final String id;
  final Commande commande;
  final Client client;
  final String description;
  final DateTime date;

  Signalement({
    required this.id,
    required this.commande,
    required this.client,
    required this.description,
    required this.date,
  });

  factory Signalement.fromJson(Map<String, dynamic> json) {
    return Signalement(
      id: json['id'].toString(),
      commande: Commande.fromJson(json['commande']),
      client: Client.fromJson(json['client']),
      description: json['description'],
      date: DateTime.parse(json['date']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'commande': commande.toJson(),
      'client': client.toJson(),
      'description': description,
      'date': date.toIso8601String(),
    };
  }
}
