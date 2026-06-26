import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import '../services/admin_service.dart';
import 'main_layout.dart';
import '../../../core/routes/app_routes.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AdminService _adminService = AdminService();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  
  bool _isLoading = false;
  
  // State untuk Foto Profil
  String? _base64Image;
  String _fileName = 'Tidak ada file yang dipilih';
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadCurrentProfile();
  }

  // Tarik nama dari Storage biar pas buka ga selalu kosong
  Future<void> _loadCurrentProfile() async {
    String? currentName = await _storage.read(key: 'admin_name');
    if (currentName != null && mounted) {
      setState(() {
        _nameController.text = currentName;
      });
    } else {
      _nameController.text = 'Admin'; // Default fallback
    }
  }

  // Fungsi buka galeri HP
  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 50);
      if (image != null) {
        final bytes = await image.readAsBytes();
        final base64String = base64Encode(bytes);
        
        setState(() {
          // Format standar URI biar bisa dibaca web/app dengan gampang
          _base64Image = 'data:image/jpeg;base64,$base64String'; 
          _fileName = image.name;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal membuka galeri foto!'), backgroundColor: Colors.red));
    }
  }

  Future<void> _simpanPerubahan() async {
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Konfirmasi password tidak cocok!'), backgroundColor: Colors.red));
      return;
    }

    setState(() => _isLoading = true);
    
    // Lempar Base64 foto ke API
    final result = await _adminService.updateAdminProfile(
      _nameController.text,
      _passwordController.text,
      _base64Image,
    );

    if (mounted) {
      setState(() => _isLoading = false);
      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil berhasil diperbarui!'), backgroundColor: Colors.green));
        _passwordController.clear();
        _confirmPasswordController.clear();
        // Langsung lempar ke Dashboard biar keliatan hasil perubahannya
        Navigator.pushReplacementNamed(context, AppRoutes.adminDashboard);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message']), backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminMainLayout(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 15, offset: const Offset(0, 5))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Edit Profil Admin', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF2d3748))),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.grey, size: 24),
                      onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.adminDashboard),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(color: Color(0xFFE2E8F0), thickness: 1),
                ),
                
                // --- PREVIEW FOTO PROFIL ---
                Center(
                  child: Container(
                    width: 80,
                    height: 80, // Dijadiin bulat 80x80 biar cakep preview-nya
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF2a2185), width: 2),
                      image: _base64Image != null 
                        ? DecorationImage(
                            image: MemoryImage(base64Decode(_base64Image!.split(',').last)), 
                            fit: BoxFit.cover
                          )
                        : null,
                    ),
                    child: _base64Image == null 
                      ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.image_not_supported, size: 20, color: Colors.green),
                            SizedBox(height: 2),
                            Text('Profile', style: TextStyle(color: Color(0xFF2a2185), fontSize: 12, fontWeight: FontWeight.w500)),
                          ],
                        )
                      : null,
                  ),
                ),
                const SizedBox(height: 25),

                // --- FORM NAMA LENGKAP ---
                const Text('Nama Lengkap', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2d3748))),
                const SizedBox(height: 8),
                SizedBox(
                  height: 40,
                  child: TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
                    ),
                    style: const TextStyle(fontSize: 14, color: Color(0xFF4a5568)),
                  ),
                ),
                const SizedBox(height: 20),

                // --- FORM GANTI FOTO PROFIL (Sekarang bisa diklik!) ---
                const Text('Ganti Foto Profil', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2d3748))),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _pickImage, // FIX: Fungsi buka galeri dipanggil di sini
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFFf8f9fa),
                            border: Border(right: BorderSide(color: Colors.grey.shade300)),
                            borderRadius: const BorderRadius.only(topLeft: Radius.circular(5), bottomLeft: Radius.circular(5)),
                          ),
                          child: const Text('Pilih File', style: TextStyle(fontSize: 13, color: Color(0xFF4a5568), fontWeight: FontWeight.bold)),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(_fileName, style: const TextStyle(fontSize: 13, color: Color(0xFF4a5568)), overflow: TextOverflow.ellipsis),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                const Text('Maksimal 2MB (JPG, PNG)', style: TextStyle(fontSize: 11, color: Color(0xFFa0aec0))),
                
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Divider(color: Color(0xFFE2E8F0), thickness: 1),
                ),

                // --- FORM GANTI PASSWORD ---
                const Text('Ganti Password (Opsional)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blue)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 40,
                  child: TextField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      hintText: 'Password Baru',
                      hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
                    ),
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 40,
                  child: TextField(
                    controller: _confirmPasswordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      hintText: 'Konfirmasi Password',
                      hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
                    ),
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
                const SizedBox(height: 30),

                // --- TOMBOL BATAL & SIMPAN ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.adminDashboard),
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFFf8f9fa),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                      child: const Text('Batal', style: TextStyle(color: Colors.black, fontSize: 14, fontWeight: FontWeight.bold)),
                    ),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _simpanPerubahan,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2a2185),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        elevation: 0,
                      ),
                      child: _isLoading 
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('Simpan Perubahan', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}