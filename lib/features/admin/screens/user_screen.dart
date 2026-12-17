import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/admin_service.dart';
import 'main_layout.dart';
import 'package:watercharger/core/constants/api_endpoints.dart';

class UserScreen extends StatefulWidget {
  const UserScreen({super.key});

  @override
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  final AdminService _adminService = AdminService(); 
  List<dynamic> _users = [];
  bool _isLoading = true;

  // State buat toggle Form
  bool _isFormMode = false;
  bool _isEdit = false;
  String? _editId;

  // Controllers form
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    setState(() => _isLoading = true);
    final result = await _adminService.getUsers();
    
    if (mounted) {
      setState(() {
        if (result['success']) {
          _users = result['data'] is List ? result['data'] : (result['data']['data'] ?? []);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(result['message'] ?? 'Gagal menarik data user'),
            backgroundColor: Colors.red,
          ));
        }
        _isLoading = false;
      });
    }
  }

  // --- LOGIKA CRUD ---
  void _openForm({Map<String, dynamic>? data}) {
    setState(() {
      _isFormMode = true;
      if (data != null) {
        _isEdit = true;
        _editId = data['id'].toString();
        _nameCtrl.text = data['name']?.toString() ?? '';
        _emailCtrl.text = data['email']?.toString() ?? '';
        _phoneCtrl.text = data['phone_number']?.toString() ?? '';
        _passwordCtrl.clear(); 
      } else {
        _isEdit = false;
        _editId = null;
        _nameCtrl.clear();
        _emailCtrl.clear();
        _phoneCtrl.clear();
        _passwordCtrl.clear();
      }
    });
  }

  void _closeForm() {
    setState(() {
      _isFormMode = false;
      _isEdit = false;
      _editId = null;
    });
  }

  Future<void> _saveData() async {
    if (_nameCtrl.text.isEmpty || _emailCtrl.text.isEmpty || (!_isEdit && _passwordCtrl.text.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nama, Email, dan Password (untuk user baru) wajib diisi!')));
      return;
    }

    setState(() => _isLoading = true);
    Map<String, dynamic> body = {
      'name': _nameCtrl.text,
      'email': _emailCtrl.text,
      'phone_number': _phoneCtrl.text,
    };
    if (_passwordCtrl.text.isNotEmpty) body['password'] = _passwordCtrl.text;

    Map<String, dynamic> result;
    if (_isEdit) {
      result = await _adminService.updateUser(_editId!, body);
    } else {
      result = await _adminService.addUser(body);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(result['message'] ?? 'Berhasil disimpan'), 
        backgroundColor: result['success'] ? Colors.green : Colors.red
      ));
      if (result['success']) {
        _closeForm();
        _fetchUsers();
      } else {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _deleteData(String id) async {
    bool confirm = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Data?'),
        content: const Text('Yakin mau hapus akun user ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus', style: TextStyle(color: Colors.red))),
        ],
      ),
    ) ?? false;

    if (confirm) {
      setState(() => _isLoading = true);
      final result = await _adminService.deleteUser(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(result['message'] ?? 'Berhasil dihapus'), 
          backgroundColor: result['success'] ? Colors.green : Colors.red
        ));
        _fetchUsers();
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
                const Text('User Account', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF1a1a1a))),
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
                  columns: const [
                    DataColumn(label: Expanded(child: Text('No', textAlign: TextAlign.center))),
                    DataColumn(label: Expanded(child: Text('Foto', textAlign: TextAlign.center))),
                    DataColumn(label: Expanded(child: Text('Nama', textAlign: TextAlign.center))),
                    DataColumn(label: Expanded(child: Text('Email', textAlign: TextAlign.center))),
                    DataColumn(label: Expanded(child: Text('Telepon', textAlign: TextAlign.center))),
                    DataColumn(label: Expanded(child: Text('Aksi', textAlign: TextAlign.center))),
                  ],
                  rows: _users.isEmpty ? [
                    const DataRow(cells: [
                      DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey)))), 
                      DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey)))), 
                      DataCell(Center(child: Text('Belum ada data user', style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)))), 
                      DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey)))), 
                      DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey)))), 
                      DataCell(Center(child: Text('-', style: TextStyle(color: Colors.grey))))
                    ])
                  ] : _users.asMap().entries.map((entry) {
                    int index = entry.key + 1;
                    var u = entry.value;

                    String userName = u['name']?.toString().trim() ?? '';
                    
                    // FIX: Fallback pakai Icon Person bawaan biar sama persis kayak di profil user
                    Widget defaultAvatarWidget = const CircleAvatar(
                      backgroundColor: Color(0xFF1a1a1a),
                      radius: 15,
                      child: Icon(Icons.person, color: Colors.white, size: 18),
                    );

                    Widget fotoWidget;
                    String? imagePath = u['profile_picture'] ?? u['photo'] ?? u['avatar'] ?? u['image'] ?? u['profile_photo_url'];

                    if (imagePath != null && imagePath.toString().trim().isNotEmpty) {
                      String finalData = imagePath.toString().trim();
                      
                      if (finalData.startsWith('data:image') || (finalData.length > 200 && !finalData.startsWith('http'))) {
                        try {
                          String base64String = finalData.contains(',') ? finalData.split(',').last : finalData;
                          base64String = base64String.replaceAll(RegExp(r'\s+'), ''); 
                          
                          fotoWidget = ClipOval(
                            child: Image.memory(
                              base64Decode(base64String),
                              width: 30,
                              height: 30,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => defaultAvatarWidget, 
                            ),
                          );
                        } catch (e) {
                          fotoWidget = defaultAvatarWidget;
                        }
                      } else {
                        String url = finalData;
                        if (!url.startsWith('http')) {
                          String baseUrl = ApiEndpoints.baseApi.replaceAll(RegExp(r'/api$'), '');
                          url = url.startsWith('/') ? '$baseUrl$url' : '$baseUrl/$url';
                        }
                        
                        fotoWidget = ClipOval(
                          child: Image.network(
                            url,
                            width: 30,
                            height: 30,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => defaultAvatarWidget, 
                          ),
                        );
                      }
                    } else {
                      // Kalau database ngirim null atau '', langsung tampilin default icon person
                      fotoWidget = defaultAvatarWidget;
                    }

                    return DataRow(cells: [
                      DataCell(Center(child: Text(index.toString(), style: const TextStyle(color: Colors.grey)))),
                      DataCell(Center(child: fotoWidget)),
                      DataCell(Center(child: Text(userName.isEmpty ? '-' : userName, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1a1a1a))))),
                      DataCell(Center(child: Text(u['email']?.toString() ?? '-', textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF444444))))),
                      DataCell(Center(child: Text(u['phone_number']?.toString() ?? '-', textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF444444))))),
                      DataCell(Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue, size: 18), 
                              onPressed: () => _openForm(data: u), 
                              constraints: const BoxConstraints(), 
                              padding: EdgeInsets.zero
                            ),
                            const SizedBox(width: 15),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red, size: 18), 
                              onPressed: () => _deleteData(u['id'].toString()), 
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
                Text(_isEdit ? 'Edit Anggota' : 'Tambah Anggota', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1a1a1a))),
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
            
            const Text('Nama Lengkap', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF444444))),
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

            const Text('Email Address', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF444444))),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(color: Colors.grey.shade50, border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(6)),
              child: TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(fontSize: 14),
                decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12), isDense: true),
              ),
            ),
            const SizedBox(height: 15),

            const Text('Nomor Telepon', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF444444))),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(color: Colors.grey.shade50, border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(6)),
              child: TextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                style: const TextStyle(fontSize: 14),
                decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12), isDense: true),
              ),
            ),
            const SizedBox(height: 15),

            const Text('Password', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF444444))),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(color: Colors.grey.shade50, border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(6)),
              child: TextField(
                controller: _passwordCtrl,
                obscureText: true,
                style: const TextStyle(fontSize: 14),
                decoration: InputDecoration(
                  hintText: _isEdit ? '(Kosongkan jika tidak ingin ganti)' : '',
                  hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
                  border: InputBorder.none, 
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12), 
                  isDense: true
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
                child: const Text('Simpan', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}