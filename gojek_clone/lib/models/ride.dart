enum RideStatus {
  searchingDriver,
  driverOnTheWay,
  onTrip,
  completed,
  cancelled;

  static RideStatus fromString(String status) {
    switch (status) {
      case 'SEARCHING_DRIVER':
        return RideStatus.searchingDriver;
      case 'DRIVER_ON_THE_WAY':
        return RideStatus.driverOnTheWay;
      case 'ON_TRIP':
        return RideStatus.onTrip;
      case 'COMPLETED':
        return RideStatus.completed;
      case 'CANCELLED':
      default:
        return RideStatus.cancelled;
    }
  }

  String get label {
    switch (this) {
      case RideStatus.searchingDriver:
        return 'Mencari driver';
      case RideStatus.driverOnTheWay:
        return 'Driver menuju lokasi jemput';
      case RideStatus.onTrip:
        return 'Perjalanan berlangsung';
      case RideStatus.completed:
        return 'Perjalanan selesai';
      case RideStatus.cancelled:
        return 'Dibatalkan';
    }
  }
}

class RideEstimate {
  final double distanceKm;
  final int durationMinutes;
  final int estimatedPrice;

  RideEstimate({
    required this.distanceKm,
    required this.durationMinutes,
    required this.estimatedPrice,
  });

  factory RideEstimate.fromJson(Map<String, dynamic> json) {
    return RideEstimate(
      distanceKm: (json['distance_km'] as num).toDouble(),
      durationMinutes: json['duration_min'] as int,
      estimatedPrice: json['estimated_price'] as int,
    );
  }
}

class Ride {
  final int id;
  final RideStatus status;
  final String pickupAddress;
  final String destAddress;
  final int price;
  final double distanceKm;
  final int durationMinutes;

  Ride({
    required this.id,
    required this.status,
    required this.pickupAddress,
    required this.destAddress,
    required this.price,
    required this.distanceKm,
    required this.durationMinutes,
  });

  factory Ride.fromJson(Map<String, dynamic> json) {
    return Ride(
      id: json['id'] as int,
      status: RideStatus.fromString(json['status'] ?? 'CANCELLED'),
      pickupAddress: json['pickup_address'] ?? '',
      destAddress: json['dest_address'] ?? '',
      price: json['price'] as int? ?? 0,
      distanceKm: (json['distance_km'] as num?)?.toDouble() ?? 0,
      durationMinutes: json['duration_min'] as int? ?? 0,
    );
  }
}
