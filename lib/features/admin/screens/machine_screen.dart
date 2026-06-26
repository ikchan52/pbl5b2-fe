import 'package:flutter/material.dart';
import '../services/admin_service.dart';
import 'main_layout.dart';
import 'package:intl/intl.dart';

class MachineScreen extends StatefulWidget {
  const MachineScreen({super.key});

  @override
  State<MachineScreen> createState() => _MachineScreenState();
}

class _MachineScreenState extends State<MachineScreen> {
  final AdminService _adminService = AdminService();
  List<dynamic> _machines = [];
  bool _isLoading = true;

  // --- State buat toggle Form Edit ---
  bool _isFormMode = false;
  String? _editId;

  // --- Controllers form ---
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _locationCtrl = TextEditingController();
  String _statusValue = 'OFFLINE';

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    final result = await _adminService.getMachines();
    if (mounted) {
      setState(() {
        if (result['success']) {
          _machines = result['data'] is List ? result['data'] : (result['data']['data'] ?? []);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message']), backgroundColor: Colors.red));
        }
        _isLoading = false;
      });
    }
  }

  // --- LOGIKA CRUD MESIN ---
  void _openEditForm(Map<String, dynamic> data) {
    setState(() {
      _isFormMode = true;
      _editId = data['id'].toString();
      _nameCtrl.text = data['name']?.toString() ?? '';
      _locationCtrl.text = data['location']?.toString() ?? '';
      
      String currentStatus = data['status']?.toString().toUpperCase() ?? 'OFFLINE';
      _statusValue = (currentStatus == 'ONLINE' || currentStatus == 'OFFLINE') ? currentStatus : 'OFFLINE';
    });
  }

  void _closeForm() {
    setState(() {
      _isFormMode = false;
      _editId = null;
      _nameCtrl.clear();
      _locationCtrl.clear();
      _statusValue = 'OFFLINE';
    });
  }

  Future<void> _saveData() async {
    if (_nameCtrl.text.isEmpty || _locationCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nama Mesin dan Lokasi wajib diisi!')));
      return;
    }

    setState(() => _isLoading = true);
    Map<String, dynamic> body = {
      'name': _nameCtrl.text,
      'location': _locationCtrl.text,
      'status': _statusValue, 
    };

    final result = await _adminService.updateMachine(_editId!, body);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(result['message'] ?? 'Mesin berhasil diupdate'), 
        backgroundColor: result['success'] ? Colors.green : Colors.red
      ));
      if (result['success']) {
        _closeForm();
        _fetchData();
      } else {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminMainLayout(
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Color(0xFF1a56db)))
        : (_isFormMode ? _buildFormMode() : _buildListMode()),
    );
  }

  // ============================================
  // UI 1: MODE LIST TABEL
  // ============================================
  Widget _buildListMode() {
    return SingleChildScrollView(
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
                const Text('Machine List', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF1a1a1a))),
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
                      onPressed: () {},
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
                  headingRowColor: WidgetStateProperty.all(Colors.white),
                  headingTextStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 13),
                  dataTextStyle: const TextStyle(fontSize: 13, color: Colors.black87),
                  columnSpacing: 25, 
                  border: TableBorder(
                    horizontalInside: BorderSide(color: Colors.grey.shade300),
                    verticalInside: BorderSide(color: Colors.grey.shade300),
                  ),
                  // FIX UI: Diubah jadi Expanded & TextAlign.center semua
                  columns: const [
                    DataColumn(label: Expanded(child: Text('No', textAlign: TextAlign.center))),
                    DataColumn(label: Expanded(child: Text('Nama\nMesin', textAlign: TextAlign.center))),
                    DataColumn(label: Expanded(child: Text('Lokasi', textAlign: TextAlign.center))),
                    DataColumn(label: Expanded(child: Text('Status', textAlign: TextAlign.center))),
                    DataColumn(label: Expanded(child: Text('API Key\n(MAC)', textAlign: TextAlign.center))),
                    DataColumn(label: Expanded(child: Text('Last\nHeartbeat', textAlign: TextAlign.center))),
                    DataColumn(label: Expanded(child: Text('Last\nRefill', textAlign: TextAlign.center))),
                    DataColumn(label: Expanded(child: Text('Aksi', textAlign: TextAlign.center))),
                  ],
                  rows: _machines.isEmpty ? [
                    const DataRow(cells: [
                      DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey)))), 
                      DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey)))), 
                      DataCell(Center(child: Text('Belum ada data mesin', style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)))), 
                      DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey)))), 
                      DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey)))), 
                      DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey)))), 
                      DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey)))), 
                      DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey))))
                    ])
                  ] : _machines.asMap().entries.map((entry) {
                    int index = entry.key + 1;
                    var m = entry.value;
                    
                    String status = m['status']?.toString().toUpperCase() ?? 'OFFLINE';
                    Color statusColor = status == 'ONLINE' ? Colors.green : const Color(0xFFdc3545);

                    DateTime? dateHeartbeat;
                    if (m['last_heartbeat'] != null) {
                      dateHeartbeat = DateTime.tryParse(m['last_heartbeat'].toString());
                    }
                    DateTime? dateRefill;
                    if (m['last_refill'] != null) {
                      dateRefill = DateTime.tryParse(m['last_refill'].toString());
                    }

                    return DataRow(cells: [
                      DataCell(Center(child: Text(index.toString(), style: const TextStyle(color: Colors.grey)))),
                      DataCell(Center(child: Text(m['name']?.toString() ?? '-', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1a1a1a))))),
                      DataCell(Center(child: Text(m['location']?.toString() ?? '-', textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF444444))))),
                      DataCell(Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(color: statusColor, borderRadius: BorderRadius.circular(6)),
                          child: Text(status, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                        )
                      )),
                      DataCell(Center(child: Text(m['api_key']?.toString() ?? '-', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1a56db))))),
                      DataCell(Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(dateHeartbeat != null ? DateFormat('dd MMM yyyy').format(dateHeartbeat) : '-', textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text(dateHeartbeat != null ? DateFormat('HH:mm').format(dateHeartbeat) : '-', textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                          ],
                        )
                      )),
                      DataCell(Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(dateRefill != null ? DateFormat('dd MMM yyyy').format(dateRefill) : '-', textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text(dateRefill != null ? DateFormat('HH:mm').format(dateRefill) : '-', textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                          ],
                        )
                      )),
                      DataCell(Center(
                        child: IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue, size: 18), 
                          onPressed: () => _openEditForm(m), 
                          constraints: const BoxConstraints(), 
                          padding: EdgeInsets.zero
                        ),
                      )),
                    ]);
                  }).toList(),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  // ============================================
  // UI 2: MODE FORM EDIT
  // ============================================
  Widget _buildFormMode() {
    return SingleChildScrollView(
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Edit Mesin', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1a1a1a))),
                OutlinedButton.icon(
                  onPressed: _closeForm,
                  icon: const Icon(Icons.arrow_back, size: 16, color: Color(0xFF444444)),
                  label: const Text('Kembali', style: TextStyle(color: Color(0xFF444444))),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.grey.shade300),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),
            
            const Text('Nama Mesin', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF444444))),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(color: Colors.grey.shade50, border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(6)),
              child: TextField(
                controller: _nameCtrl,
                style: const TextStyle(fontSize: 14),
                decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12), isDense: true),
              ),
            ),
            const SizedBox(height: 15),

            const Text('Lokasi Mesin', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF444444))),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(color: Colors.grey.shade50, border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(6)),
              child: TextField(
                controller: _locationCtrl,
                style: const TextStyle(fontSize: 14),
                decoration: InputDecoration(
                  border: InputBorder.none, 
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14), 
                  isDense: true,
                  hintText: 'Contoh: Jl. Diponegoro No. 1',
                  hintStyle: const TextStyle(fontSize: 13, color: Colors.grey),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.location_on, color: Colors.red),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Integrasi Google Maps Picker dapat ditambahkan di sini.')));
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 15),

            const Text('Status Paksa (Override)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF444444))),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(color: Colors.grey.shade50, border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(6)),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _statusValue,
                  isExpanded: true,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  icon: const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
                  items: const [
                    DropdownMenuItem(value: 'ONLINE', child: Text('ONLINE', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.green))),
                    DropdownMenuItem(value: 'OFFLINE', child: Text('OFFLINE (Maintenance/Mati)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.red))),
                  ],
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _statusValue = newValue;
                      });
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 30),

            Align(
              alignment: Alignment.centerLeft, 
              child: ElevatedButton(
                onPressed: _saveData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1a56db), 
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 30),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))
                ),
                child: const Text('Simpan Perubahan', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}