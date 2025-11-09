import 'package:sana3ti/models/client.dart';
import 'package:sana3ti/models/ouvrier.dart';

class Avis {
  final String id;
  final Client client;
  final Ouvrier ouvrier;
  final int note;
  final String commentaire;

  Avis({
    required this.id,
    required this.client,
    required this.ouvrier,
    required this.note,
    required this.commentaire,
  });

  factory Avis.fromJson(Map<String, dynamic> json) {
    return Avis(
      id: json['id'].toString(),
      client: Client.fromJson(json['client']),
      ouvrier: Ouvrier.fromJson(json['ouvrier']),
      note: json['note'],
      commentaire: json['commentaire'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client': client.toJson(),
      'ouvrier': ouvrier.toJson(),
      'note': note,
      'commentaire': commentaire,
    };
  }
}
