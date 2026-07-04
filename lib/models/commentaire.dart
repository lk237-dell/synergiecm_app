class Commentaire {
  final int id;
  final String auteur;
  final String texte;
  final String temps;

  Commentaire({required this.id, required this.auteur, required this.texte, required this.temps});

  factory Commentaire.fromJson(Map<String, dynamic> json) => Commentaire(
        id: json['id'],
        auteur: '${json['profil']?['prenom'] ?? ''} ${json['profil']?['nom'] ?? ''}'.trim(),
        texte: json['texte'] ?? '',
        temps: json['created_at']?.toString().substring(0, 16) ?? '',
      );
}
