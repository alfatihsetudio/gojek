import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/service.dart';
import 'auth_service.dart';

class ServiceService {
  ServiceService._internal();
  static final ServiceService instance = ServiceService._internal();

  Future<List<Service>> fetchServices() async {
    final token = AuthService.instance.token;
    if (token == null) {
      throw Exception('Tidak ada token. Silakan login ulang.');
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}/services');

    final res = await http
        .get(
          uri,
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(ApiConfig.timeout);

    print('SERVICES STATUS: ${res.statusCode}');
    print('SERVICES BODY  : ${res.body}');

    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body);

      // kasus 1: backend kirim langsung array: [...]
      if (decoded is List) {
        return decoded
            .map<Service>(
              (e) => Service.fromJson(e as Map<String, dynamic>),
            )
            .toList();
      }

      // kasus 2: backend bungkus: { "data": [ ... ] }
      if (decoded is Map<String, dynamic> && decoded['data'] is List) {
        final list = decoded['data'] as List;
        return list
            .map<Service>(
              (e) => Service.fromJson(e as Map<String, dynamic>),
            )
            .toList();
      }

      throw Exception('Format response /services tidak dikenali.');
    }

    if (res.statusCode == 401) {
      throw Exception('Token tidak valid. Silakan login ulang.');
    }

    throw Exception('Gagal memuat layanan. Kode: ${res.statusCode}');
  }
}
