import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/gestures.dart';
import 'core/routes/app_routes.dart'; 
import 'core/service_locator.dart'; 

void main() async {
  // Pastikan binding inisialisasi duluan sebelum setting sistem
  WidgetsFlutterBinding.ensureInitialized();
  
  // OPTIMASI 1: Kunci orientasi ke Portrait biar HP kentang ngga frame-drop saat HP diputar
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // OPTIMASI 2: Aktifkan resampling touch event biar scroll layar jauh lebih mulus di HP low-end
  GestureBinding.instance.resamplingEnabled = true;

  // OPTIMASI 3: Atur warna system bar biar transparan dan ngga berat di proses rendering
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  setupServiceLocator(); 
  
  runApp(const WaterChargerApp());
}

class WaterChargerApp extends StatelessWidget {
  const WaterChargerApp({super.key});

  @override
  Widget build(BuildContext context) {
    // OPTIMASI 4: Pre-cache gambar berat pas aplikasi baru mulai biar ngga nge-lag/blank putih pas pindah halaman
    precacheImage(const AssetImage('assets/logo.jpeg'), context);
    precacheImage(const AssetImage('assets/cover.jpeg'), context);
    precacheImage(const AssetImage('assets/qris.jpeg'), context);

    return MaterialApp(
      title: 'WaterCharger App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2563EB)),
        useMaterial3: true,
        // OPTIMASI 5: Hilangkan efek transisi Zoom bawaan Android yang berat, ganti dengan Fade yang sangat ringan
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
            TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
          },
        ),
      ),
      initialRoute: AppRoutes.splash, 
      onGenerateRoute: AppRoutes.generateRoute, 
    );
  }
}