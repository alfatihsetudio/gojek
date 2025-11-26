import '../models/ride.dart';
import 'api_client.dart';

class RideService {
  RideService._internal();
  static final RideService instance = RideService._internal();

  /// Hitung estimasi perjalanan tanpa benar-benar membuat order.
  ///
  /// Backend endpoint: POST /rides/estimate
  Future<RideEstimate> estimateRide({
    required String pickupAddress,
    required double pickupLat,
    required double pickupLng,
    required String destAddress,
    required double destLat,
    required double destLng,
  }) async {
    final res = await ApiClient.instance.post('/rides/estimate', {
      'pickup_address': pickupAddress,
      'pickup_lat': pickupLat,
      'pickup_lng': pickupLng,
      'dest_address': destAddress,
      'dest_lat': destLat,
      'dest_lng': destLng,
    });

    if (res is Map<String, dynamic>) {
      return RideEstimate.fromJson(res);
    }

    throw Exception('Format response /rides/estimate tidak valid');
  }

  /// Buat order GoRide baru.
  ///
  /// Backend endpoint: POST /rides
  Future<Ride> createRide({
    required String pickupAddress,
    required double pickupLat,
    required double pickupLng,
    required String destAddress,
    required double destLat,
    required double destLng,
    required String paymentMethod,
  }) async {
    final res = await ApiClient.instance.post('/rides', {
      'pickup_address': pickupAddress,
      'pickup_lat': pickupLat,
      'pickup_lng': pickupLng,
      'dest_address': destAddress,
      'dest_lat': destLat,
      'dest_lng': destLng,
      'payment_method': paymentMethod,
    });

    if (res is Map<String, dynamic>) {
      return Ride.fromJson(res);
    }

    throw Exception('Format response /rides tidak valid');
  }

  /// Ambil detail 1 perjalanan berdasarkan ID.
  ///
  /// Backend endpoint: GET /rides/{id}
  Future<Ride> fetchRide(int id) async {
    // DI SINI TADI BUG: '/rides/\$id' -> sekarang '/rides/$id'
    final res = await ApiClient.instance.get('/rides/$id');

    if (res is Map<String, dynamic>) {
      return Ride.fromJson(res);
    }

    throw Exception('Format response /rides/$id tidak valid');
  }

  /// Ambil riwayat perjalanan user yang sedang login.
  ///
  /// Backend endpoint: GET /rides
  Future<List<Ride>> fetchHistory() async {
    final res = await ApiClient.instance.get('/rides');

    if (res is! Map<String, dynamic>) {
      throw Exception('Format response /rides tidak valid');
    }

    final list = res['data'] as List? ?? [];
    return list
        .map(
          (e) => Ride.fromJson(e as Map<String, dynamic>),
        )
        .toList();
  }
}
