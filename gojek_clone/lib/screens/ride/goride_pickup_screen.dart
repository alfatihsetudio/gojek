import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/app_text_field.dart';
import 'goride_destination_screen.dart';

class GoRidePickupScreen extends StatefulWidget {
  const GoRidePickupScreen({super.key});

  @override
  State<GoRidePickupScreen> createState() => _GoRidePickupScreenState();
}

class _GoRidePickupScreenState extends State<GoRidePickupScreen> {
  final _pickupAddressController =
      TextEditingController(text: 'Lokasi saya sekarang');

  // Dummy koordinat (Jakarta) untuk demo
  final double _pickupLat = -6.2;
  final double _pickupLng = 106.8;

  @override
  void dispose() {
    _pickupAddressController.dispose();
    super.dispose();
  }

  void _goToDestination() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GoRideDestinationScreen(
          pickupAddress: _pickupAddressController.text.trim(),
          pickupLat: _pickupLat,
          pickupLng: _pickupLng,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Set lokasi jemput',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Area peta (placeholder)
            Container(
              height: 220,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.center,
              child: const Text(
                'Map placeholder\n(google_maps_flutter nanti)',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Alamat jemput',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            AppTextField(
              controller: _pickupAddressController,
              label: '',
              hint: 'Contoh: rumah, kampus, mall',
            ),
            const Spacer(),
            PrimaryButton(
              label: 'Pilih tujuan',
              onPressed: _goToDestination,
            ),
          ],
        ),
      ),
    );
  }
}
