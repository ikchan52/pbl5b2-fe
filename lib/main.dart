import 'package:flutter/material.dart';
import 'core/routes/app_routes.dart'; 
import 'core/service_locator.dart'; // Import service locator lu

void main() {
  // Jalankan fungsi pendaftaran service sebelum aplikasi dirender
  WidgetsFlutterBinding.ensureInitialized();
  setupServiceLocator(); 
  
  runApp(const WaterChargerApp());
}

class WaterChargerApp extends StatelessWidget {
  const WaterChargerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WaterCharger App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2563EB)),
        useMaterial3: true,
      ),
      // --- UPGRADE: SEKARANG PINTU MASUKNYA LEWAT SPLASH DULU ---
      initialRoute: AppRoutes.splash, 
      onGenerateRoute: AppRoutes.generateRoute, 
    );
  }
}