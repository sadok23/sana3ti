class Portefeuille {
  final String id;
  final double soldeDisponible;
  final double totalGagne;

  Portefeuille({
    required this.id,
    required this.soldeDisponible,
    required this.totalGagne,
  });

  factory Portefeuille.fromJson(Map<String, dynamic> json) {
    return Portefeuille(
      id: json['id'].toString(),
      soldeDisponible: (json['soldeDisponible'] as num).toDouble(),
      totalGagne: (json['totalGagne'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'soldeDisponible': soldeDisponible,
      'totalGagne': totalGagne,
    };
  }
}
