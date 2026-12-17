import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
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
  
  String? _base64Image;
  String _fileName = 'Tidak ada file yang dipilih';
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadCurrentProfile();
  }

  Future<void> _loadCurrentProfile() async {
    String? currentName = await _storage.read(key: 'admin_name');
    String? currentPhoto = await _storage.read(key: 'admin_photo');
    if (mounted) {
      setState(() {
        _nameController.text = (currentName != null && currentName.isNotEmpty) ? currentName : 'Admin';
        _base64Image = currentPhoto;
      });
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        final int originalSize = await image.length();
        if (originalSize > 2 * 1024 * 1024) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('Gagal! Ukuran foto lebih dari 2MB. Pilih foto lain yang ukurannya lebih kecil.'), 
              backgroundColor: Colors.red,
              duration: Duration(seconds: 3),
            ));
          }
          return;
        }

        CroppedFile? croppedFile = await ImageCropper().cropImage(
          sourcePath: image.path,
          aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1), 
          uiSettings: [
            AndroidUiSettings(
              toolbarTitle: 'Pangkas Foto',
              toolbarColor: const Color(0xFF2a2185),
              toolbarWidgetColor: Colors.white,
              initAspectRatio: CropAspectRatioPreset.square,
              lockAspectRatio: true,
              aspectRatioPresets: [CropAspectRatioPreset.square],
            ),
            IOSUiSettings(
              title: 'Pangkas Foto',
              aspectRatioLockEnabled: true,
              aspectRatioPresets: [CropAspectRatioPreset.square],
            ),
          ],
        );

        if (croppedFile != null) {
          final bytes = await croppedFile.readAsBytes();
          final base64String = base64Encode(bytes);
          
          setState(() {
            _base64Image = 'data:image/jpeg;base64,$base64String'; 
            _fileName = croppedFile.path.split('/').last; 
          });
        }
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
    
    final result = await _adminService.updateAdminProfile(
      _nameController.text,
      _passwordController.text,
      _base64Image,
    );

    if (mounted) {
      setState(() => _isLoading = false);
      if (result['success']) {
        // FIX: Simpan juga secara langsung ke FlutterSecureStorage agar sidebar (AdminMainLayout) langsung mendeteksi perubahan nama & foto
        await _storage.write(key: 'admin_name', value: _nameController.text);
        if (_base64Image != null && _base64Image!.isNotEmpty) {
          await _storage.write(key: 'admin_photo', value: _base64Image!);
        }

        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil berhasil diperbarui!'), backgroundColor: Colors.green));
        _passwordController.clear();
        _confirmPasswordController.clear();
        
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
                
                Center(
                  child: Container(
                    width: 80,
                    height: 80, 
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF2a2185), width: 2),
                      image: _base64Image != null && _base64Image!.startsWith('data:image')
                        ? DecorationImage(
                            image: MemoryImage(base64Decode(_base64Image!.split(',').last)), 
                            fit: BoxFit.cover
                          )
                        : null,
                    ),
                    child: (_base64Image == null || !_base64Image!.startsWith('data:image'))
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

                const Text('Ganti Foto Profil', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2d3748))),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _pickImage, 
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
                const Text('Maksimal 2MB', style: TextStyle(fontSize: 11, color: Color(0xFFa0aec0))),
                
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Divider(color: Color(0xFFE2E8F0), thickness: 1),
                ),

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