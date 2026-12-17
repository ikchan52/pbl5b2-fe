import 'package:flutter/material.dart';
import '../../../core/routes/app_routes.dart';

class GagalScreen extends StatelessWidget {
  const GagalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // FIX 0% KELEMAHAN: Mengambil data riil dari argumen navigasi
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final String orderId = args?['order_id']?.toString() ?? 'TRX-Tidak Diketahui';
    final String volume = args?['volume']?.toString() ?? '0';
    final String rawPrice = args?['price']?.toString() ?? '0';
    final String price = rawPrice.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.');

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 30.0),
            child: Column(
              children: [
                // Status Section
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE9E9),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFDC3545), width: 3),
                  ),
                  child: const Icon(Icons.close, color: Color(0xFFDC3545), size: 40),
                ),
                const SizedBox(height: 15),
                const Text(
                  'Pembayaran Gagal!',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF333333)),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Silakan coba lakukan pemesanan kembali',
                  style: TextStyle(fontSize: 16, color: Color(0xFF555555)),
                ),
                const SizedBox(height: 25),

                // Info Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2))
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Informasi Pesanan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF333333))),
                      const Divider(height: 20, thickness: 1, color: Color(0xFFEEEEEE)),
                      _buildInfoRow('ID Pesanan', orderId),
                      _buildInfoRow('Jumlah Air', '$volume ml', valueBold: true),
                      _buildInfoRow('Total Pembayaran', 'Rp $price', valueColor: const Color(0xFF007BFF), valueBold: true),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: const Color(0xFFF8D7DA), borderRadius: BorderRadius.circular(8)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [
                            Text('Status', style: TextStyle(fontSize: 15, color: Color(0xFF721C24))),
                            Text('Gagal', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF721C24))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),

                // Action Buttons
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.pilihAir),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF007BFF),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Pesan Lagi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.userDashboard),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF007BFF),
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFF007BFF)),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Ke Main Menu', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {Color? valueColor, bool valueBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 15, color: Color(0xFF333333))),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              color: valueColor ?? const Color(0xFF333333),
              fontWeight: valueBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}