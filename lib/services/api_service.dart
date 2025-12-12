import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' hide Category;
import 'auth_service.dart';

import '../models/user.dart';
import '../models/news.dart';
import '../models/category.dart';
import '../models/comment.dart';

class ApiService {
  final AuthService _authService = AuthService();

  static const String baseUrl = 'http://10.0.2.2:8000/api';

  Future<Map<String, String>> getHeaders() async {
    final token = await _authService.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // --- Autentikasi ---

  Future<Map<String, dynamic>> login(String email, String password) async {
    final url = Uri.parse('$baseUrl/login');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (kDebugMode) print('DEBUG API: LOGIN Status: ${response.statusCode}');

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Login failed');
    }
  }

  Future<Map<String, dynamic>> register(String name, String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password,
      }),
    );

    if (kDebugMode) {
      print('DEBUG API: REGISTER Status: ${response.statusCode}');
    }

    final data = jsonDecode(response.body);

    if (response.statusCode == 201) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Registration failed');
    }
  }

  Future<User> getUser() async {
    final url = Uri.parse('$baseUrl/user');
    if (kDebugMode) print('DEBUG API: Memanggil $url');

    final response = await http.get(
      url,
      headers: await getHeaders(),
    );

    if (kDebugMode) {
      print('DEBUG API: Status Code getUser: ${response.statusCode}');
    }

    if (response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body));
    } else if (response.statusCode == 401) {
      throw Exception('Unauthenticated. Please login again.');
    } else {
      throw Exception('Failed to load user data. Status: ${response.statusCode}');
    }
  }

  Future<void> logout() async {
    final response = await http.post(
      Uri.parse('$baseUrl/logout'),
      headers: await getHeaders(),
    );

    if (response.statusCode != 200 && kDebugMode) {
      print('Server error during logout: ${response.body}');
    }
  }

  // --- Berita & Kategori ---

  Future<List<News>> getNews({int page = 1}) async {
    final url = Uri.parse('$baseUrl/news?page=$page');
    if (kDebugMode) print('DEBUG API: Memanggil $url');

    final response = await http.get(
      url,
      headers: await getHeaders(),
    );

    if (kDebugMode) {
      print('DEBUG API: Status Code getNews: ${response.statusCode}');
    }

    if (response.statusCode == 200) {
      try {
        final data = jsonDecode(response.body);
        // Menggunakan data['data'] untuk paginated response (Laravel Resources)
        return (data['data'] as List).map((n) => News.fromJson(n)).toList();
      } catch (e) {
        if (kDebugMode) {
          print('DEBUG ERROR PARSING getNews: $e. Body: ${response.body.substring(0, response.body.length > 100 ? 100 : response.body.length)}...');
        }
        throw Exception('Failed to parse general news list: $e');
      }
    } else {
      if (kDebugMode) {
        print('DEBUG ERROR API getNews: Status ${response.statusCode}. Body: ${response.body}');
      }
      throw Exception('Failed to load news. Status: ${response.statusCode}');
    }
  }

  Future<List<News>> getLatestNews() async {
    final url = Uri.parse('$baseUrl/news/latest');
    if (kDebugMode) print('DEBUG API: Memanggil $url');

    final response = await http.get(
      url,
      headers: await getHeaders(),
    );

    if (kDebugMode) {
      print('DEBUG API: Status Code getLatestNews: ${response.statusCode}');
    }

    if (response.statusCode == 200) {
      try {
        final data = jsonDecode(response.body);
        // Menggunakan data['data'] untuk collection response (Laravel Resources)
        return (data['data'] as List).map((n) => News.fromJson(n)).toList(); 
      } catch (e) {
        if (kDebugMode) {
          print('DEBUG ERROR PARSING getLatestNews: $e. Body: ${response.body.substring(0, response.body.length > 100 ? 100 : response.body.length)}...');
        }
        throw Exception('Failed to parse latest news: $e');
      }
    } else {
      if (kDebugMode) {
        print('DEBUG ERROR API getLatestNews: Status ${response.statusCode}. Body: ${response.body}');
      }
      throw Exception('Failed to load latest news. Status: ${response.statusCode}');
    }
  }

  Future<List<News>> getPopularNews() async {
    final url = Uri.parse('$baseUrl/news/popular');
    if (kDebugMode) print('DEBUG API: Memanggil $url');

    final response = await http.get(
      url,
      headers: await getHeaders(),
    );

    if (kDebugMode) {
      print('DEBUG API: Status Code getPopularNews: ${response.statusCode}');
    }

    if (response.statusCode == 200) {
      try {
        final data = jsonDecode(response.body);
        // Menggunakan data['data'] untuk collection response (Laravel Resources)
        return (data['data'] as List).map((n) => News.fromJson(n)).toList();
      } catch (e) {
        if (kDebugMode) {
          print('DEBUG ERROR PARSING getPopularNews: $e. Body: ${response.body.substring(0, response.body.length > 100 ? 100 : response.body.length)}...');
        }
        throw Exception('Failed to parse popular news: $e');
      }
    } else {
      if (kDebugMode) {
        print('DEBUG ERROR API getPopularNews: Status ${response.statusCode}. Body: ${response.body}');
      }
      throw Exception('Failed to load popular news. Status: ${response.statusCode}');
    }
  }

  Future<List<Category>> getCategories() async {
    final url = Uri.parse('$baseUrl/categories');
    if (kDebugMode) print('DEBUG API: Memanggil $url');

    final response = await http.get(
      url,
      headers: await getHeaders(),
    );

    if (kDebugMode) {
      print('DEBUG API: Status Code getCategories: ${response.statusCode}');
    }

    if (response.statusCode == 200) {
      try {
        final data = jsonDecode(response.body);
        // 🔥 KOREKSI FINAL: Menggunakan 'data as List' karena server tidak membungkusnya dalam {"data":...}
        return (data as List).map((c) => Category.fromJson(c)).toList(); 
      } catch (e) {
        if (kDebugMode) {
          print('DEBUG ERROR PARSING getCategories: $e. Body: ${response.body.substring(0, response.body.length > 100 ? 100 : response.body.length)}...');
        }
        throw Exception('Failed to parse categories: $e');
      }
    } else {
      if (kDebugMode) {
        print('DEBUG ERROR API getCategories: Status ${response.statusCode}. Body: ${response.body}');
      }
      throw Exception('Failed to load categories. Status: ${response.statusCode}');
    }
  }
  
  // --- Detail, CRUD & Komentar ---

  Future<News> getNewsDetail(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/news/$id'),
      headers: await getHeaders(),
    );

    if (response.statusCode == 200) {
      return News.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load news detail');
    }
  }

  Future<News> createNews(String title, String content, int categoryId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/news'),
      headers: await getHeaders(),
      body: jsonEncode({
        'title': title,
        'content': content,
        'category_id': categoryId,
      }),
    );

    if (response.statusCode == 201) {
      return News.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create news');
    }
  }

  Future<void> deleteNews(int newsId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/news/$newsId'),
      headers: await getHeaders(),
    );

    if (response.statusCode != 204 && response.statusCode != 200) {
      throw Exception('Failed to delete news');
    }
  }

  Future<Comment> addComment(int newsId, String content) async {
    final response = await http.post(
      Uri.parse('$baseUrl/news/$newsId/comments'),
      headers: await getHeaders(),
      body: jsonEncode({'content': content}),
    );

    if (response.statusCode == 201) {
      return Comment.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to add comment');
    }
  }

  Future<void> deleteComment(int commentId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/comments/$commentId'),
      headers: await getHeaders(),
    );

    if (response.statusCode != 204 && response.statusCode != 200) {
      throw Exception('Failed to delete comment');
    }
  }
}