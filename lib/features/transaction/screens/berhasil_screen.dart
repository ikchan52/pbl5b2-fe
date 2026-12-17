import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:math';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/service_locator.dart';
import '../../../core/constants/api_endpoints.dart'; 
import '../../auth/services/auth_service.dart';

class BerhasilScreen extends StatefulWidget {
  const BerhasilScreen({super.key});

  @override
  State<BerhasilScreen> createState() => _BerhasilScreenState();
}

class _BerhasilScreenState extends State<BerhasilScreen> {
  String transactionCode = 'Memuat...';
  String orderId = '';
  bool _isSavedToHistory = false;

  @override
  void initState() {
    super.initState();
    orderId = "TRX-${DateTime.now().millisecondsSinceEpoch}";
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isSavedToHistory) {
      _isSavedToHistory = true;
      _prosesDataTransaksi();
    }
  }

  Future<void> _prosesDataTransaksi() async {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    
    final String volume = args?['volume']?.toString() ?? '600';
    final String price = args?['price']?.toString() ?? '3000';
    final String method = args?['method']?.toString() ?? 'QRIS';
    
    if (args != null) {
      if (args.containsKey('order_id') && args['order_id'] != null) {
        orderId = args['order_id'].toString();
      }
      if (args.containsKey('code') && args['code'] != null && args['code'] != '') {
        transactionCode = args['code'].toString();
      }
    }

    if (transactionCode == 'Memuat...') {
      await _tarikKodeAsliDariServer();
    }

    await _simpanKeMySQL(volume, price, method);
  }

  Future<void> _tarikKodeAsliDariServer() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? prefs.getString('auth_token') ?? prefs.getString('admin_auth_token') ?? '';

      // FIX 0% KELEMAHAN: Sertakan header Authorization Bearer Token agar lolos middleware backend
      final response = await http.get(
        Uri.parse(ApiEndpoints.transaksiList),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final tx = data.firstWhere((element) => element['id'] == orderId, orElse: () => null);
        
        if (tx != null && tx['code'] != null && mounted) {
          setState(() {
            transactionCode = tx['code'].toString();
          });
          return; 
        }
      }
      _generateKodeDarurat();
    } catch (e) {
      _generateKodeDarurat();
    }
  }

  void _generateKodeDarurat() {
    if (mounted && transactionCode == 'Memuat...') {
      setState(() {
        const chars = '0123456789';
        final random = Random();
        transactionCode = String.fromCharCodes(
          Iterable.generate(6, (_) => chars.codeUnitAt(random.nextInt(chars.length)))
        );
      });
    }
  }

  Future<void> _simpanKeMySQL(String volume, String price, String method) async {
    try {
      final authService = getIt<AuthService>();
      final userId = authService.currentUser?['id'] ?? 1;

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token') ?? prefs.getString('admin_auth_token') ?? '';

      // FIX 0% KELEMAHAN: Sertakan header Authorization Bearer Token pada saat simpan transaksi
      await http.post(
        Uri.parse(ApiEndpoints.transaksiSimpan),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'user_id': userId,
          'id': orderId, 
          'voucher_code': transactionCode == 'Memuat...' ? '' : transactionCode,
          'volume': volume,
          'amount': price,
          'status': 'success',
          'method': method 
        }),
      );
    } catch (e) {
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final String volume = args?['volume']?.toString() ?? '600';
    
    final String rawPrice = args?['price']?.toString() ?? '3000';
    final String priceFormatted = rawPrice.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.');

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 30.0),
            child: Column(
              children: [
                Container(
                  width: 70, height: 70,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9F2FF),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF28A745), width: 3),
                  ),
                  child: const Icon(Icons.check, color: Color(0xFF28A745), size: 40),
                ),
                const SizedBox(height: 15),
                const Text('Pembayaran Berhasil!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF333333))),
                const SizedBox(height: 5),
                const Text('Kode voucher telah dibuat', style: TextStyle(fontSize: 16, color: Color(0xFF555555))),
                const SizedBox(height: 25),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF2563EB), Color(0xFFA855F7)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: const Color(0xFF2563EB).withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 60, height: 60,
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
                        child: const Icon(Icons.phone_android, color: Colors.white, size: 30),
                      ),
                      const SizedBox(height: 15),
                      Text('Kode Voucher Anda', style: TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.8))),
                      const SizedBox(height: 5),
                      Text(transactionCode, style: const TextStyle(fontSize: 50, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2)),
                      const SizedBox(height: 20),
                      
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: QrImageView(
                          data: transactionCode,
                          version: QrVersions.auto,
                          size: 160.0,
                          errorCorrectionLevel: QrErrorCorrectLevel.M,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFDE7),
                    borderRadius: BorderRadius.circular(16),
                    border: const Border(left: BorderSide(color: Color(0xFFFFEB3B), width: 5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Cara Penggunaan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF333333))),
                      const SizedBox(height: 15),
                      _buildInstructionItem('1', 'Arahkan QR Code di atas ke scanner yang ada pada mesin.'),
                      _buildInstructionItem('2', 'Atau ketikkan langsung kode $transactionCode pada keypad mesin.'),
                      _buildInstructionItem('3', 'Letakkan botol, mesin akan mengisi $volume ml otomatis.'),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Informasi Pesanan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF333333))),
                      const Divider(height: 20, thickness: 1, color: Color(0xFFEEEEEE)),
                      _buildInfoRow('ID Pesanan', orderId),
                      _buildInfoRow('Jumlah Air', '$volume ml', valueBold: true),
                      _buildInfoRow('Total Pembayaran', 'Rp $priceFormatted', valueColor: const Color(0xFF2563EB), valueBold: true),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: const Color(0xFFD4EDDA), borderRadius: BorderRadius.circular(8)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [
                            Text('Status', style: TextStyle(fontSize: 15, color: Color(0xFF333333))),
                            Text('Berhasil', style: TextStyle(fontSize: 15, color: Color(0xFF333333))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.pilihAir),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Pesan Lagi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.userDashboard, (route) => false);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF2563EB),
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFF2563EB)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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

  Widget _buildInstructionItem(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20, height: 20,
            decoration: const BoxDecoration(color: Color(0xFFFFC107), shape: BoxShape.circle),
            child: Center(child: Text(number, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 15, color: Color(0xFF444444)))),
        ],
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
          Text(value, style: TextStyle(fontSize: 15, color: valueColor ?? const Color(0xFF333333), fontWeight: valueBold ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }
}