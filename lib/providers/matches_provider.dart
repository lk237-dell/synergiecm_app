import 'package:flutter/foundation.dart';
import '../models/match_model.dart';
import '../services/api_service.dart';

class MatchesProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<MatchModel> matchs = [];
  Map<int, List<MessageModel>> messagesParMatch = {};
  bool loading = false;

  Future<void> charger() async {
    loading = true;
    notifyListeners();
    try {
      final data = await _api.getMatchs();
      matchs = data.map((j) => MatchModel.fromJson(j)).toList();
    } catch (_) {}
    loading = false;
    notifyListeners();
  }

  Future<void> chargerMessages(int matchId) async {
    final data = await _api.getMessages(matchId);
    messagesParMatch[matchId] = data.map((j) => MessageModel.fromJson(j)).toList();
    notifyListeners();
  }

  Future<void> envoyer(int matchId, String texte) async {
    final data = await _api.envoyerMessage(matchId, texte);
    messagesParMatch.putIfAbsent(matchId, () => []).add(MessageModel.fromJson(data));
    notifyListeners();
  }
}
