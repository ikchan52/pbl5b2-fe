import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/service_locator.dart';
import '../../auth/services/auth_service.dart';
import '../../../../core/constants/api_endpoints.dart';

class PoinHistoryScreen extends StatefulWidget {
  final VoidCallback? onBackPressed;

  const PoinHistoryScreen({super.key, this.onBackPressed});

  @override
  State<PoinHistoryScreen> createState() => _PoinHistoryScreenState();
}

class _PoinHistoryScreenState extends State<PoinHistoryScreen> {
  List<Map<String, dynamic>> _riwayatPoin = [];
  List<Map<String, dynamic>> _filteredPoin = [];
  
  bool _isLoading = true;
  String _filterStatus = 'Semua'; 
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadRiwayatPoinDariServer();
  }

  Future<void> _loadRiwayatPoinDariServer() async {
    setState(() => _isLoading = true);
    try {
      final authService = getIt<AuthService>();
      final userId = authService.currentUser?['id'];
      final token = await authService.getToken(); // FIX: Ambil token JWT

      if (userId == null || token == null) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      final response = await http.get(
        Uri.parse('${ApiEndpoints.poinHistory}?user_id=$userId'),
        headers: {'Authorization': 'Bearer $token'}, // FIX: Sisipkan Token
      ).timeout(const Duration(seconds: 15)); 
      
      if (response.statusCode == 200) {
        final List<dynamic> dataJson = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            _riwayatPoin = dataJson.map((e) => e as Map<String, dynamic>).toList();
            
            for (var i = 0; i < _riwayatPoin.length; i++) {
              if (_riwayatPoin[i]['date'] != null) {
                try {
                  String dateStr = _riwayatPoin[i]['date'].toString();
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
                    
                    _riwayatPoin[i]['date'] = '$day $month $year, $hour:$minute';
                  }
                } catch (e) {
                  // ignore
                }
              }
            }

            _applyFilters(); 
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal mengambil data riwayat poin dari server')));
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
      _filteredPoin = _riwayatPoin.where((item) {
        bool matchStatus = true;
        String type = item['type']?.toString().toLowerCase() ?? ''; 
        
        if (_filterStatus == 'Poin Masuk') matchStatus = type == 'masuk' || type == 'earn';
        if (_filterStatus == 'Poin Keluar') matchStatus = type == 'keluar' || type == 'redeem';

        bool matchSearch = true;
        if (_searchQuery.isNotEmpty) {
          final searchLower = _searchQuery.toLowerCase();
          final titleLower = item['title']?.toString().toLowerCase() ?? '';
          final descLower = item['description']?.toString().toLowerCase() ?? '';
          matchSearch = titleLower.contains(searchLower) || descLower.contains(searchLower);
        }

        return matchStatus && matchSearch;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF9FAFB),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                if (widget.onBackPressed != null) ...[
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Color(0xFF1E293B)),
                    onPressed: widget.onBackPressed,
                  ),
                  const SizedBox(width: 8),
                ],
                const Text(
                  'Histori Poin',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                ),
              ],
            ),
          ),
          _buildSearchAndFilter(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadRiwayatPoinDariServer,
              child: _isLoading 
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF2563EB)))
                  : _filteredPoin.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          itemCount: _filteredPoin.length,
                          itemBuilder: (context, index) {
                            final item = _filteredPoin[index];
                            final String type = item['type']?.toString().toLowerCase() ?? 'masuk';
                            final bool isMasuk = type == 'masuk' || type == 'earn';
                            
                            return _buildPointItem(
                              context,
                              id: item['id']?.toString() ?? '-',
                              title: item['title']?.toString() ?? (isMasuk ? 'Poin Masuk' : 'Penukaran Poin'),
                              description: item['description']?.toString() ?? '-',
                              date: item['date']?.toString() ?? '-',
                              points: item['points']?.toString() ?? '0',
                              isMasuk: isMasuk,
                            );
                          },
                        ),
            ),
          ),
        ],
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
                      hintText: 'Cari riwayat poin...',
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
              _buildFilterChip('Poin Masuk', 'Poin Masuk', activeColor: const Color(0xFF10B981)),
              const SizedBox(width: 8),
              _buildFilterChip('Poin Keluar', 'Poin Keluar', activeColor: const Color(0xFFEF4444)),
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
        height: MediaQuery.of(context).size.height * 0.4,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history_edu_outlined, size: 80, color: Colors.grey[300]),
            const SizedBox(height: 16),
            const Text('Belum ada riwayat poin', style: TextStyle(fontSize: 18, color: Color(0xFF64748B), fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildPointItem(
    BuildContext context, {
    required String id,
    required String title,
    required String description,
    required String date,
    required String points,
    required bool isMasuk,
  }) {
    Color borderColor = isMasuk ? const Color(0xFF10B981) : const Color(0xFFEF4444);
    Color iconColor = isMasuk ? const Color(0xFF10B981) : const Color(0xFFEF4444);
    Color iconBgColor = isMasuk ? const Color(0xFFD1FAE5) : const Color(0xFFFEE2E2);
    Color pointColor = isMasuk ? const Color(0xFF10B981) : const Color(0xFFEF4444);
    
    String displayPoints = isMasuk ? '+$points Poin' : '-$points Poin';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 2), 
        boxShadow: [BoxShadow(color: borderColor.withValues(alpha: 0.1), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: iconBgColor, borderRadius: BorderRadius.circular(12)),
            child: Icon(isMasuk ? Icons.add_circle_outline : Icons.remove_circle_outline, color: iconColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1E293B))),
                const SizedBox(height: 4),
                Text(description, style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text(date, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
                
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () => _showDetailModal(context, id, title, description, date, displayPoints, isMasuk),
                  child: Row(
                    children: const [
                      Text('Lihat Detail', style: TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.bold, fontSize: 13)),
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
              Text(
                displayPoints, 
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: pointColor),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: iconBgColor, 
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isMasuk ? 'Masuk' : 'Keluar',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: iconColor),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  void _showDetailModal(BuildContext context, String id, String title, String description, String date, String points, bool isMasuk) {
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
                  const Text('Detail Riwayat Poin', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF1E293B))),
                  GestureDetector(onTap: () => Navigator.pop(context), child: const Icon(Icons.close, color: Color(0xFF64748B))),
                ],
              ),
              const SizedBox(height: 24),
              
              _buildModalRowVertical('ID Transaksi / Ref', id),
              _buildModalRowVertical('Waktu', date, icon: Icons.event_available), 
              
              _buildDashedDivider(),
              
              _buildModalRowHorizontal('Keterangan', title, isBold: true),
              _buildModalRowHorizontal('Detail Aktivitas', description),
              _buildModalRowHorizontal('Jumlah Poin', points, valueColor: isMasuk ? const Color(0xFF10B981) : const Color(0xFFEF4444), isBold: true, fontSize: 16),
              
              _buildDashedDivider(),
              _buildModalRowHorizontal('Status', isMasuk ? 'Berhasil (Masuk)' : 'Berhasil (Keluar)', isBadge: true, status: isMasuk ? 'Berhasil' : 'Gagal'),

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
      Color bg = status == 'Berhasil' ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2);
      Color txt = status == 'Berhasil' ? const Color(0xFF10B981) : const Color(0xFFEF4444);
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
      padding: const EdgeInsets.symmetric(vertical: 8),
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