import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Centralise tous les appels vers l'API Laravel.
/// ⚠️ Remplacez baseUrl :
///   - Émulateur Android : http://10.0.2.2:8000/api
///   - iOS Simulator / Web : http://localhost:8000/api
///   - Appareil physique : http://VOTRE_IP_LOCALE:8000/api
class ApiService {
  static const String baseUrl = "http://127.0.0.1:8000/api";
  final _storage = const FlutterSecureStorage();

  Future<String?> get _token async => _storage.read(key: 'token');

  Future<Map<String, String>> _headers({bool auth = true}) async {
    final headers = {'Accept': 'application/json', 'Content-Type': 'application/json'};
    if (auth) {
      final token = await _token;
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // ── AUTH ──────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await http.post(Uri.parse('$baseUrl/auth/login'),
        headers: await _headers(auth: false),
        body: jsonEncode({'email': email, 'password': password}));
    final data = jsonDecode(res.body);
    if (res.statusCode == 200) {
      await _storage.write(key: 'token', value: data['token']);
    }
    return data;
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> form) async {
    final res = await http.post(Uri.parse('$baseUrl/auth/register'),
        headers: await _headers(auth: false), body: jsonEncode(form));
    final data = jsonDecode(res.body);
    if (res.statusCode == 201) {
      await _storage.write(key: 'token', value: data['token']);
    }
    return data;
  }

  Future<void> logout() async {
    await http.post(Uri.parse('$baseUrl/auth/logout'), headers: await _headers());
    await _storage.delete(key: 'token');
  }

  Future<Map<String, dynamic>> me() async {
    final res = await http.get(Uri.parse('$baseUrl/auth/me'), headers: await _headers());
    return jsonDecode(res.body);
  }

  // ── PROJETS (feed) ───────────────────────────────────────────────────
  Future<List<dynamic>> getProjets({String? secteur, String? q}) async {
    final params = <String, String>{};
    if (secteur != null) params['secteur'] = secteur;
    if (q != null) params['q'] = q;
    final uri = Uri.parse('$baseUrl/projets').replace(queryParameters: params);
    final res = await http.get(uri, headers: await _headers(auth: false));
    final data = jsonDecode(res.body);
    return data['data'] ?? [];
  }

  Future<Map<String, dynamic>> getProjet(int id) async {
    final res = await http.get(Uri.parse('$baseUrl/projets/$id'), headers: await _headers(auth: false));
    return jsonDecode(res.body);
  }

  Future<Map<String, dynamic>> toggleLike(int projetId) async {
    final res = await http.post(Uri.parse('$baseUrl/projets/$projetId/like'), headers: await _headers());
    return jsonDecode(res.body);
  }

  Future<List<dynamic>> getCommentaires(int projetId) async {
    final res = await http.get(Uri.parse('$baseUrl/projets/$projetId/commentaires'), headers: await _headers(auth: false));
    return jsonDecode(res.body);
  }

  Future<Map<String, dynamic>> ajouterCommentaire(int projetId, String texte) async {
    final res = await http.post(Uri.parse('$baseUrl/projets/$projetId/commentaires'),
        headers: await _headers(), body: jsonEncode({'texte': texte}));
    return jsonDecode(res.body);
  }

  Future<void> partager(int projetId, String canal) async {
    await http.post(Uri.parse('$baseUrl/projets/$projetId/partage'),
        headers: await _headers(), body: jsonEncode({'canal': canal}));
  }

  Future<Map<String, dynamic>> publierProjet(Map<String, dynamic> data) async {
    final res = await http.post(Uri.parse('$baseUrl/projets'), headers: await _headers(), body: jsonEncode(data));
    return jsonDecode(res.body);
  }

  // ── PAIEMENTS (MTN MoMo / Orange Money) ──────────────────────────────
  Future<Map<String, dynamic>> payerUnlock(int projetId, String operateur, String numero) async {
    final res = await http.post(Uri.parse('$baseUrl/paiements/unlock'),
        headers: await _headers(),
        body: jsonEncode({'projet_id': projetId, 'operateur': operateur, 'numero_telephone': numero}));
    return jsonDecode(res.body);
  }

  Future<Map<String, dynamic>> payerCommunication(int projetId, String operateur, String numero) async {
    final res = await http.post(Uri.parse('$baseUrl/paiements/communicate'),
        headers: await _headers(),
        body: jsonEncode({'projet_id': projetId, 'operateur': operateur, 'numero_telephone': numero}));
    return jsonDecode(res.body);
  }

  Future<String> statutPaiement(int paiementId) async {
    final res = await http.get(Uri.parse('$baseUrl/paiements/$paiementId/statut'), headers: await _headers());
    return jsonDecode(res.body)['statut'];
  }

  // ── MATCHS / MESSAGERIE ───────────────────────────────────────────────
  Future<List<dynamic>> getMatchs() async {
    final res = await http.get(Uri.parse('$baseUrl/matchs'), headers: await _headers());
    return jsonDecode(res.body);
  }

  Future<List<dynamic>> getMessages(int matchId) async {
    final res = await http.get(Uri.parse('$baseUrl/matchs/$matchId/messages'), headers: await _headers());
    return jsonDecode(res.body);
  }

  Future<Map<String, dynamic>> envoyerMessage(int matchId, String texte) async {
    final res = await http.post(Uri.parse('$baseUrl/matchs/$matchId/messages'),
        headers: await _headers(), body: jsonEncode({'texte': texte}));
    return jsonDecode(res.body);
  }
}
