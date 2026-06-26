import 'package:flutter/material.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/service_locator.dart';
import '../../auth/services/auth_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    // Kasih efek nunggu 2 detik biar logo lu sempet keliatan elegan
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    final authService = getIt<AuthService>();
    final isLoggedIn = await authService.checkLoginStatus();

    if (isLoggedIn) {
      if (authService.currentUser?['role'] == 'admin') {
        Navigator.pushReplacementNamed(context, AppRoutes.adminDashboard);
      } else {
        Navigator.pushReplacementNamed(context, AppRoutes.userDashboard);
      }
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.welcome);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, 
      body: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            const Spacer(), // Dorong elemen ke tengah layar
            
            // Logo Aplikasi
            Image.asset(
              'assets/logo.jpeg',
              height: 120,
              errorBuilder: (context, error, stackTrace) => const Icon(Icons.water_drop, size: 120, color: Colors.blue),
            ),
            const SizedBox(height: 20),
            
            // Nama Aplikasi
            const Text(
              'WaterCharger',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: Color(0xFF1D4ED8),
                letterSpacing: 1.5,
              ),
            ),
            
            const Spacer(), // Dorong loading ke bagian bawah layar
            
            // Animasi Loading
            const CircularProgressIndicator(color: Color(0xFF1D4ED8)),
            const SizedBox(height: 24),
            
            // Footer Kampus
            const Text(
              'Politeknik Negeri Bali',
              style: TextStyle(
                fontSize: 13, 
                fontWeight: FontWeight.w500,
                color: Colors.grey,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 40), // Jarak aman dari ujung bawah HP
          ],
        ),
      ),
    );
  }
}