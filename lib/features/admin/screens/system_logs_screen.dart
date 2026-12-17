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
    _refreshTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted) {
        _fetchData(isBackground: true);
      }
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

  @override
  Widget build(BuildContext context) {
    return AdminMainLayout(
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Color(0xFF1a56db)))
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.history, color: Color(0xFF1a56db), size: 24),
                          const SizedBox(width: 8),
                          const Text('Daftar Aktivitas Mesin', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF1a1a1a))),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1a56db), 
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text('${_logs.length} Logs', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                      )
                    ],
                  ),
                  const SizedBox(height: 20),

                  if (_logs.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Text('Tidak ada riwayat aktivitas mesin saat ini.', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                      ),
                    )
                  else
                    ..._logs.map((log) {
                      String status = log['status']?.toString().toUpperCase() ?? 'UNKNOWN';
                      String message = '';
                      Color borderColor = Colors.grey;

                      if (status == 'OFFLINE') {
                        message = 'KONEKSI TERPUTUS! Mesin berhenti merespon jaringan.';
                        borderColor = const Color(0xFFdc3545);
                      } else if (status == 'MAINTENANCE') {
                        message = 'MODE PERBAIKAN! Mesin di-set ke mode maintenance.';
                        borderColor = Colors.amber.shade700;
                      } else if (status == 'ONLINE') {
                        message = 'SISTEM KEMBALI STABIL! Mesin sudah online kembali.';
                        borderColor = Colors.green;
                      } else {
                        message = 'Aktivitas Tidak Dikenali ($status)';
                        borderColor = Colors.grey;
                      }

                      String timeString = log['received_at']?.toString() ?? '-';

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
                                    Text(timeString, style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.w600)),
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

                  OutlinedButton.icon(
                    onPressed: () async {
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
                             ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Semua log aktivitas berhasil dibersihkan!'), backgroundColor: Colors.green));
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