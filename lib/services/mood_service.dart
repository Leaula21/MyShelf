import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';
import 'auth_service.dart';

class MoodService {
  static const List<String> moodNames = [
    'Joyeux', 'Mélancolique', 'Inspiré', 'Détendu', 'Aventurier', 'Concentré', 'Nostalgique', 'Romantique',
  ];

  static Future<Map<String, String>> _authHeaders() async {
    final token = await AuthService.getToken();
    return {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'};
  }

  /// Récupère les votes d'un livre + vote de l'utilisateur courant
  static Future<Map<String, dynamic>> getMood(String googleBooksId) async {
    final headers = await _authHeaders();
    final res = await http.get(
      Uri.parse('${ApiService.baseUrl}/books/$googleBooksId/mood'),
      headers: headers,
    );
    if (res.statusCode == 200) return jsonDecode(res.body);
    return {'dominant_mood': null, 'votes': [], 'user_vote': null, 'total': 0};
  }

  /// Vote pour une humeur (ou change le vote)
  static Future<Map<String, dynamic>> vote(String googleBooksId, String mood) async {
    final headers = await _authHeaders();
    final res = await http.post(
      Uri.parse('${ApiService.baseUrl}/books/$googleBooksId/mood'),
      headers: headers,
      body: jsonEncode({'mood': mood}),
    );
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('Erreur vote humeur');
  }

  /// Livres dont l'humeur dominante correspond au mood demandé
  static Future<List<Map<String, dynamic>>> getBooksByMood(String mood) async {
    final encoded = Uri.encodeComponent(mood);
    final res = await http.get(Uri.parse('${ApiService.baseUrl}/books/by-mood/$encoded'));
    if (res.statusCode == 200) {
      return (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
    }
    return [];
  }
}
