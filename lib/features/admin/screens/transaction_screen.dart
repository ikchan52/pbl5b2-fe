import 'package:flutter/material.dart';
import '../services/admin_service.dart';
import 'main_layout.dart';
import 'package:intl/intl.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  final AdminService _adminService = AdminService();
  List<dynamic> _transactions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    final result = await _adminService.getTransactions();
    if (mounted) {
      setState(() {
        if (result['success']) {
          _transactions = result['data'] is List ? result['data'] : (result['data']['data'] ?? []);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message']), backgroundColor: Colors.red));
        }
        _isLoading = false;
      });
    }
  }

  String _getDatePart(String? serverTimeStr) {
    if (serverTimeStr == null || serverTimeStr == '-') return '-';
    final parts = serverTimeStr.split(',');
    return parts.isNotEmpty ? parts[0].trim() : serverTimeStr;
  }

  String _getTimePart(String? serverTimeStr) {
    if (serverTimeStr == null || serverTimeStr == '-') return '';
    final parts = serverTimeStr.split(',');
    return parts.length > 1 ? parts[1].trim() : '';
  }

  @override
  Widget build(BuildContext context) {
    return AdminMainLayout(
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Color(0xFF1a56db)))
        : SingleChildScrollView(
            padding: const EdgeInsets.all(15),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white, 
                borderRadius: BorderRadius.circular(8), 
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))]
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    runSpacing: 12,
                    children: [
                      const Text('Riwayat Transaksi', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF1a1a1a))),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 140,
                            height: 38,
                            decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(4)),
                            child: const TextField(
                              decoration: InputDecoration(
                                hintText: 'Cari...',
                                hintStyle: TextStyle(fontSize: 13, color: Colors.grey),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0dcaf0),
                              minimumSize: const Size(0, 38), 
                              padding: const EdgeInsets.symmetric(horizontal: 15), 
                              elevation: 0, 
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))
                            ),
                            child: const Text('Search', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(6)),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(Colors.white),
                        headingTextStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 13),
                        dataTextStyle: const TextStyle(fontSize: 13, color: Colors.black87),
                        columnSpacing: 35,
                        border: TableBorder(
                          horizontalInside: BorderSide(color: Colors.grey.shade300),
                          verticalInside: BorderSide(color: Colors.grey.shade300),
                        ),
                        columns: const [
                          DataColumn(label: Expanded(child: Text('No', textAlign: TextAlign.center))),
                          DataColumn(label: Expanded(child: Text('User', textAlign: TextAlign.center))),
                          DataColumn(label: Expanded(child: Text('Kode\nToken', textAlign: TextAlign.center))),
                          DataColumn(label: Expanded(child: Text('Machine', textAlign: TextAlign.center))),
                          DataColumn(label: Expanded(child: Text('Volume\n(ML)', textAlign: TextAlign.center))),
                          DataColumn(label: Expanded(child: Text('Status', textAlign: TextAlign.center))),
                          DataColumn(label: Expanded(child: Text('Tanggal', textAlign: TextAlign.center))),
                        ],
                        rows: _transactions.isEmpty ? [
                          const DataRow(cells: [
                            DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey)))), 
                            DataCell(Center(child: Text('Belum ada data', style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)))), 
                            DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey)))), 
                            DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey)))), 
                            DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey)))), 
                            DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey)))), 
                            DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey))))
                          ])
                        ] : _transactions.asMap().entries.map((entry) {
                          int index = entry.key + 1; 
                          var t = entry.value;

                          String rawStatus = t['status']?.toString().toUpperCase() ?? 'PENDING';
                          
                          Color badgeColor = const Color(0xFFf59e0b); 
                          String badgeText = 'Pending';
                          
                          if (rawStatus == 'SUCCESS' || rawStatus == 'SETTLEMENT') { 
                            badgeColor = const Color(0xFF198754); 
                            badgeText = 'Success'; 
                          } else if (rawStatus == 'FAILED' || rawStatus == 'EXPIRE' || rawStatus == 'CANCEL') { 
                            badgeColor = const Color(0xFFdc3545); 
                            badgeText = 'Failed'; 
                          }

                          String rawDateStr = t['created_at']?.toString() ?? '-';
                          
                          int vol = int.tryParse(t['volume']?.toString() ?? '0') ?? 0;
                          String formattedVol = NumberFormat('#,###', 'en_US').format(vol);

                          return DataRow(cells: [
                            DataCell(Center(child: Text(index.toString(), style: const TextStyle(color: Colors.grey)))), 
                            DataCell(Center(child: Text(t['user'] != null ? t['user']['name'] : 'Guest', textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF444444))))),
                            DataCell(Center(child: Text(t['code']?.toString() ?? '-', textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF1a56db), fontWeight: FontWeight.bold)))),
                            DataCell(Center(child: Text(t['machine'] != null ? t['machine']['name'] : '-', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)))),
                            DataCell(Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(formattedVol, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1a1a1a))),
                                  const SizedBox(height: 2),
                                  const Text('ml', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1a1a1a))),
                                ],
                              )
                            )),
                            DataCell(Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(color: badgeColor, borderRadius: BorderRadius.circular(6)),
                                child: Text(badgeText, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                              )
                            )),
                            DataCell(Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(_getDatePart(rawDateStr), textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 2),
                                  Text(_getTimePart(rawDateStr), textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                ],
                              )
                            )),
                          ]);
                        }).toList(),
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
    );
  }
}