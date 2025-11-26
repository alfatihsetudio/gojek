import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';

/// Model kecil buat menyimpan sesi user + token.
class StoredSession {
  final User user;
  final String token;

  StoredSession({
    required this.user,
    required this.token,
  });
}

class SessionService {
  SessionService._internal();
  static final SessionService instance = SessionService._internal();

  static const _keyUser = 'session_user';
  static const _keyToken = 'session_token';

  /// Simpan user + token ke SharedPreferences
  Future<void> saveUser(User user, String token) async {
    final prefs = await SharedPreferences.getInstance();

    final userJson = jsonEncode(user.toJson());

    await prefs.setString(_keyUser, userJson);
    await prefs.setString(_keyToken, token);
  }

  /// Ambil sesi dari SharedPreferences.
  /// Return null kalau belum login / data rusak.
  Future<StoredSession?> loadSession() async {
    final prefs = await SharedPreferences.getInstance();

    final userJson = prefs.getString(_keyUser);
    final token = prefs.getString(_keyToken);

    if (userJson == null || token == null) {
      return null;
    }

    try {
      final map = jsonDecode(userJson) as Map<String, dynamic>;
      final user = User.fromJson(map);
      return StoredSession(user: user, token: token);
    } catch (e) {
      // Kalau gagal decode, bersihin saja
      await clear();
      return null;
    }
  }

  /// Hapus session (logout).
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUser);
    await prefs.remove(_keyToken);
  }
}
