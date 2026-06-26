import 'dart:async'; 
import 'package:flutter/material.dart';
import '../services/admin_service.dart';
import 'main_layout.dart';

class SystemLogsScreen extends StatefulWidget {
  const SystemLogsScreen({super.key});

  @override
  State<SystemLogsScreen> createState() => _SystemLogsScreenState();
}

class _SystemLogsScreenState extends State<SystemLogsScreen> {
  final AdminService _adminService = AdminService();
  List<dynamic> _logs = [];
  bool _isLoading = true;
  Timer? _refreshTimer; 

  @override
  void initState() {
    super.initState();
    _fetchData();
    _refreshTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      _fetchData(isBackground: true);
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel(); 
    super.dispose();
  }

  Future<void> _fetchData({bool isBackground = false}) async {
    if (!isBackground) {
      setState(() => _isLoading = true);
    }
    
    final result = await _adminService.getSystemLogs();
    if (mounted) {
      setState(() {
        if (result['success']) {
          _logs = result['data'] is List ? result['data'] : (result['data']['data'] ?? []);
        } else {
          if (!isBackground) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message']), backgroundColor: Colors.red));
          }
        }
        _isLoading = false;
      });
    }
  }

  String _timeAgo(String? dateTimeStr) {
    if (dateTimeStr == null) return '-';
    DateTime date = DateTime.tryParse(dateTimeStr) ?? DateTime.now();
    Duration diff = DateTime.now().difference(date);
    
    if (diff.inDays > 365) return '${(diff.inDays / 365).floor()} years ago';
    if (diff.inDays > 30) return '${(diff.inDays / 30).floor()} months ago';
    if (diff.inDays > 0) return '${diff.inDays} days ago';
    if (diff.inHours > 0) return '${diff.inHours} hours ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes} minutes ago';
    return 'Just now';
  }

  @override
  Widget build(BuildContext context) {
    return AdminMainLayout(
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Colors.red))
        : RefreshIndicator(
            onRefresh: () async {
              await _fetchData();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(), 
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- HEADER: Icon Bug + Judul + Badge Jumlah Log ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.bug_report, color: Color(0xFFdc3545), size: 24),
                          const SizedBox(width: 8),
                          const Text('Daftar Error Mesin', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF1a1a1a))),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFdc3545), 
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text('${_logs.length} Logs', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                      )
                    ],
                  ),
                  const SizedBox(height: 20),

                  // --- LIST ERROR LOGS ---
                  if (_logs.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Text('Hore! Tidak ada error mesin saat ini.', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                      ),
                    )
                  else
                    ..._logs.map((log) {
                      String status = log['status']?.toString().toUpperCase() ?? 'UNKNOWN';
                      String message = '';
                      Color borderColor = Colors.grey;

                      // FIX: Menangani semua notifikasi dari Backend secara akurat
                      if (status == 'OFFLINE') {
                        message = 'KONEKSI TERPUTUS! Mesin tidak merespon.';
                        borderColor = const Color(0xFFdc3545);
                      } else if (status == 'MAINTENANCE') {
                        message = 'MODE PERBAIKAN! Mesin sedang dimatikan sementara.';
                        borderColor = Colors.amber.shade700;
                      } else if (status == 'ONLINE') {
                        message = 'SISTEM STABIL! Mesin kembali terhubung dan berjalan normal.';
                        borderColor = Colors.green;
                      } else {
                        // Jaga-jaga kalau ada status aneh
                        message = 'AIR HABIS! Segera isi ulang galon.';
                        borderColor = const Color(0xFFdc3545);
                      }

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade200),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2))],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border(left: BorderSide(color: borderColor, width: 4)),
                            ),
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(log['machine_name']?.toString() ?? 'WaterCharger - Pusat', style: const TextStyle(color: Color(0xFF1a56db), fontSize: 12, fontWeight: FontWeight.bold)),
                                    Text(_timeAgo(log['received_at']), style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.w500)),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(message, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF333333))),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),

                  const SizedBox(height: 10),

                  // --- TOMBOL BERSIHKAN SEMUA LOG ---
                  OutlinedButton.icon(
                    onPressed: () async {
                      // FIX: Logika ngehapus semua log dari database
                      bool confirm = await showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Bersihkan Log?', style: TextStyle(fontWeight: FontWeight.bold)),
                          content: const Text('Yakin mau hapus semua riwayat log mesin ini? Data tidak bisa dikembalikan.'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(ctx, true), 
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFdc3545)),
                              child: const Text('Hapus', style: TextStyle(color: Colors.white)),
                            ),
                          ],
                        )
                      ) ?? false;

                      if (confirm) {
                        setState(() => _isLoading = true);
                        final result = await _adminService.clearSystemLogs();
                        if (mounted) {
                          if (result['success']) {
                             ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Semua log berhasil dibersihkan!'), backgroundColor: Colors.green));
                             _fetchData(); 
                          } else {
                             ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message']), backgroundColor: Colors.red));
                             setState(() => _isLoading = false);
                          }
                        }
                      }
                    },
                    icon: const Icon(Icons.delete_outline, color: Color(0xFFdc3545), size: 16),
                    label: const Text('Bersihkan Semua Log', style: TextStyle(color: Color(0xFFdc3545), fontSize: 12, fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.red.shade200),
                      minimumSize: const Size(double.infinity, 40),
                      backgroundColor: Colors.red.shade50.withOpacity(0.3),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }
}