import 'package:flutter/material.dart';
// Import AppRoutes biar navigasinya sinkron sama routing pusat
import '../../../core/routes/app_routes.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Gradient background: bg-gradient-to-br from-blue-50 to-white
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFEFF6FF), // blue-50
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildNavbar(context),
                const SizedBox(height: 24),
                _buildHero(context),
                const SizedBox(height: 48),
                _buildCaraKerja(),
                const SizedBox(height: 48),
                _buildKeunggulan(),
                const SizedBox(height: 48),
                // Footer (sesuai kode blade yang dikosongkan)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    '',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- NAVBAR ---
  Widget _buildNavbar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Image.asset(
                'assets/logo.jpeg',
                width: 32,
                height: 32,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => 
                    const Icon(Icons.water_drop, color: Colors.blue),
              ),
              const SizedBox(width: 8),
              const Text(
                'WaterCharger',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                  color: Color(0xFF1F2937), // gray-800
                ),
              ),
            ],
          ),
          // Tombol Login / Daftar pojok kanan atas
          ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.login);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB), // blue-600
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 2,
            ),
            child: const Text(
              'Login / Daftar →',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  // --- HERO SECTION ---
  Widget _buildHero(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFDBEAFE), // blue-100
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'Ramah Lingkungan & Praktis',
              style: TextStyle(
                color: Color(0xFF2563EB), // blue-600
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Isi Ulang Air Minum\nLebih Mudah & Digital',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              height: 1.2,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Solusi praktis isi ulang air minum dengan pembayaran QRIS. Kurangi sampah plastik, hemat waktu, dan ramah lingkungan.',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF4B5563), // gray-600
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          
          // Tombol Mulai Sekarang (Mengarahkan ke Login)
          ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.login);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB), // blue-600
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 2,
            ),
            child: const Text(
              'Mulai Sekarang →',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(height: 40),
          
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 450),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Image.asset(
                    'assets/cover.jpeg',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.blue.shade100,
                      child: const Icon(Icons.image, size: 100, color: Colors.blue),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- CARA KERJA SECTION ---
  Widget _buildCaraKerja() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        children: [
          _buildInfoCard(
            number: '1',
            imagePath: 'assets/ikonambil.png',
            title: 'Pilih Volume',
            subtitle: 'Pilih 600ml, 1L, atau custom.',
          ),
          const SizedBox(height: 16),
          _buildInfoCard(
            number: '2',
            imagePath: 'assets/qris.jpeg',
            title: 'Bayar QRIS',
            subtitle: 'Scan QR dengan e-wallet favorit.',
          ),
          const SizedBox(height: 16),
          _buildInfoCard(
            number: '3',
            imagePath: 'assets/ikonpilihair.png',
            title: 'Ambil Air',
            subtitle: 'Masukkan kode dan ambil air.',
          ),
        ],
      ),
    );
  }

  // --- KEUNGGULAN SECTION ---
  Widget _buildKeunggulan() {
    return Container(
      color: const Color(0xFFF9FAFB), // gray-50
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFDCFCE7), // green-100
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'Kenapa WaterCharger?',
              style: TextStyle(
                color: Color(0xFF16A34A), // green-600
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Lebih dari Sekadar Isi Ulang',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          
          _buildInfoCard(
            number: '1',
            emoji: '🌱',
            title: 'Ramah Lingkungan',
            titleColor: const Color(0xFF16A34A),
            subtitle: 'Mengurangi plastik sekali pakai.',
          ),
          const SizedBox(height: 16),
          _buildInfoCard(
            number: '2',
            emoji: '⚡',
            title: 'Cepat & Praktis',
            titleColor: const Color(0xFF2563EB),
            subtitle: 'Transaksi cepat dan efisien.',
          ),
          const SizedBox(height: 16),
          _buildInfoCard(
            number: '3',
            emoji: '🛡️',
            title: 'Aman & Terpercaya',
            titleColor: const Color(0xFF9333EA),
            subtitle: 'Sistem terenkripsi & aman.',
          ),
        ],
      ),
    );
  }

  // REUSABLE CARD
  Widget _buildInfoCard({
    required String number,
    String? imagePath,
    String? emoji,
    required String title,
    Color titleColor = const Color(0xFF1F2937),
    required String subtitle,
  }) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 12, right: 12),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF), // blue-50
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                // ignore: deprecated_member_use
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: emoji != null
                    ? Text(emoji, style: const TextStyle(fontSize: 24))
                    : Image.asset(
                        imagePath!,
                        width: 32,
                        height: 32,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.image, color: Colors.blue),
                      ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF4B5563),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFF2563EB),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            alignment: Alignment.center,
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}