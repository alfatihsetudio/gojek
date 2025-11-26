import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/user.dart';
import 'session_service.dart';

class AuthService {
  AuthService._internal();
  static final AuthService instance = AuthService._internal();

  User? currentUser;
  String? token;

  /// Header standar JSON tanpa auth
  Map<String, String> _jsonHeaders() => const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  /// Header dengan Authorization bearer token
  Map<String, String> _authHeaders() => {
        ..._jsonHeaders(),
        if (token != null) 'Authorization': 'Bearer $token',
      };

  // ================== REGISTER ==================

  Future<User> register({
    required String name,
    required String phoneOrEmail,
    required String password,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/auth/register');

    // Tentukan field: phone atau email
    final Map<String, dynamic> body = {
      'name': name,
      'password': password,
    };

    if (phoneOrEmail.contains('@')) {
      body['email'] = phoneOrEmail;
    } else {
      body['phone'] = phoneOrEmail;
    }

    final res = await http
        .post(
          uri,
          headers: _jsonHeaders(),
          body: jsonEncode(body),
        )
        .timeout(ApiConfig.timeout);

    // Debug di console
    print('REGISTER STATUS: ${res.statusCode}');
    print('REGISTER BODY  : ${res.body}');

    if (res.statusCode == 201) {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final userJson = data['user'] as Map<String, dynamic>;
      final newToken = data['token'] as String;

      final user = User.fromJson(userJson);

      // simpan ke memori & storage
      currentUser = user;
      token = newToken;
      await SessionService.instance.saveUser(user, newToken);

      return user;
    }

    // Coba baca pesan error dari Laravel (422, 400, dll)
    try {
      final data = jsonDecode(res.body);
      if (data is Map<String, dynamic> && data['message'] is String) {
        throw Exception(data['message']);
      }
    } catch (_) {
      // kalau parsing gagal, abaikan, pakai generic error
    }

    throw Exception('Gagal register. Kode: ${res.statusCode}');
  }

  // ================== LOGIN ==================

  Future<User> login({
    required String phoneOrEmail,
    required String password,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/auth/login');

    final Map<String, dynamic> body = {
      'password': password,
    };

    if (phoneOrEmail.contains('@')) {
      body['email'] = phoneOrEmail;
    } else {
      body['phone'] = phoneOrEmail;
    }

    final res = await http
        .post(
          uri,
          headers: _jsonHeaders(),
          body: jsonEncode(body),
        )
        .timeout(ApiConfig.timeout);

    print('LOGIN STATUS: ${res.statusCode}');
    print('LOGIN BODY  : ${res.body}');

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final userJson = data['user'] as Map<String, dynamic>;
      final newToken = data['token'] as String;

      final user = User.fromJson(userJson);

      currentUser = user;
      token = newToken;
      await SessionService.instance.saveUser(user, newToken);

      return user;
    }

    try {
      final data = jsonDecode(res.body);
      if (data is Map<String, dynamic> && data['message'] is String) {
        throw Exception(data['message']);
      }
    } catch (_) {}

    throw Exception('Gagal login. Kode: ${res.statusCode}');
  }

  // ================== SESSION HELPERS ==================

  /// Dipanggil di SplashScreen: ambil user + token dari storage
  Future<void> loadToken() async {
    final session = await SessionService.instance.loadSession();
    if (session != null) {
      currentUser = session.user;
      token = session.token;
    } else {
      currentUser = null;
      token = null;
    }
  }

  /// Ambil profil terbaru dari /me (kalau token masih valid)
  Future<void> fetchProfile() async {
    if (token == null) return;

    final uri = Uri.parse('${ApiConfig.baseUrl}/me');

    final res = await http
        .get(
          uri,
          headers: _authHeaders(),
        )
        .timeout(ApiConfig.timeout);

    print('ME STATUS: ${res.statusCode}');
    print('ME BODY  : ${res.body}');

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final user = User.fromJson(data);
      currentUser = user;
      await SessionService.instance.saveUser(user, token!);
    } else if (res.statusCode == 401) {
      // token invalid → paksa logout
      await logout();
    }
  }

  Future<void> logout() async {
    currentUser = null;
    token = null;
    await SessionService.instance.clear();
  }
}
