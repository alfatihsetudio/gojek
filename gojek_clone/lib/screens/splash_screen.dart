import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../services/auth_service.dart';
import 'auth/login_screen.dart';
import 'home/home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    try {
      // coba load token dari storage
      await AuthService.instance.loadToken();

      // kalau ada token, coba fetch profile user
      if (AuthService.instance.token != null) {
        try {
          await AuthService.instance.fetchProfile();
        } catch (e) {
          // kalau token invalid / server error, biarin aja
          // nanti currentUser akan tetap null, dan kita arahkan ke login
          debugPrint('fetchProfile gagal di splash: $e');
        }
      }
    } catch (e) {
      // kalau sampai sini error, jangan bikin app mati di splash
      debugPrint('Bootstrap auth gagal: $e');
    }

    // kasih sedikit delay biar splash nggak “kedip”
    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    if (AuthService.instance.currentUser != null) {
      // sudah login → ke Home
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      // belum login → ke Login
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(
              Icons.motorcycle,
              color: Colors.white,
              size: 80,
            ),
            SizedBox(height: 16),
            Text(
              'Mini Gojek',
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
