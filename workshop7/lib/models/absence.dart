class Absence {
  final int codMat;
  final int nce;
  final String dateA;
  final int nha;
  final int etudiantId; // Champ ajouté pour correspondre à la BDD

  Absence({
    required this.codMat,
    required this.nce,
    required this.dateA,
    required this.nha,
    this.etudiantId = 0, // Valeur par défaut
  });

  // Convertir l'objet Absence en Map pour l'envoyer au backend
  Map<String, dynamic> toJson() {
    return {
      'codMat': codMat,
      'nce': nce,
      'dateA': dateA,
      'nha': nha,
      'etudiantId': etudiantId,
    };
  }

  // Créer un objet Absence depuis JSON (pour la lecture)
  factory Absence.fromJson(Map<String, dynamic> json) {
    return Absence(
      codMat: json['codMat'] is int
          ? json['codMat']
          : int.parse(json['codMat'].toString()),
      nce: json['nce'] is int ? json['nce'] : int.parse(json['nce'].toString()),
      dateA: json['dateA'].toString(),
      nha: json['nha'] is int ? json['nha'] : int.parse(json['nha'].toString()),
      etudiantId: json['etudiantId'] ?? 0,
    );
  }

  @override
  String toString() {
    return 'Absence(codMat: $codMat, nce: $nce, dateA: $dateA, nha: $nha, etudiantId: $etudiantId)';
  }
}
