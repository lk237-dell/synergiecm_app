class Auteur {
  final int id;
  final String nom;
  final String? handle;
  final bool verified;

  Auteur({required this.id, required this.nom, this.handle, this.verified = false});

  factory Auteur.fromJson(Map<String, dynamic> json) => Auteur(
        id: json['id'] ?? 0,
        nom: '${json['prenom'] ?? ''} ${json['nom'] ?? ''}'.trim(),
        handle: json['handle'],
        verified: json['is_verified'] == true || json['is_verified'] == 1,
      );
}

class Projet {
  final int id;
  final String nom;
  final String? pitch;
  final String? description;
  final String? probleme;
  final String? publicCible;
  final String stade;
  final String zoneImpact;
  final String budgetDispo;
  final String temps;
  final String? modeleEco;
  final String videoType;
  final String? videoUrl;
  final String icone;
  final bool protected;
  final int likesCount;
  final int commentsCount;
  final int sharesCount;
  final int score;
  final Auteur? auteur;
  final List<String> secteurs;
  final List<String> competencesRecherchees;
  final List<String> ressources;
  final List<String> ressourcesRecherchees;
  final List<String> apports;
  final List<String> typesPartenariat;

  bool likedByMe;
  bool unlockedByMe;

  Projet({
    required this.id,
    required this.nom,
    this.pitch,
    this.description,
    this.probleme,
    this.publicCible,
    this.stade = 'Idée',
    this.zoneImpact = 'Local',
    this.budgetDispo = 'Aucun',
    this.temps = 'Temps plein',
    this.modeleEco,
    this.videoType = 'galerie',
    this.videoUrl,
    this.icone = '🚀',
    this.protected = true,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.sharesCount = 0,
    this.score = 0,
    this.auteur,
    this.secteurs = const [],
    this.competencesRecherchees = const [],
    this.ressources = const [],
    this.ressourcesRecherchees = const [],
    this.apports = const [],
    this.typesPartenariat = const [],
    this.likedByMe = false,
    this.unlockedByMe = false,
  });

  factory Projet.fromJson(Map<String, dynamic> json) {
    return Projet(
      id: json['id'],
      nom: json['nom'] ?? '',
      pitch: json['pitch'],
      description: json['description'],
      probleme: json['probleme_resolu'],
      publicCible: json['public_cible'],
      stade: json['stade'] ?? 'Idée',
      zoneImpact: json['zone_impact'] ?? 'Local',
      budgetDispo: json['budget_dispo'] ?? 'Aucun',
      temps: json['temps'] ?? 'Temps plein',
      modeleEco: json['modele_economique'],
      videoType: json['video_type'] ?? 'galerie',
      videoUrl: json['video_url'],
      icone: json['icone'] ?? '🚀',
      protected: json['is_protected'] == true || json['is_protected'] == 1,
      likesCount: json['likes_count'] ?? 0,
      commentsCount: json['comments_count'] ?? 0,
      sharesCount: json['shares_count'] ?? 0,
      score: json['score_compatibilite'] ?? 0,
      auteur: json['profil'] != null ? Auteur.fromJson(json['profil']) : null,
      secteurs: (json['secteurs'] as List<dynamic>? ?? []).map((s) => s['nom'].toString()).toList(),
      competencesRecherchees: (json['competences_recherchees'] as List<dynamic>? ?? [])
          .map((c) => c['nom'].toString())
          .toList(),
      ressources: (json['ressources'] as List<dynamic>? ?? []).map((r) => r['nom'].toString()).toList(),
      ressourcesRecherchees: (json['ressources_recherchees'] as List<dynamic>? ?? [])
          .map((r) => r['nom'].toString())
          .toList(),
      apports: (json['apports_recherches'] as List<dynamic>? ?? []).map((a) => a['nom'].toString()).toList(),
      typesPartenariat: (json['partenariats'] as List<dynamic>? ?? [])
          .map((p) => (p['type']?['nom'] ?? '').toString())
          .where((s) => s.isNotEmpty)
          .toList(),
    );
  }
}
