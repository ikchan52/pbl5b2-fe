import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/service_locator.dart';
import '../../auth/services/auth_service.dart';
import '../../../core/constants/api_endpoints.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> _riwayatTransaksi = [];
  List<Map<String, dynamic>> _filteredTransaksi = [];
  
  bool _isLoading = true;
  String _filterStatus = 'Semua'; 
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadRiwayatDariServer();
  }

  Future<void> _loadRiwayatDariServer() async {
    setState(() => _isLoading = true);
    try {
      final authService = getIt<AuthService>();
      final userId = authService.currentUser?['id'];
      
      if (userId == null) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      // FIX 0% KELEMAHAN: Ambil token yang paling valid
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? prefs.getString('auth_token') ?? prefs.getString('admin_auth_token') ?? '';

      final response = await http.get(
        Uri.parse(ApiEndpoints.transaksiList), 
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token', 
        },
      ).timeout(const Duration(seconds: 15)); 
      
      if (response.statusCode == 200) {
        final List<dynamic> dataJson = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            _riwayatTransaksi = dataJson.map((e) => e as Map<String, dynamic>).toList();
            
            for (var i = 0; i < _riwayatTransaksi.length; i++) {
              if (_riwayatTransaksi[i]['status'] == 'Pending' && _riwayatTransaksi[i]['method'].toString().toLowerCase().contains('belum')) {
                _riwayatTransaksi[i]['status'] = 'Gagal';
              }

              if (_riwayatTransaksi[i]['date'] != null) {
                try {
                  String dateStr = _riwayatTransaksi[i]['date'].toString();
                  if (!dateStr.contains(RegExp(r'(Jan|Feb|Mar|Apr|Mei|Jun|Jul|Ags|Sep|Okt|Nov|Des)'))) { 
                    if (!dateStr.endsWith('Z') && !dateStr.contains('+')) {
                      dateStr = '${dateStr.replaceAll(' ', 'T')}Z';
                    } else if (dateStr.contains('T') && !dateStr.endsWith('Z') && !dateStr.contains('+')) {
                      dateStr = '${dateStr}Z';
                    }
                    
                    DateTime utcDate = DateTime.parse(dateStr).toUtc();
                    DateTime localDate = utcDate.add(const Duration(hours: 8)); 
                    
                    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'];
                    String day = localDate.day.toString().padLeft(2, '0');
                    String month = months[localDate.month - 1];
                    String year = localDate.year.toString();
                    String hour = localDate.hour.toString().padLeft(2, '0');
                    String minute = localDate.minute.toString().padLeft(2, '0');
                    
                    _riwayatTransaksi[i]['date'] = '$day $month $year, $hour:$minute';
                  }
                } catch (e) {}
              }
            }

            _applyFilters(); 
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal mengambil data riwayat dari server')));
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error jaringan: $e'), backgroundColor: Colors.red));
      }
    }
  }

  void _applyFilters() {
    setState(() {
      _filteredTransaksi = _riwayatTransaksi.where((trx) {
        bool matchStatus = true;
        String currentStatus = trx['status']?.toString() ?? '';
        
        if (_filterStatus == 'Berhasil') matchStatus = (currentStatus == 'Berhasil' || currentStatus == 'Sudah Dipakai');
        if (_filterStatus == 'Gagal') matchStatus = currentStatus == 'Gagal';

        bool matchSearch = true;
        if (_searchQuery.isNotEmpty) {
          final searchLower = _searchQuery.toLowerCase();
          final idLower = trx['id']?.toString().toLowerCase() ?? '';
          final codeLower = trx['code']?.toString().toLowerCase() ?? '';
          matchSearch = idLower.contains(searchLower) || codeLower.contains(searchLower);
        }

        return matchStatus && matchSearch;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            _buildSearchAndFilter(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadRiwayatDariServer,
                child: _isLoading 
                    ? const Center(child: CircularProgressIndicator(color: Color(0xFF2563EB)))
                    : _filteredTransaksi.isEmpty
                        ? _buildEmptyState()
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            itemCount: _filteredTransaksi.length,
                            itemBuilder: (context, index) {
                              final trx = _filteredTransaksi[index];
                              return _buildTransactionItem(
                                context,
                                id: trx['id']?.toString() ?? '-', 
                                code: trx['code']?.toString() ?? '-', 
                                date: trx['date']?.toString() ?? '-',
                                status: trx['status']?.toString() ?? 'Unknown',
                                amount: trx['amount']?.toString() ?? '-',
                                volume: trx['volume']?.toString() ?? '-',
                                method: trx['method']?.toString() ?? 'QRIS', 
                              );
                            },
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                const Icon(Icons.search, color: Color(0xFF94A3B8)),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    onChanged: (value) {
                      _searchQuery = value;
                      _applyFilters();
                    },
                    decoration: const InputDecoration(
                      hintText: 'Cari Kode Transaksi...',
                      hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildFilterChip('Semua', 'Semua'),
              const SizedBox(width: 8),
              _buildFilterChip('Berhasil', 'Berhasil', activeColor: const Color(0xFF10B981)),
              const SizedBox(width: 8),
              _buildFilterChip('Gagal', 'Gagal', activeColor: const Color(0xFFEF4444)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value, {Color activeColor = const Color(0xFF2563EB)}) {
    final isActive = _filterStatus == value;
    return GestureDetector(
      onTap: () {
        setState(() => _filterStatus = value);
        _applyFilters();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? activeColor : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isActive ? activeColor : const Color(0xFFE2E8F0)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : const Color(0xFF64748B),
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return SingleChildScrollView( 
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.5,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_outlined, size: 80, color: Colors.grey[300]),
            const SizedBox(height: 16),
            const Text('Belum ada transaksi', style: TextStyle(fontSize: 18, color: Color(0xFF64748B), fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionItem(
    BuildContext context, {
    required String id,
    required String code,
    required String date,
    required String status,
    required String amount,
    required String volume,
    required String method,
  }) {
    Color statusColor; Color statusBgColor; Color iconColor; Color iconBgColor; Color borderColor;
    
    bool isPending = status == 'Pending';
    bool isSuccess = status == 'Berhasil' || status == 'Sudah Dipakai';
    bool isUsed = status == 'Sudah Dipakai';
    String displayStatus = isSuccess ? 'Berhasil' : status;

    String subtitleText = isPending ? 'Order ID: $id • $date' : date;

    if (isSuccess) {
      borderColor = const Color(0xFF10B981); statusColor = const Color(0xFF10B981); statusBgColor = const Color(0xFFD1FAE5); iconColor = const Color(0xFF10B981); iconBgColor = const Color(0xFFD1FAE5);
    } else if (isPending) {
      borderColor = const Color(0xFFFBBF24); statusColor = const Color(0xFFF59E0B); statusBgColor = const Color(0xFFFEF3C7); iconColor = const Color(0xFFF59E0B); iconBgColor = const Color(0xFFFEF3C7);
    } else {
      borderColor = const Color(0xFFEF4444); statusColor = const Color(0xFFEF4444); statusBgColor = const Color(0xFFFEE2E2); iconColor = const Color(0xFFEF4444); iconBgColor = const Color(0xFFFEE2E2);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 2), 
        boxShadow: [BoxShadow(color: borderColor.withOpacity(0.1), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: iconBgColor, borderRadius: BorderRadius.circular(12)),
            child: Icon(isSuccess ? Icons.water_drop : (isPending ? Icons.credit_card : Icons.cancel), color: iconColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Isi Ulang $volume ml', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1E293B))),
                const SizedBox(height: 4),
                Text(subtitleText, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () => _showDetailModal(context, id, date, volume, amount, status, code, method),
                  child: Row(
                    children: const [
                      Text('Lihat Detail Transaksi', style: TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.bold, fontSize: 13)),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward, size: 14, color: Color(0xFF2563EB)),
                    ],
                  ),
                )
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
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
                    isUsed ? 'Sudah Dipakai' : 'Belum Dipakai',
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

  void _showDetailModal(BuildContext context, String id, String date, String volume, String amount, String status, String code, String method) {
    bool isSuccess = status == 'Berhasil' || status == 'Sudah Dipakai';
    bool isUsed = status == 'Sudah Dipakai';
    String displayStatus = isSuccess ? 'Berhasil' : status;

    String displayMethod = (method.toLowerCase().contains('belum') || status == 'Gagal') ? 'Belum Dipilih / Kedaluwarsa' : method;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.only(top: 24, left: 24, right: 24, bottom: 32),
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Detail Transaksi', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF1E293B))),
                  GestureDetector(onTap: () => Navigator.pop(context), child: const Icon(Icons.close, color: Color(0xFF64748B))),
                ],
              ),
              const SizedBox(height: 24),
              
              _buildModalRowVertical('Order ID', id),
              _buildModalRowVertical('Tanggal Transaksi', date, icon: Icons.event_available), 
              
              _buildDashedDivider(),
              
              _buildModalRowHorizontal('Volume Air', '$volume ml', valueIcon: Icons.water_drop, valueColor: const Color(0xFF3B82F6)),
              _buildModalRowHorizontal('Harga', amount, isBold: true, fontSize: 18),
              
              _buildDashedDivider(),

              if (isSuccess && code != '-' && code != 'null') ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start, 
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 8.0),
                      child: Text('Kode Voucher', style: TextStyle(color: Color(0xFF64748B), fontSize: 13, fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(width: 16),
                    Expanded( 
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFF1F5F9))),
                        child: Text(
                          code, 
                          textAlign: TextAlign.right, 
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF1E293B), letterSpacing: 1.5),
                        ),
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 16),
              ],

              _buildModalRowHorizontal('Metode Pembayaran', displayMethod),
              _buildDashedDivider(),
              _buildModalRowHorizontal('Status Pembayaran', displayStatus, isBadge: true, status: displayStatus),
              
              if (isSuccess && code != '-' && code != 'null') 
                _buildModalRowHorizontal('Status Voucher', isUsed ? 'Sudah Dipakai' : 'Belum Dipakai', isBadge: true, status: isUsed ? 'Berhasil' : 'Abu'),

              const SizedBox(height: 32),
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: const Text('Tutup', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildModalRowVertical(String label, String value, {IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Color(0xFF64748B), fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Row(
            children: [
              if (icon != null) ...[Icon(icon, size: 16, color: const Color(0xFF64748B)), const SizedBox(width: 8)],
              Text(value, style: TextStyle(color: icon != null ? const Color(0xFF64748B) : const Color(0xFF1E293B), fontWeight: FontWeight.w700, fontSize: 14)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildModalRowHorizontal(String label, String value, {IconData? valueIcon, Color? valueColor, bool isBold = false, double fontSize = 14, bool isBadge = false, String? status}) {
    Widget valueWidget;
    
    if (isBadge) {
      Color bg = status == 'Berhasil' ? const Color(0xFFECFDF5) : status == 'Gagal' ? const Color(0xFFFEF2F2) : status == 'Abu' ? const Color(0xFFF1F5F9) : const Color(0xFFFFFBEB);
      Color txt = status == 'Berhasil' ? const Color(0xFF10B981) : status == 'Gagal' ? const Color(0xFFEF4444) : status == 'Abu' ? const Color(0xFF64748B) : const Color(0xFFF59E0B);
      valueWidget = Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
        child: Text(value, style: TextStyle(color: txt, fontSize: 12, fontWeight: FontWeight.bold)),
      );
    } else {
      valueWidget = Expanded(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (valueIcon != null) ...[Icon(valueIcon, size: 16, color: valueColor), const SizedBox(width: 4)],
            Flexible(
              child: Text(value, textAlign: TextAlign.right, style: TextStyle(color: valueColor ?? const Color(0xFF1E293B), fontWeight: isBold ? FontWeight.w800 : FontWeight.w700, fontSize: fontSize), overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Color(0xFF64748B), fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(width: 16),
          isBadge ? valueWidget : Expanded(child: valueWidget),
        ],
      ),
    );
  }

  Widget _buildDashedDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Row(children: List.generate(40, (index) => Expanded(child: Container(color: index % 2 == 0 ? Colors.transparent : const Color(0xFFE2E8F0), height: 2)))),
    );
  }
}