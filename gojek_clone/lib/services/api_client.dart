import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiClient {
  ApiClient._internal();
  static final ApiClient instance = ApiClient._internal();

  String? _token;

  void setToken(String? token) {
    _token = token;
  }

  Map<String, String> _headers() {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (_token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Uri _uri(String path) {
    return Uri.parse('\${ApiConfig.baseUrl}$path');
  }

  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body) async {
    final res = await http.post(
      _uri(path),
      headers: _headers(),
      body: json.encode(body),
    );

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return json.decode(res.body) as Map<String, dynamic>;
    } else {
      throw Exception('API error: \${res.statusCode} - \${res.body}');
    }
  }

  Future<dynamic> get(String path) async {
    final res = await http.get(
      _uri(path),
      headers: _headers(),
    );

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return json.decode(res.body) as Map<String, dynamic>;
    } else {
      throw Exception('API error: \${res.statusCode} - \${res.body}');
    }
  }
}
