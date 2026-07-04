import 'package:flutter/foundation.dart';
import '../models/projet.dart';
import '../services/api_service.dart';

class FeedProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<Projet> projets = [];
  bool loading = false;

  Future<void> charger({String? secteur, String? q}) async {
    loading = true;
    notifyListeners();
    try {
      final data = await _api.getProjets(secteur: secteur, q: q);
      projets = data.map((j) => Projet.fromJson(j)).toList();
    } catch (_) {
      // conserver la liste précédente en cas d'erreur réseau
    }
    loading = false;
    notifyListeners();
  }

  Future<void> toggleLike(Projet projet) async {
    // mise à jour optimiste pour une UX fluide façon TikTok
    projet.likedByMe = !projet.likedByMe;
    notifyListeners();
    try {
      await _api.toggleLike(projet.id);
    } catch (_) {
      projet.likedByMe = !projet.likedByMe; // rollback si échec
      notifyListeners();
    }
  }
}
