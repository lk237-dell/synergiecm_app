import 'package:flutter/foundation.dart';
import '../models/profil.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  Profil? profil;
  bool isVisitor = false;
  bool loading = false;
  String? error;

  bool get isLoggedIn => profil != null && !isVisitor;

  Future<bool> login(String email, String password) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final data = await _api.login(email, password);
      if (data['token'] != null) {
        profil = Profil.fromJson(data['profil']);
        isVisitor = false;
        loading = false;
        notifyListeners();
        return true;
      }
      error = data['message'] ?? 'Erreur de connexion';
    } catch (e) {
      error = 'Erreur réseau : $e';
    }
    loading = false;
    notifyListeners();
    return false;
  }

  Future<bool> register(Map<String, dynamic> form) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final data = await _api.register(form);
      if (data['token'] != null) {
        profil = Profil.fromJson(data['profil']);
        isVisitor = false;
        loading = false;
        notifyListeners();
        return true;
      }
      error = (data['errors'] ?? data['message'] ?? 'Erreur inscription').toString();
    } catch (e) {
      error = 'Erreur réseau : $e';
    }
    loading = false;
    notifyListeners();
    return false;
  }

  void continuerCommeVisiteur() {
    profil = Profil.visiteur();
    isVisitor = true;
    notifyListeners();
  }

  Future<void> logout() async {
    if (!isVisitor) await _api.logout();
    profil = null;
    isVisitor = false;
    notifyListeners();
  }
}
