import 'projet.dart';

class MessageModel {
  final int id;
  final int expediteurId;
  final String texte;
  final String heure;

  MessageModel({required this.id, required this.expediteurId, required this.texte, required this.heure});

  factory MessageModel.fromJson(Map<String, dynamic> json) => MessageModel(
        id: json['id'],
        expediteurId: json['expediteur_id'],
        texte: json['texte'] ?? '',
        heure: json['created_at']?.toString().substring(11, 16) ?? '',
      );
}

class MatchModel {
  final int id;
  final Projet? projet;
  final String statut; // pending | paye | actif | clos
  final String canal;

  MatchModel({required this.id, this.projet, required this.statut, required this.canal});

  factory MatchModel.fromJson(Map<String, dynamic> json) => MatchModel(
        id: json['id'],
        projet: json['projet'] != null ? Projet.fromJson(json['projet']) : null,
        statut: json['statut'] ?? 'pending',
        canal: json['canal'] ?? 'in_app',
      );
}
