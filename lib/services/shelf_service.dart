import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';
import 'api_service.dart';

class ShelfService {
  static Future<Map<String, String>> _authHeaders() async {
    final token = await AuthService.getToken();
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  static Future<List<Map<String, dynamic>>> getShelves() async {
    final headers = await _authHeaders();
    final res = await http.get(
      Uri.parse('${ApiService.baseUrl}/shelves'),
      headers: headers,
    );
    if (res.statusCode == 200) {
      return (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
    }
    throw Exception('Erreur chargement étagères (${res.statusCode})');
  }

  static Future<List<Map<String, dynamic>>> getShelfBooks(int shelfId) async {
    final headers = await _authHeaders();
    final res = await http.get(
      Uri.parse('${ApiService.baseUrl}/shelves/$shelfId/books'),
      headers: headers,
    );
    if (res.statusCode == 200) {
      return (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
    }
    throw Exception('Erreur livres étagère (${res.statusCode})');
  }

  static Future<Map<String, dynamic>> createShelf(String name) async {
    final headers = await _authHeaders();
    final res = await http.post(
      Uri.parse('${ApiService.baseUrl}/shelves'),
      headers: headers,
      body: jsonEncode({'name': name}),
    );
    if (res.statusCode == 201) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    throw Exception('Erreur création étagère (${res.statusCode})');
  }

  /// Sauvegarde le livre en BDD si besoin et retourne son ID interne
  static Future<int> saveBook(Map<String, dynamic> book) async {
    final headers = await _authHeaders();
    final res = await http.post(
      Uri.parse('${ApiService.baseUrl}/books'),
      headers: headers,
      body: jsonEncode({
        'google_books_id': book['google_books_id'],
        'title':           book['title'],
        'author_name':     book['author'] ?? '',
        'description':     book['description'] ?? '',
        'cover_image_url': book['cover_image_url'],
        'published_year':  book['year'] != null && book['year'].toString().isNotEmpty
            ? int.tryParse(book['year'].toString())
            : null,
      }),
    );
    if (res.statusCode == 200 || res.statusCode == 201) {
      return jsonDecode(res.body)['id'] as int;
    }
    throw Exception('Erreur sauvegarde livre (${res.statusCode})');
  }

  static Future<void> addBookToShelf(int shelfId, int bookId, String status) async {
    final headers = await _authHeaders();
    final res = await http.post(
      Uri.parse('${ApiService.baseUrl}/shelves/$shelfId/books'),
      headers: headers,
      body: jsonEncode({'book_id': bookId, 'status': status}),
    );
    // 409 = déjà dans l'étagère, on considère ça comme un succès
    if (res.statusCode != 201 && res.statusCode != 409) {
      throw Exception('Erreur ajout livre (${res.statusCode})');
    }
  }

  static Future<void> removeBookFromShelf(int shelfId, int bookId) async {
    final headers = await _authHeaders();
    await http.delete(
      Uri.parse('${ApiService.baseUrl}/shelves/$shelfId/books/$bookId'),
      headers: headers,
    );
  }

  static Future<void> deleteShelf(int shelfId) async {
    final headers = await _authHeaders();
    final res = await http.delete(
      Uri.parse('${ApiService.baseUrl}/shelves/$shelfId'),
      headers: headers,
    );
    if (res.statusCode != 200) throw Exception('Impossible de supprimer cette étagère');
  }

  static Future<void> moveBook({
    required int fromShelfId,
    required int toShelfId,
    required int bookId,
    required String status,
  }) async {
    await removeBookFromShelf(fromShelfId, bookId);
    await addBookToShelf(toShelfId, bookId, status);
  }
}
