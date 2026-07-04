class Profil {
  final int id;
  final String email;
  final String role; // porteur | partenaire | both
  final String? handle;
  final String? nom;
  final String? prenom;
  final String? telephone;
  final String? whatsapp;
  final String? ville;
  final String? region;
  final String? niveauEtudes;
  final String? domaineFormation;
  final String? linkedin;
  final String? photo;
  final bool isVisitor;
  final bool isVerified;
  final List<String> competences;
  final List<String> langues;

  Profil({
    required this.id,
    required this.email,
    required this.role,
    this.handle,
    this.nom,
    this.prenom,
    this.telephone,
    this.whatsapp,
    this.ville,
    this.region,
    this.niveauEtudes,
    this.domaineFormation,
    this.linkedin,
    this.photo,
    this.isVisitor = false,
    this.isVerified = false,
    this.competences = const [],
    this.langues = const [],
  });

  String get nomComplet => '${prenom ?? ''} ${nom ?? ''}'.trim();

  factory Profil.visiteur() => Profil(id: 0, email: '', role: 'partenaire', isVisitor: true);

  factory Profil.fromJson(Map<String, dynamic> json) {
    return Profil(
      id: json['id'] ?? 0,
      email: json['email'] ?? '',
      role: json['role'] ?? 'porteur',
      handle: json['handle'],
      nom: json['nom'],
      prenom: json['prenom'],
      telephone: json['telephone'],
      whatsapp: json['whatsapp'],
      ville: json['ville'],
      region: json['region'],
      niveauEtudes: json['niveau_etudes'],
      domaineFormation: json['domaine_formation'],
      linkedin: json['linkedin'],
      photo: json['photo'],
      isVerified: json['is_verified'] == true || json['is_verified'] == 1,
      competences: (json['competences'] as List<dynamic>? ?? [])
          .map((c) => c['nom'].toString())
          .toList(),
      langues: (json['langues'] as List<dynamic>? ?? [])
          .map((l) => l['nom'].toString())
          .toList(),
    );
  }
}
