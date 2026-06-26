import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:midtrans_sdk/midtrans_sdk.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/service_locator.dart';
import '../../../core/constants/api_endpoints.dart'; 
import '../../auth/services/auth_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with WidgetsBindingObserver {
  List<Map<String, dynamic>> _riwayatTransaksi = [];
  
  final bool _isLoading = false; 
  
  Timer? _timer;
  Duration _remainingTime = Duration.zero;
  String? _pendingOrderId;
  DateTime? _deadline;

  final Set<String> _deadOrderIds = {};

  MidtransSDK? _midtrans;
  bool _isCheckingStatus = false;
  
  bool _isNavigatingToMidtrans = false; 

  String _pendingVolume = '600';
  String _pendingPrice = '3000';
  String _pendingCode = ''; 
  
  final String _serverKey = 'Mid-server-ocnh8JhAFtRNUv7yhA2dDFHE'; 
  final String _clientKey = 'Mid-client-WmStnHIvSnJt2Slm'; 

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this); 
    _initMidtransSDK();
    _loadRiwayatDariServer(); 
  }

  void _triggerSync() {
    if (_pendingOrderId == null) return;
    _verifyRealStatus(_pendingOrderId!);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this); 
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    if (state == AppLifecycleState.resumed) {
      if (mounted) {
        setState(() => _isNavigatingToMidtrans = false);
      }
      if (_pendingOrderId != null) {
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) _triggerSync();
        });
      }
    }
  }

  Future<void> _initMidtransSDK() async {
    _midtrans = await MidtransSDK.init(
      config: MidtransConfig(
        clientKey: _clientKey,
        merchantBaseUrl: "https://app.sandbox.midtrans.com/", 
        colorTheme: ColorTheme(
          colorPrimary: Colors.blue,
          colorPrimaryDark: Colors.blue,
          colorSecondary: Colors.blueAccent,
        ),
      ),
    );

    _midtrans?.setTransactionFinishedCallback((result) {
      if (mounted) {
        _triggerSync();
        setState(() => _isNavigatingToMidtrans = false);
      }
    });
  }

  Future<void> _verifyRealStatus(String orderId) async {
    if (_isCheckingStatus || _deadOrderIds.contains(orderId)) return;

    _isCheckingStatus = true;
    final String basicAuth = 'Basic ${base64Encode(utf8.encode('$_serverKey:'))}';

    try {
      final response = await http.get(
        Uri.parse('https://api.sandbox.midtrans.com/v2/$orderId/status'),
        headers: {'Accept': 'application/json', 'Authorization': basicAuth},
      ).timeout(const Duration(seconds: 10)); 

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final status = data['transaction_status'];

        if (status == 'settlement' || status == 'capture' || status == 'success') {
          final String paymentType = data['payment_type'] ?? 'QRIS';
          _timer?.cancel();
          if (mounted) {
            Navigator.pushReplacementNamed(
              context, 
              AppRoutes.berhasil, 
              arguments: {
                'volume': _pendingVolume, 
                'price': _pendingPrice, 
                'method': paymentType, 
                'order_id': orderId,
                'code': _pendingCode 
              }
            );
          }
        } else if (status == 'pending') {
          final String paymentType = data['payment_type'] ?? 'Belum Dipilih';
          await _updatePendingStatusDiServer(orderId, paymentType, data);
        } else if (status == 'expire' || status == 'cancel' || status == 'deny') {
          await _batalkanTransaksiKeServer(orderId);
          if (mounted) {
            Navigator.pushReplacementNamed(context, AppRoutes.gagal);
          }
        } 
      }
    } finally {
      if (mounted) {
        setState(() {
          _isCheckingStatus = false;
        });
      }
    }
  }

  Future<void> _updatePendingStatusDiServer(String orderId, String method, Map<String, dynamic> midtransData) async {
    try {
      final authService = getIt<AuthService>();
      Map<String, dynamic> bodyData = {
        'user_id': authService.currentUser?['id'] ?? 1, 'id': orderId,
        'status': 'pending', 'method': method
      };
      if (midtransData['transaction_time'] != null) bodyData['transaction_time'] = midtransData['transaction_time'];
      
      await http.post(
        Uri.parse(ApiEndpoints.transaksiSimpan),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(bodyData),
      );
    } catch (e) {}
    _loadRiwayatDariServer();
  }

  void _lanjutkanPembayaran(String snapToken) {
    if (_isNavigatingToMidtrans) return; 
    
    setState(() => _isNavigatingToMidtrans = true); 

    if (snapToken.isEmpty || snapToken == '-' || snapToken == 'null') {
      setState(() => _isNavigatingToMidtrans = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sesi pembayaran tidak valid. Silakan buat pesanan baru.'), backgroundColor: Colors.red));
      return;
    }

    if (_remainingTime.inSeconds > 0) {
      _midtrans?.setTransactionFinishedCallback((result) {
        if (mounted) {
          _triggerSync();
          setState(() => _isNavigatingToMidtrans = false);
        }
      });
      
      Future.delayed(const Duration(milliseconds: 300), () {
        _midtrans?.startPaymentUiFlow(token: snapToken);
      });
    } else {
      setState(() => _isNavigatingToMidtrans = false);
    }
  }

  Future<void> _loadRiwayatDariServer() async {
    try {
      final authService = getIt<AuthService>();
      final userId = authService.currentUser?['id'];
      
      // FIX: Debug print untuk lihat user_id yang dikirim
      debugPrint('🔍 Dashboard Loading - User ID: $userId');
      
      if (userId == null) {
        debugPrint('❌ User ID NULL - Session mungkin expired');
        return;
      }

      final url = '${ApiEndpoints.baseApi}/transaksi?user_id=$userId';
      debugPrint('📡 Fetch URL: $url');
      
      final response = await http.get(Uri.parse(url));
      
      debugPrint('📊 Response Code: ${response.statusCode}');
      debugPrint('📦 Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final List<dynamic> dataJson = jsonDecode(response.body);
        debugPrint('✅ Data Loaded: ${dataJson.length} transaksi');
        
        if (mounted) {
          setState(() {
            _riwayatTransaksi = dataJson.map((e) => e as Map<String, dynamic>).toList();
            
            for (var i = 0; i < _riwayatTransaksi.length; i++) {
              final id = _riwayatTransaksi[i]['id'].toString();
              if (_deadOrderIds.contains(id)) {
                _riwayatTransaksi[i]['status'] = 'Gagal';
              }
              
              if (_riwayatTransaksi[i]['status'] == 'Pending' && _riwayatTransaksi[i]['method'].toString().toLowerCase().contains('belum')) {
                _riwayatTransaksi[i]['status'] = 'Gagal';
              }
            }

            final pendingTrx = _riwayatTransaksi.firstWhere(
              (trx) => trx['status'] == 'Pending' && !trx['method'].toString().toLowerCase().contains('belum'),
              orElse: () => <String, dynamic>{},
            );

            if (pendingTrx.isNotEmpty) {
              _pendingOrderId = pendingTrx['id'];
              _pendingVolume = pendingTrx['volume']?.toString() ?? '600';
              _pendingPrice = pendingTrx['amount']?.toString().replaceAll(RegExp(r'[^0-9]'), '') ?? '3000';
              _pendingCode = pendingTrx['code']?.toString() ?? '-';

              if (pendingTrx['expiry_time'] != null) {
                final expiryVal = pendingTrx['expiry_time'];
                int expiryMs = expiryVal is int ? expiryVal : int.tryParse(expiryVal.toString()) ?? 0;
                
                if (expiryMs > 0) {
                  _deadline = DateTime.fromMillisecondsSinceEpoch(expiryMs).add(const Duration(seconds: 7));
                  _startTimer();
                }
              }
            } else {
              _pendingOrderId = null;
              _deadline = null;
              _timer?.cancel();
            }
          });
        }
      } else {
        debugPrint('❌ API Error: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Exception Loading Data: $e');
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_deadline != null) {
        final now = DateTime.now();
        Duration diff = _deadline!.difference(now);
        
        // --- FIX BOM ZONA WAKTU (480 MENIT / 8 JAM) ---
        // Karena MySQL ngirim timestamp +8 Jam ke HP, kita potong paksa di sini
        // biar balik jadi normal 59 detik.
        if (diff.inHours >= 7) {
          diff = diff - const Duration(hours: 8);
        }
        
        // FIX REM PAKEM: Stop di 0, gak boleh kebablasan sampai minus
        if (diff.isNegative || diff.inSeconds <= 0) {
          timer.cancel();
          if (mounted) {
            String? expiredOrderId = _pendingOrderId;

            setState(() {
              _remainingTime = Duration.zero;
              if (_pendingOrderId != null) {
                _deadOrderIds.add(_pendingOrderId!); 
                
                final index = _riwayatTransaksi.indexWhere((trx) => trx['id'] == _pendingOrderId);
                if (index != -1) {
                  _riwayatTransaksi[index]['status'] = 'Gagal';
                }
              }
              _pendingOrderId = null;
              _deadline = null;
            });
            
            if (expiredOrderId != null) {
              _batalkanTransaksiKeServer(expiredOrderId, refresh: false);
            }
          }
        } else {
          if (mounted) setState(() => _remainingTime = diff);
        }
      }
    });
  }

  Future<void> _batalkanTransaksiKeServer(String orderId, {bool refresh = true}) async {
    try {
      final authService = getIt<AuthService>();
      await http.post(
        Uri.parse(ApiEndpoints.transaksiSimpan),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'user_id': authService.currentUser?['id'] ?? 1, 'id': orderId, 'status': 'failed'}),
      );
      if (refresh) _loadRiwayatDariServer();
    } catch (e) {
      if (refresh) _loadRiwayatDariServer(); 
    }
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
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 15, color: Color(0xFF444444)),
              overflow: TextOverflow.visible,
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }

  void _showKlaimModal(BuildContext context, String code, String volume) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, 
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.only(top: 16, left: 20, right: 20, bottom: 24),
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50, height: 5,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)),
              ),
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
                    Text('Kode Voucher Anda', style: TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.9))),
                    const SizedBox(height: 5),
                    Text(code, style: const TextStyle(fontSize: 45, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2)), 
                    const SizedBox(height: 20),
                    
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: QrImageView(
                        data: code,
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
                    _buildInstructionItem('2', 'Atau ketikkan langsung kode $code pada keypad mesin.'),
                    _buildInstructionItem('3', 'Letakkan botol, mesin akan mengisi $volume ml otomatis.'),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF1F5F9), padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0),
                  child: const Text('Tutup', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
                ),
              )
            ],
          ),
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    final authService = getIt<AuthService>();
    final userName = authService.currentUser?['name'] ?? 'User';

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: RefreshIndicator(
        onRefresh: _loadRiwayatDariServer, 
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity, padding: const EdgeInsets.all(32), margin: const EdgeInsets.only(bottom: 32),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF2563EB), Color(0xFFA855F7)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(20), 
                    boxShadow: [BoxShadow(color: const Color(0xFF2563EB).withOpacity(0.4), blurRadius: 25, offset: const Offset(0, 10), spreadRadius: -5)]
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Halo, $userName! 👋', style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      const Text('Air minum habis? Yuk isi ulang sekarang dengan mudah.', style: TextStyle(color: Colors.white, fontSize: 15, height: 1.4)),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () => Navigator.pushNamed(context, AppRoutes.pilihAir),
                        icon: const Icon(Icons.water_drop, color: Color(0xFF2563EB), size: 18),
                        label: const Text('Pesan Air Baru', style: TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.bold, fontSize: 14)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white, 
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14), 
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), 
                          elevation: 0
                        ),
                      ),
                    ],
                  ),
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Transaksi Terakhir', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                    GestureDetector(onTap: () {}, child: const Text('Lihat Semua', style: TextStyle(fontSize: 13, color: Color(0xFF2563EB), fontWeight: FontWeight.w600))),
                  ],
                ),
                const SizedBox(height: 16),

                if (_riwayatTransaksi.isEmpty)
                  const Center(child: Padding(padding: EdgeInsets.all(20.0), child: Text('Belum ada transaksi', style: TextStyle(color: Colors.grey))))
                else
                  Column(
                    children: _riwayatTransaksi.take(5).map((trx) {
                      return _buildTransactionItem(
                        context, 
                        id: trx['id']?.toString() ?? '-', code: trx['code']?.toString() ?? '-', date: trx['date']?.toString() ?? '-',
                        status: trx['status']?.toString() ?? 'Unknown', amount: trx['amount']?.toString() ?? '-',
                        volume: trx['volume']?.toString() ?? '-', method: trx['method']?.toString() ?? 'QRIS', 
                      );
                    }).toList(),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionItem(
    BuildContext context, {
    required String id, required String code, required String date,
    required String status, required String amount, required String volume, required String method,
  }) {
    Color statusColor; Color statusBgColor; Color iconColor; Color iconBgColor; Color borderColor;
    
    bool isPending = status == 'Pending';
    bool isSuccess = status == 'Berhasil' || status == 'Sudah Dipakai';
    bool isUsed = status == 'Sudah Dipakai';
    bool isMethodSelected = !method.toLowerCase().contains('belum'); 
    
    String displayStatus = isSuccess ? 'Berhasil' : status;
    
    String timerText = '';
    if (isPending && id == _pendingOrderId && isMethodSelected) {
      int totalSeconds = _remainingTime.inSeconds;
      if (totalSeconds < 0) totalSeconds = 0; // Lapis baja anti minus
      
      final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
      final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
      timerText = ' • $minutes:$seconds';
    }

    String subtitleText = isPending ? 'Order ID: $id$timerText' : date;

    if (isSuccess) {
      borderColor = const Color(0xFF10B981); statusColor = const Color(0xFF10B981); statusBgColor = const Color(0xFFD1FAE5); iconColor = const Color(0xFF10B981); iconBgColor = const Color(0xFFD1FAE5);
    } else if (isPending) {
      borderColor = const Color(0xFFFBBF24); statusColor = const Color(0xFFF59E0B); statusBgColor = const Color(0xFFFEF3C7); iconColor = const Color(0xFFF59E0B); iconBgColor = const Color(0xFFFEF3C7);
    } else {
      borderColor = const Color(0xFFEF4444); statusColor = const Color(0xFFEF4444); statusBgColor = const Color(0xFFFEE2E2); iconColor = const Color(0xFFEF4444); iconBgColor = const Color(0xFFFEE2E2);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(16), 
        border: Border.all(color: borderColor, width: 2),
        boxShadow: [BoxShadow(color: borderColor.withOpacity(0.1), blurRadius: 12, offset: const Offset(0, 4))]
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: iconBgColor, borderRadius: BorderRadius.circular(12)),
            child: Icon(
              isSuccess ? Icons.water_drop : (isPending ? Icons.hourglass_bottom : Icons.close),
              color: iconColor,
              size: 20
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Isi Ulang $volume ml', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1E293B))),
                const SizedBox(height: 4),
                Flexible(
                  child: Text(
                    subtitleText,
                    style: TextStyle(
                      fontSize: 12,
                      color: isPending && id == _pendingOrderId ? const Color(0xFFEF4444) : const Color(0xFF64748B),
                      fontWeight: isPending && id == _pendingOrderId ? FontWeight.bold : FontWeight.normal,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                
                // ✅ FIX: Gunakan SingleChildScrollView agar text tidak overflow
                if (isPending && id == _pendingOrderId) ...[
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () => _lanjutkanPembayaran(code), 
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2563EB).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.payment, size: 13, color: Color(0xFF2563EB)),
                          SizedBox(width: 6),
                          Text('Bayar', style: TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.bold, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ] else if (isSuccess && !isUsed && code != '-' && code != 'null') ...[
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () => _showKlaimModal(context, code, volume),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6D28D9).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.qr_code_2, size: 13, color: Color(0xFF6D28D9)),
                          SizedBox(width: 6),
                          Text('Pakai', style: TextStyle(color: Color(0xFF6D28D9), fontWeight: FontWeight.bold, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ]
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end, mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(amount, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B))),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: statusBgColor, borderRadius: BorderRadius.circular(20)),
                child: Text(displayStatus, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: statusColor)),
              ),
              
              if (isSuccess && code != '-' && code != 'null') ...[
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isUsed ? const Color(0xFFD1FAE5) : const Color(0xFFF1F5F9), 
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isUsed ? 'Dipakai' : 'Belum',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isUsed ? const Color(0xFF10B981) : const Color(0xFF64748B), 
                    ),
                  ),
                ),
              ]
            ],
          )
        ],
      ),
    );
  }
}
