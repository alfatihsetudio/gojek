import 'package:flutter/material.dart';

import '../../config/app_theme.dart';

class GoRideSearchingScreen extends StatefulWidget {
  const GoRideSearchingScreen({super.key});

  @override
  State<GoRideSearchingScreen> createState() =>
      _GoRideSearchingScreenState();
}

class _GoRideSearchingScreenState extends State<GoRideSearchingScreen> {
  @override
  void initState() {
    super.initState();

    // Demo saja: setelah 3 detik, kembali ke halaman sebelumnya.
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              'Mencari driver terdekat...',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
