import 'package:flutter/material.dart';
import '../services/admin_service.dart';
import 'main_layout.dart';

class WaterInventoryScreen extends StatefulWidget {
  const WaterInventoryScreen({super.key});

  @override
  State<WaterInventoryScreen> createState() => _WaterInventoryScreenState();
}

class _WaterInventoryScreenState extends State<WaterInventoryScreen> {
  final AdminService _adminService = AdminService();
  List<dynamic> _inventory = [];
  List<dynamic> _machines = [];
  bool _isLoading = true;

  // State buat toggle Form
  bool _isFormMode = false;
  bool _isEdit = false;
  String? _editId;
  String? _selectedMachineId;
  String? _selectedMachineName; 
  final TextEditingController _currentVolumeCtrl = TextEditingController();
  final TextEditingController _maxCapacityCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchData();
    _fetchMachines();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    final result = await _adminService.getWaterInventory();
    if (mounted) {
      setState(() {
        if (result['success']) {
          _inventory = result['data'] is List ? result['data'] : (result['data']['data'] ?? []);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message']), backgroundColor: Colors.red));
        }
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchMachines() async {
    final result = await _adminService.getMachines();
    if (mounted && result['success']) {
      setState(() => _machines = result['data'] ?? []);
    }
  }

  // --- LOGIKA CRUD ---
  void _openForm({Map<String, dynamic>? data}) {
    setState(() {
      _isFormMode = true;
      if (data != null) {
        _isEdit = true;
        _editId = data['id'].toString();
        _selectedMachineId = data['machine_id']?.toString();
        _selectedMachineName = data['machine_name']?.toString() ?? 'Mesin Tidak Diketahui';
        _currentVolumeCtrl.text = data['current_volume'].toString();
        _maxCapacityCtrl.text = data['max_capacity'].toString();
      } else {
        _isEdit = false;
        _editId = null;
        _selectedMachineId = null;
        _selectedMachineName = null;
        _currentVolumeCtrl.clear();
        _maxCapacityCtrl.clear();
      }
    });
  }

  void _closeForm() {
    setState(() {
      _isFormMode = false;
      _isEdit = false;
      _editId = null;
      _selectedMachineId = null;
      _selectedMachineName = null;
      _currentVolumeCtrl.clear();
      _maxCapacityCtrl.clear();
    });
  }

  Future<void> _saveData() async {
    if (_selectedMachineId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih mesin terlebih dahulu!')));
      return;
    }
    
    setState(() => _isLoading = true);
    
    Map<String, dynamic> body = {
      'machine_id': int.tryParse(_selectedMachineId!) ?? 0,
      'current_volume': int.tryParse(_currentVolumeCtrl.text) ?? 0,
      'max_capacity': int.tryParse(_maxCapacityCtrl.text) ?? 0, 
    };

    Map<String, dynamic> result;
    if (_isEdit) {
      result = await _adminService.updateWaterInventory(_editId!, body);
    } else {
      result = await _adminService.addWaterInventory(body);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(result['message'] ?? 'Berhasil disimpan'), 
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

  // Aksi Tombol Lingkaran (Auto Refill)
  Future<void> _refillWater(Map<String, dynamic> inv) async {
    bool confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Refill Air?'),
        content: Text('Yakin mau reset volume air di ${inv['machine_name']} menjadi penuh (${inv['max_capacity']} ml)?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Refill', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold))),
        ],
      ),
    ) ?? false;

    if (confirm) {
      setState(() => _isLoading = true);
      Map<String, dynamic> body = {
        'machine_id': inv['machine_id'].toString(),
        'current_volume': inv['max_capacity'].toString(), 
        'max_capacity': inv['max_capacity'].toString(),
      };
      
      final result = await _adminService.updateWaterInventory(inv['id'].toString(), body);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(result['message'] ?? 'Mesin berhasil di-refill'), 
          backgroundColor: result['success'] ? Colors.green : Colors.red
        ));
        _fetchData();
      }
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
                const Text('Water Inventory', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF1a1a1a))),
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
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300), 
                borderRadius: BorderRadius.circular(6)
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(Colors.white),
                      headingTextStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 13),
                      dataTextStyle: const TextStyle(fontSize: 13, color: Colors.black87),
                      columnSpacing: 35,
                      border: TableBorder(
                        verticalInside: BorderSide(color: Colors.grey.shade300),
                        horizontalInside: BorderSide(color: Colors.grey.shade300),
                      ),
                      columns: const [
                        DataColumn(label: Expanded(child: Text('ID', textAlign: TextAlign.center))),
                        DataColumn(label: Expanded(child: Text('Nama\nMesin', textAlign: TextAlign.center))),
                        DataColumn(label: Expanded(child: Text('Kapasitas\n(ml)', textAlign: TextAlign.center))),
                        DataColumn(label: Expanded(child: Text('Sisa\nAir\n(ml)', textAlign: TextAlign.center))),
                        DataColumn(label: Expanded(child: Text('Last\nUpdated', textAlign: TextAlign.center))),
                        DataColumn(label: Expanded(child: Text('Aksi', textAlign: TextAlign.center))),
                      ],
                      rows: _inventory.map((inv) {
                        String updatedAtRaw = inv['updated_at']?.toString() ?? '-';

                        return DataRow(cells: [
                          DataCell(Center(child: Text(inv['id']?.toString() ?? '-', textAlign: TextAlign.center))),
                          DataCell(Center(child: Text(inv['machine_name']?.toString() ?? 'Unknown', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF444444))))),
                          DataCell(Center(child: Text(inv['max_capacity']?.toString() ?? '0', textAlign: TextAlign.center))),
                          DataCell(Center(child: Text(inv['current_volume']?.toString() ?? '0', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)))),
                          DataCell(Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(_getDatePart(updatedAtRaw), textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.w600)),
                                const SizedBox(height: 2),
                                Text(_getTimePart(updatedAtRaw), textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                              ],
                            ),
                          )),
                          DataCell(Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blue, size: 18), 
                                  onPressed: () => _openForm(data: inv), 
                                  constraints: const BoxConstraints(), 
                                  padding: EdgeInsets.zero
                                ),
                                const SizedBox(width: 15),
                                IconButton(
                                  icon: const Icon(Icons.autorenew, color: Colors.green, size: 18), 
                                  onPressed: () => _refillWater(inv), 
                                  constraints: const BoxConstraints(), 
                                  padding: EdgeInsets.zero
                                ),
                              ],
                            ),
                          )),
                        ]);
                      }).toList(),
                    ),
                  ),
                  if (_inventory.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 25),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50, 
                        border: Border(top: BorderSide(color: Colors.grey.shade300)),
                        borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(6), bottomRight: Radius.circular(6)),
                      ),
                      child: const Center(
                        child: Text('No inventory data available.', style: TextStyle(color: Colors.black54, fontSize: 13)),
                      ),
                    )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  // ============================================
  // UI 2: MODE FORM INPUT 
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
                Text(_isEdit ? 'Edit Stok Air' : 'Tambah Stok Air', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1a1a1a))),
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
            
            if (!_isEdit) ...[
              const Text('Pilih Mesin', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF444444))),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(color: Colors.grey.shade50, border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(6)),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _selectedMachineId,
                    hint: const Text('Pilih Mesin...', style: TextStyle(fontSize: 13, color: Colors.grey)),
                    icon: const Icon(Icons.arrow_drop_down, color: Colors.black54),
                    items: _machines.map((m) {
                      return DropdownMenuItem<String>(
                        value: m['id'].toString(),
                        child: Text(m['name'].toString(), style: const TextStyle(fontSize: 14)),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedMachineId = val),
                  ),
                ),
              ),
              const SizedBox(height: 15),
            ] else ...[
              const Text('Nama Mesin', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF444444))),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                decoration: BoxDecoration(color: Colors.grey.shade200, border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(6)),
                child: Text(_selectedMachineName ?? '-', style: const TextStyle(fontSize: 14, color: Colors.black54, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 15),
            ],

            const Text('Volume Saat Ini (ml)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF444444))),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(color: Colors.grey.shade50, border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(6)),
              child: TextField(
                controller: _currentVolumeCtrl,
                keyboardType: TextInputType.number,
                style: const TextStyle(fontSize: 14),
                decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12), isDense: true),
              ),
            ),
            const SizedBox(height: 6),
            const Text('Masukan sisa air yang ada di galon saat ini', style: TextStyle(fontSize: 11, color: Colors.grey)),
            const SizedBox(height: 15),

            const Text('Initial Volume / Kapasitas Penuh (ml)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF444444))),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(color: Colors.grey.shade50, border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(6)),
              child: TextField(
                controller: _maxCapacityCtrl,
                keyboardType: TextInputType.number,
                style: const TextStyle(fontSize: 14),
                decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12), isDense: true),
              ),
            ),
            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1a56db), 
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))
                ),
                child: const Text('Simpan Data', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}