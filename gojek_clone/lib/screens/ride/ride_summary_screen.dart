import 'package:flutter/material.dart';
import '../../models/ride.dart';
import '../../widgets/primary_button.dart';
import '../home/home_screen.dart';

class RideSummaryScreen extends StatelessWidget {
  final Ride ride;

  const RideSummaryScreen({super.key, required this.ride});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ringkasan perjalanan'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Jemput: \${ride.pickupAddress}'),
            const SizedBox(height: 4),
            Text('Tujuan: \${ride.destAddress}'),
            const SizedBox(height: 8),
            Text('Jarak: \${ride.distanceKm.toStringAsFixed(1)} km'),
            Text('Durasi: \${ride.durationMinutes} menit'),
            Text('Harga: Rp \${ride.price}'),
            const Spacer(),
            PrimaryButton(
              label: 'Kembali ke beranda',
              onPressed: () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const HomeScreen()),
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
