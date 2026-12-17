import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/service_locator.dart';
import '../../auth/services/auth_service.dart';
import '../../../core/constants/api_endpoints.dart';

class PembayaranScreen extends StatefulWidget {
  const PembayaranScreen({super.key});

  @override
  State<PembayaranScreen> createState() => _PembayaranScreenState();
}

class _PembayaranScreenState extends State<PembayaranScreen> with WidgetsBindingObserver {
  bool _isProcessing = false;
  bool _isCheckingStatus = false; 
  
  bool _isPrefetching = false;
  bool _hasClickedPay = false; 
  bool _isTransactionFinalized = false; 

  String? _currentOrderId;
  String? _currentSnapToken; 
  String? _currentRedirectUrl;
  
  String _volume = '600';
  String _price = '3000';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this); 
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null) {
      _volume = args['volume']?.toString() ?? '600';
      _price = args['price']?.toString() ?? '3000';
    }
    
    if (_currentOrderId == null && !_isPrefetching) {
      _isPrefetching = true;
      _currentOrderId = "WC-${DateTime.now().millisecondsSinceEpoch}";
      final String displayPrice = _price.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.');
      _prefetchSnapToken(displayPrice, _volume);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this); 
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed && _hasClickedPay) {
      _triggerSync();
    }
  }

  void _triggerSync() {
    _verifyRealStatus(); 
  }

  Future<Map<String, String>> _getUserHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? prefs.getString('auth_token') ?? '';
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<void> _hapusDraftTransaksi({bool goToGagal = false}) async {
    _isTransactionFinalized = true; 
    try {
      final headers = await _getUserHeaders();
      await http.post(
        Uri.parse('${ApiEndpoints.baseApi}/transaksi/hapus'),
        headers: headers,
        body: jsonEncode({'id': _currentOrderId}),
      ).timeout(const Duration(seconds: 10));
    } catch (e) {}

    if (mounted) {
      if (goToGagal) {
        // FIX 0% KELEMAHAN: Lempar argumen secara utuh ke Gagal Screen
        Navigator.pushReplacementNamed(
          context, 
          AppRoutes.gagal,
          arguments: {
            'order_id': _currentOrderId,
            'volume': _volume,
            'price': _price
          }
        );
      } else {
        Navigator.pushNamedAndRemoveUntil(context, AppRoutes.userDashboard, (route) => false);
      }
    }
  }

  Future<void> _savePendingToDBAndGoToDashboard(Map<String, dynamic>? midtransData) async {
    _isTransactionFinalized = true; 
    String? midtransTxTime;
    String method = 'Belum Dipilih';
    
    if (midtransData != null) {
        midtransTxTime = midtransData['transaction_time'];
        if(midtransData['payment_type'] != null){
            method = midtransData['payment_type'];
        }
    }

    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context, 
        AppRoutes.userDashboard, 
        (route) => false, 
        arguments: {'order_id': _currentOrderId}
      );
    }

    try {
      final authService = getIt<AuthService>();
      final userId = authService.currentUser?['id'] ?? 1;

      Map<String, dynamic> bodyData = {
        'user_id': userId, 'id': _currentOrderId, 'snap_token': _currentSnapToken, 
        'volume': _volume, 'amount': _price, 
        'status': method == 'Belum Dipilih' ? 'draft' : 'pending', 
        'method': method
      };

      if (midtransTxTime != null) bodyData['transaction_time'] = midtransTxTime;

      final headers = await _getUserHeaders();
      await http.post(
        Uri.parse(ApiEndpoints.transaksiSimpan),
        headers: headers,
        body: jsonEncode(bodyData),
      ).timeout(const Duration(seconds: 10));
    } catch (e) {
      debugPrint("Background save failed: $e");
    }
  }

  Future<void> _verifyRealStatus() async {
    if (_currentOrderId == null || _isCheckingStatus) return;

    setState(() {
      _isProcessing = true;
    });

    _isCheckingStatus = true;
    final String basicAuth = 'Basic ${base64Encode(utf8.encode('${ApiEndpoints.midtransServerKey}:'))}';

    try {
      final response = await http.get(
        Uri.parse('${ApiEndpoints.midtransApiBaseUrl}v2/$_currentOrderId/status'),
        headers: {'Accept': 'application/json', 'Authorization': basicAuth},
      ).timeout(const Duration(seconds: 15));

      if (!mounted) return;

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final status = data['transaction_status'];

        if (status == 'settlement' || status == 'capture' || status == 'success') {
          _isTransactionFinalized = true; 
          final String paymentType = data['payment_type'] ?? 'QRIS';
          
          try {
            final authService = getIt<AuthService>();
            final headers = await _getUserHeaders();
            await http.post(
              Uri.parse(ApiEndpoints.transaksiSimpan),
              headers: headers,
              body: jsonEncode({
                'user_id': authService.currentUser?['id'] ?? 1, 
                'id': _currentOrderId,
                'status': 'success', 
                'method': paymentType
              }),
            ).timeout(const Duration(seconds: 10));
          } catch (e) {}

          if (mounted) {
            Navigator.pushReplacementNamed(
              context, 
              AppRoutes.berhasil, 
              arguments: {
                'volume': _volume, 
                'price': _price, 
                'method': paymentType,
                'order_id': _currentOrderId 
              }
            );
          }
        } else if (status == 'pending') {
          if (data['payment_type'] != null) {
            _savePendingToDBAndGoToDashboard(data);
          } else {
            setState(() { _isProcessing = false; _isCheckingStatus = false; });
          }
        } else if (status == 'expire' || status == 'cancel' || status == 'deny') {
          await _hapusDraftTransaksi(goToGagal: true);
        } else {
          setState(() { _isProcessing = false; _isCheckingStatus = false; });
        }
      } else {
        setState(() { _isProcessing = false; _isCheckingStatus = false; });
      }
    } catch (e) {
      if (mounted) setState(() { _isProcessing = false; _isCheckingStatus = false; });
    }
  }

  Future<void> _prefetchSnapToken(String amount, String volume) async {
    final String basicAuth = 'Basic ${base64Encode(utf8.encode('${ApiEndpoints.midtransServerKey}:'))}';
    try {
      final response = await http.post(
        Uri.parse('${ApiEndpoints.midtransMerchantBaseUrl}snap/v1/transactions'),
        headers: {
          'Content-Type': 'application/json', 'Accept': 'application/json', 'Authorization': basicAuth,
        },
        body: jsonEncode({
          "transaction_details": {"order_id": _currentOrderId, "gross_amount": int.parse(amount.replaceAll('.', ''))},
          "item_details": [{"id": "ITEM1", "price": int.parse(amount.replaceAll('.', '')), "quantity": 1, "name": "Refill Air $volume ml"}],
          "expiry": {
            "unit": "seconds",
            "duration": 60
          }
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _currentSnapToken = data['token']; 
        _currentRedirectUrl = data['redirect_url'];

        try {
          final authService = getIt<AuthService>();
          final headers = await _getUserHeaders();
          await http.post(
            Uri.parse(ApiEndpoints.transaksiSimpan),
            headers: headers,
            body: jsonEncode({
              'user_id': authService.currentUser?['id'] ?? 1, 'id': _currentOrderId, 'snap_token': _currentSnapToken, 
              'volume': volume, 'amount': amount.replaceAll('.', ''), 'status': 'draft', 'method': 'Belum Dipilih'
            }),
          ).timeout(const Duration(seconds: 10));
        } catch (e) {}
      }
    } catch (e) {}
  }

  Future<void> _mulaiPembayaran(String amount, String volume) async {
    if (_currentRedirectUrl != null && _currentRedirectUrl!.isNotEmpty) {
      setState(() => _hasClickedPay = true);
      final Uri snapUri = Uri.parse(_currentRedirectUrl!);
      
      if (await canLaunchUrl(snapUri)) {
        await launchUrl(snapUri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal membuka halaman pembayaran Midtrans.'), backgroundColor: Colors.red));
        }
      }
      return;
    }

    if (_isProcessing) return;
    setState(() => _isProcessing = true);
    
    final String basicAuth = 'Basic ${base64Encode(utf8.encode('${ApiEndpoints.midtransServerKey}:'))}';

    try {
      final response = await http.post(
        Uri.parse('${ApiEndpoints.midtransMerchantBaseUrl}snap/v1/transactions'),
        headers: {
          'Content-Type': 'application/json', 'Accept': 'application/json', 'Authorization': basicAuth,
        },
        body: jsonEncode({
          "transaction_details": {"order_id": _currentOrderId, "gross_amount": int.parse(amount.replaceAll('.', ''))},
          "item_details": [{"id": "ITEM1", "price": int.parse(amount.replaceAll('.', '')), "quantity": 1, "name": "Refill Air $volume ml"}],
          "expiry": {
            "unit": "seconds",
            "duration": 60
          }
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _currentSnapToken = data['token'];
        _currentRedirectUrl = data['redirect_url'];

        try {
          final authService = getIt<AuthService>();
          final headers = await _getUserHeaders();
          await http.post(
            Uri.parse(ApiEndpoints.transaksiSimpan),
            headers: headers,
            body: jsonEncode({
              'user_id': authService.currentUser?['id'] ?? 1, 'id': _currentOrderId, 'snap_token': _currentSnapToken, 
              'volume': volume, 'amount': amount.replaceAll('.', ''), 'status': 'draft', 'method': 'Belum Dipilih'
            }),
          ).timeout(const Duration(seconds: 10));
        } catch (e) {}

        if (mounted && _currentRedirectUrl != null) {
          setState(() {
            _hasClickedPay = true;
            _isProcessing = false;
          });
          
          final Uri snapUri = Uri.parse(_currentRedirectUrl!);
          if (await canLaunchUrl(snapUri)) {
            await launchUrl(snapUri, mode: LaunchMode.externalApplication);
          }
        }
      } else {
        setState(() => _isProcessing = false);
        throw Exception('Gagal mendapatkan token pembayaran');
      }
    } catch (e) {
      setState(() => _isProcessing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final String rawPrice = _price;
    final String displayPrice = rawPrice.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.');

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (!_isTransactionFinalized && _currentOrderId != null) {
          _getUserHeaders().then((headers) {
            http.post(
              Uri.parse('${ApiEndpoints.baseApi}/transaksi/hapus'),
              headers: headers,
              body: jsonEncode({'id': _currentOrderId}),
            ).catchError((_) => http.Response('', 500)); 
          });
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF9FAFB),
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity, padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white, 
                      borderRadius: BorderRadius.circular(20), 
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 25, offset: const Offset(0, 10))],
                      border: Border.all(color: const Color(0xFFF1F5F9))
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 44, height: 44, 
                              decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(12)), 
                              child: const Icon(Icons.credit_card, color: Color(0xFF2563EB))
                            ),
                            const SizedBox(width: 16),
                            const Text('Ringkasan Pembayaran', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(20), 
                          decoration: BoxDecoration(
                            color: const Color(0xFFFCFCFD),
                            border: Border.all(color: const Color(0xFFF1F5F9)), 
                            borderRadius: BorderRadius.circular(16)
                          ),
                          child: Column(
                            children: [
                              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Volume Air', style: TextStyle(color: Color(0xFF64748B), fontSize: 15)), Text('$_volume ml', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B)))]),
                              const Padding(padding: EdgeInsets.symmetric(vertical: 12.0), child: Divider(color: Color(0xFFF1F5F9))),
                              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Total Pembayaran', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B), fontSize: 15)), Text('Rp $displayPrice', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2563EB), fontSize: 20))]),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFFF0F9FF), border: Border.all(color: const Color(0xFFBAE6FD)), borderRadius: BorderRadius.circular(12)),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Icon(Icons.info_outline, color: Color(0xFF2563EB), size: 18), 
                              SizedBox(width: 12),
                              Expanded(child: Text('Anda akan diarahkan ke halaman pembayaran Snap Midtrans secara aman.', style: TextStyle(color: Color(0xFF1E293B), fontSize: 14, height: 1.4))),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                        
                        Container(
                          width: double.infinity,
                          height: 58,
                          decoration: BoxDecoration(
                            gradient: !_isProcessing ? const LinearGradient(colors: [Color(0xFF2563EB), Color(0xFFA855F7)]) : null,
                            color: _isProcessing ? const Color(0xFFCBD5E1) : null,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: !_isProcessing ? [BoxShadow(color: const Color(0xFF2563EB).withOpacity(0.2), blurRadius: 15, offset: const Offset(0, 6))] : null,
                          ),
                          child: ElevatedButton(
                            onPressed: _isProcessing ? null : () {
                              _mulaiPembayaran(displayPrice, _volume);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                            ),
                            child: _isProcessing 
                              ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                              : const Text('Lanjut ke Pembayaran  >', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                          ),
                        ),
                        
                        const SizedBox(height: 12),
                        
                        SizedBox(
                          width: double.infinity,
                          height: 58,
                          child: ElevatedButton(
                            onPressed: _isProcessing ? null : () {
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFEF4444),
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              shadowColor: const Color(0xFFEF4444).withOpacity(0.2),
                            ),
                            child: const Text('Batal', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}