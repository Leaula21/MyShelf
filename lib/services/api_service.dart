import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Android emulator  → 10.0.2.2
  // iOS simulator     → localhost
  // Vrai téléphone    → IP de ton PC sur le réseau local (ex: 192.168.1.XX)
  // Android emulator  → http://10.0.2.2:3000
  // Chrome / Web      → http://localhost:3000
  // Vrai téléphone    → IP de ton PC (ex: http://192.168.1.XX:3000)
  static const String baseUrl = 'http://10.0.2.2:3000';

  // ── BOOKS ──────────────────────────────────────────────────

  /// Recherche dans Google Books via le backend
  static Future<List<Map<String, dynamic>>> searchBooks(String query) async {
    final uri = Uri.parse('$baseUrl/books/search')
        .replace(queryParameters: {'q': query});

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    }

    throw Exception('Erreur recherche (${response.statusCode})');
  }

  /// Détail d'un livre (Google Books + note moyenne depuis la BDD)
  static Future<Map<String, dynamic>> getBookDetail(String googleBooksId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/books/$googleBooksId'),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception('Erreur détail livre (${response.statusCode})');
  }
}
