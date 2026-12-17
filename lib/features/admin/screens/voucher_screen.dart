import 'package:flutter/material.dart';
import '../services/admin_service.dart';
import 'main_layout.dart';

class VoucherScreen extends StatefulWidget {
  const VoucherScreen({super.key});

  @override
  State<VoucherScreen> createState() => _VoucherScreenState();
}

class _VoucherScreenState extends State<VoucherScreen> {
  final AdminService _adminService = AdminService();
  List<dynamic> _vouchers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    final result = await _adminService.getVouchers();
    if (mounted) {
      setState(() {
        if (result['success']) {
          _vouchers = result['data'] is List ? result['data'] : (result['data']['data'] ?? []);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message']), backgroundColor: Colors.red));
        }
        _isLoading = false;
      });
    }
  }

  // Helper aman untuk memecah string waktu dari backend (Format: "DD MMM YYYY, HH:mm")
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
                      const Text('Voucher List', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF1a1a1a))),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 120,
                            height: 35,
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
                            onPressed: () => _fetchData(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0dcaf0),
                              minimumSize: const Size(0, 35), 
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
                        headingRowColor: WidgetStateProperty.all(Colors.grey.shade50),
                        headingTextStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 13),
                        dataTextStyle: const TextStyle(fontSize: 13, color: Colors.black87),
                        columnSpacing: 35,
                        border: TableBorder(
                          horizontalInside: BorderSide(color: Colors.grey.shade300),
                          verticalInside: BorderSide(color: Colors.grey.shade300),
                        ),
                        columns: const [
                          DataColumn(label: Expanded(child: Text('No', textAlign: TextAlign.center))),
                          DataColumn(label: Expanded(child: Text('Code', textAlign: TextAlign.center))),
                          DataColumn(label: Expanded(child: Text('User', textAlign: TextAlign.center))),
                          DataColumn(label: Expanded(child: Text('Value\n(ML)', textAlign: TextAlign.center))),
                          DataColumn(label: Expanded(child: Text('Status', textAlign: TextAlign.center))),
                          DataColumn(label: Expanded(child: Text('Waktu', textAlign: TextAlign.center))), 
                        ],
                        rows: _vouchers.isEmpty ? [
                          const DataRow(cells: [
                            DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey)))), 
                            DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey)))), 
                            DataCell(Center(child: Text('Belum ada data voucher', style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)))), 
                            DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey)))), 
                            DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey)))), 
                            DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey))))
                          ])
                        ] : _vouchers.asMap().entries.map((entry) {
                          int index = entry.key + 1;
                          var v = entry.value;
                          
                          String dbStatus = v['status']?.toString().toLowerCase() ?? 'pending';
                          bool isUsed = dbStatus == 'success';
                          
                          String rawDateStr = '-';
                          if (isUsed && v['used_at'] != null) {
                            rawDateStr = v['used_at'].toString();
                          } else if (v['created_at'] != null) {
                            rawDateStr = v['created_at'].toString();
                          }

                          return DataRow(cells: [
                            DataCell(Center(child: Text(index.toString(), style: const TextStyle(color: Colors.grey)))),
                            DataCell(Center(child: Text(v['code']?.toString() ?? '-', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1a1a1a))))),
                            DataCell(Center(child: Text(v['user'] != null ? v['user']['name'] : '-', textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF444444))))),
                            DataCell(Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(v['value_liter']?.toString() ?? '0', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1a1a1a))),
                                  const SizedBox(height: 2),
                                  const Text('ml', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.grey)),
                                ],
                              )
                            )),
                            DataCell(Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: isUsed ? Colors.green : const Color(0xFFffc107), 
                                  borderRadius: BorderRadius.circular(6)
                                ),
                                child: Text(
                                  isUsed ? 'Sudah Dipakai' : 'Belum Dipakai', 
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: isUsed ? Colors.white : Colors.black87, fontSize: 11, fontWeight: FontWeight.bold)
                                ),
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