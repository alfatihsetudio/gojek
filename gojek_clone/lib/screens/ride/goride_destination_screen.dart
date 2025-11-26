import 'package:flutter/material.dart';

import '../../config/app_theme.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';
import '../../services/ride_service.dart';
import 'goride_confirm_screen.dart';

class GoRideDestinationScreen extends StatefulWidget {
  final String pickupAddress;
  final double pickupLat;
  final double pickupLng;

  const GoRideDestinationScreen({
    super.key,
    required this.pickupAddress,
    required this.pickupLat,
    required this.pickupLng,
  });

  @override
  State<GoRideDestinationScreen> createState() =>
      _GoRideDestinationScreenState();
}

class _GoRideDestinationScreenState extends State<GoRideDestinationScreen> {
  final _destinationController = TextEditingController();

  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _destinationController.dispose();
    super.dispose();
  }

  Future<void> _calculateEstimate() async {
    final dest = _destinationController.text.trim();

    if (dest.isEmpty) {
      setState(() {
        _error = 'Alamat tujuan wajib diisi.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // Kita panggil API sesuai RideService SEKARANG:
      //   required pickupAddress, pickupLat, pickupLng,
      //   required destAddress, destLat, destLng
      //
      // Karena belum ada geocoding, destLat/destLng kita isi dummy.
      await RideService.instance.estimateRide(
        pickupAddress: widget.pickupAddress,
        pickupLat: widget.pickupLat,
        pickupLng: widget.pickupLng,
        destAddress: dest,
        destLat: widget.pickupLat + 0.01,
        destLng: widget.pickupLng + 0.01,
      );

      if (!mounted) return;

      // Kalau berhasil (status 200 / format OK), lanjut ke konfirmasi
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => GoRideConfirmScreen(
            pickupAddress: widget.pickupAddress,
            destinationAddress: dest,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal hitung estimasi: ${e.toString()}';
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Pilih tujuan',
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
            const Text(
              'Alamat tujuan',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            AppTextField(
              controller: _destinationController,
              label: '',
              hint: 'Contoh: rumah, kantor, kos-kosan',
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Hitung estimasi',
              loading: _loading,
              onPressed: _loading ? null : _calculateEstimate,
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: const TextStyle(
                  color: Colors.red,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
