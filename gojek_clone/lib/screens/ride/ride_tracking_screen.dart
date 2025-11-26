import 'dart:async';

import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../models/ride.dart';
import '../../services/ride_service.dart';
import 'ride_summary_screen.dart';

class RideTrackingScreen extends StatefulWidget {
  final int rideId;

  const RideTrackingScreen({super.key, required this.rideId});

  @override
  State<RideTrackingScreen> createState() => _RideTrackingScreenState();
}

class _RideTrackingScreenState extends State<RideTrackingScreen> {
  Ride? _ride;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _loadRide();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _loadRide());
  }

  Future<void> _loadRide() async {
    try {
      final ride = await RideService.instance.fetchRide(widget.rideId);
      setState(() {
        _ride = ride;
      });

      if (ride.status == RideStatus.completed || ride.status == RideStatus.cancelled) {
        _timer?.cancel();
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => RideSummaryScreen(ride: ride),
          ),
        );
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ride = _ride;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Perjalanan'),
      ),
      body: ride == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  height: 220,
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                  'Map placeholder\n(status perjalanan)',
                  textAlign: TextAlign.center,
                ),

                ),
                ListTile(
                  title: Text(ride.pickupAddress),
                  subtitle: const Text('Jemput'),
                  leading: const Icon(Icons.location_pin),
                ),
                ListTile(
                  title: Text(ride.destAddress),
                  subtitle: const Text('Tujuan'),
                  leading: const Icon(Icons.flag),
                ),
                const SizedBox(height: 16),
                Text(
                  ride.status.label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryDark,
                  ),
                ),
              ],
            ),
    );
  }
}
