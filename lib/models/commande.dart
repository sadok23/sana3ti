import 'package:sana3ti/models/demande.dart';
import 'package:sana3ti/models/ouvrier.dart';

enum EtatCommande { enAttente, acceptee, refusee, enNegociation, confirmee }

class Commande {
  final String id;
  final Demande demande;
  final Ouvrier ouvrier;
  final EtatCommande etat;
  final double prix;
  final double? prixNegocie;

  Commande({
    required this.id,
    required this.demande,
    required this.ouvrier,
    required this.etat,
    required this.prix,
    this.prixNegocie,
  });

  factory Commande.fromJson(Map<String, dynamic> json) {
    return Commande(
      id: json['id'].toString(),
      demande: Demande.fromJson(json['demande']),
      ouvrier: Ouvrier.fromJson(json['ouvrier']),
      etat: EtatCommande.values.firstWhere((e) => e.toString().split('.').last == json['etat']),
      prix: (json['prix'] as num).toDouble(),
      prixNegocie: (json['prix_negocie'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'demande': demande.toJson(),
      'ouvrier': ouvrier.toJson(),
      'etat': etat.toString().split('.').last,
      'prix': prix,
      'prix_negocie': prixNegocie,
    };
  }
}
