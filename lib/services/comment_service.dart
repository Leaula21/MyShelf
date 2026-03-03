import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';
import 'api_service.dart';

class CommentService {
  static Future<Map<String, String>> _authHeaders() async {
    final token = await AuthService.getToken();
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  static Future<List<Map<String, dynamic>>> getComments(int bookId) async {
    final res = await http.get(
      Uri.parse('${ApiService.baseUrl}/comments/book/$bookId'),
    );
    if (res.statusCode == 200) {
      return (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
    }
    throw Exception('Erreur chargement commentaires (${res.statusCode})');
  }

  static Future<void> postComment({
    required int    bookId,
    required int    rating,
    required String content,
  }) async {
    final headers = await _authHeaders();
    final res = await http.post(
      Uri.parse('${ApiService.baseUrl}/comments/book/$bookId'),
      headers: headers,
      body: jsonEncode({'rating': rating, 'content': content}),
    );
    if (res.statusCode != 201) {
      throw Exception('Erreur publication (${res.statusCode})');
    }
  }

  static Future<void> updateComment({
    required String commentId,
    required int    rating,
    required String content,
  }) async {
    final headers = await _authHeaders();
    final res = await http.put(
      Uri.parse('${ApiService.baseUrl}/comments/$commentId'),
      headers: headers,
      body: jsonEncode({'rating': rating, 'content': content}),
    );
    if (res.statusCode != 200) {
      throw Exception('Erreur modification (${res.statusCode})');
    }
  }

  static Future<void> deleteComment(String commentId) async {
    final headers = await _authHeaders();
    await http.delete(
      Uri.parse('${ApiService.baseUrl}/comments/$commentId'),
      headers: headers,
    );
  }
}
