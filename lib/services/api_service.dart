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

  /// Fil d'activités (mine: false = personnes suivies, true = mes propres activités)
  static Future<List<Map<String, dynamic>>> getActivities(String token, {bool mine = false}) async {
    final path = mine ? '/activities/mine' : '/activities';
    final response = await http.get(
      Uri.parse('$baseUrl$path'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      return (jsonDecode(response.body) as List).cast<Map<String, dynamic>>();
    }
    return [];
  }

  /// Stats de lecture de l'utilisateur connecté (period: 'week' | 'month' | 'year')
  static Future<Map<String, dynamic>> getStats(String token, String period) async {
    final response = await http.get(
      Uri.parse('$baseUrl/stats?period=$period'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return {'books_read': 0, 'pages_read': 0, 'time_spent_minutes': 0, 'current_streak': 0};
  }

  /// Recherche d'utilisateurs par nom
  static Future<List<Map<String, dynamic>>> searchUsers(String token, String query) async {
    final uri = Uri.parse('$baseUrl/users/search').replace(queryParameters: {'q': query});
    final response = await http.get(uri, headers: {'Authorization': 'Bearer $token'});
    if (response.statusCode == 200) {
      return (jsonDecode(response.body) as List).cast<Map<String, dynamic>>();
    }
    return [];
  }

  /// Recommandations personnalisées (filtrage collaboratif)
  static Future<List<Map<String, dynamic>>> getRecommendations(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/books/recommendations'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      return (jsonDecode(response.body) as List).cast<Map<String, dynamic>>();
    }
    return [];
  }

  /// Livres les plus populaires (triés par nombre d'ajouts en étagère)
  static Future<List<Map<String, dynamic>>> getPopularBooks() async {
    final response = await http.get(Uri.parse('$baseUrl/books/popular'));
    if (response.statusCode == 200) {
      return (jsonDecode(response.body) as List).cast<Map<String, dynamic>>();
    }
    return [];
  }

  /// Nombre de fois que ce livre a été ajouté à une étagère (toutes confondues)
  static Future<int> getBookShelfCount(String googleBooksId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/books/$googleBooksId/shelf-count'),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data['count'] as num).toInt();
    }
    return 0;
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
