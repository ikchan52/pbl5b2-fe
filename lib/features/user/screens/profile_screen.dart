import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:path_provider/path_provider.dart'; 
import '../../../core/service_locator.dart';
import '../../auth/services/auth_service.dart';
import '../services/user_service.dart'; 

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onProfileUpdated;
  
  const ProfileScreen({super.key, this.onProfileUpdated});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _name = 'Loading...';
  String _email = 'Loading...';
  String _phone = '-';
  String _joinDate = 'Baru Bergabung';
  File? _profileImage;
  String? _profileNetImage; 
  bool _isGoogleUser = false; 
  bool _isLoadingSave = false; 
  
  OverlayEntry? _currentOverlay; 
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _currentOverlay?.remove();
    _currentOverlay = null;
    super.dispose();
  }

  String _formatDate(String dateStr) {
    try {
      DateTime parsedDate = DateTime.parse(dateStr).toLocal();
      List<String> bulan = [
        'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 
        'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
      ];
      return "${parsedDate.day.toString().padLeft(2, '0')} ${bulan[parsedDate.month - 1]} ${parsedDate.year}";
    } catch (e) {
      return dateStr.toString().split('T')[0];
    }
  }

  void _loadUserData() {
    final user = getIt<AuthService>().currentUser;
    if (user != null) {
      setState(() {
        _name = user['name'] ?? 'User';
        _email = user['email'] ?? '';
        _phone = (user['phone_number'] == null || user['phone_number'] == '') ? 'Belum diatur' : user['phone_number'];
        _isGoogleUser = user['password'] == 'google_oauth_no_password'; 
        
        if (user['created_at'] != null) {
           _joinDate = _formatDate(user['created_at'].toString());
        }

        if (user['profile_picture'] != null && user['profile_picture'].toString().isNotEmpty) {
          _profileNetImage = user['profile_picture'];
        }
        
        if (user['profile_picture_local'] != null) {
          final savedFile = File(user['profile_picture_local']);
          if (savedFile.existsSync()) {
            _profileImage = savedFile;
          } else {
            _profileImage = null; 
          }
        } else {
          _profileImage = null;
        }
      });
    }
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final int originalSize = await pickedFile.length();
      if ((originalSize / (1024 * 1024)) > 2) {
        if (mounted) {
          _showFrontSnackBar(context, 'Maksimal upload gambar 2MB ya', false);
        }
        return; 
      }
      
      CroppedFile? croppedFile = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1), 
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Pangkas Foto',
            toolbarColor: const Color(0xFF2563EB),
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
        final file = File(croppedFile.path);
        setState(() {
          _profileImage = file;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Profil Saya',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showEditProfileModal(context),
                  icon: const Icon(Icons.edit, color: Colors.white, size: 16),
                  label: const Text('Edit Profil', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF2563EB), Color(0xFFA855F7)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: const Color(0xFF2563EB).withOpacity(0.4), blurRadius: 25, offset: const Offset(0, 10), spreadRadius: -5)]
              ),
              child: Column(
                children: [
                  Container(
                    width: 100, height: 100, margin: const EdgeInsets.only(bottom: 15),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withOpacity(0.35), width: 4),
                      color: Colors.white.withOpacity(0.2),
                    ),
                    child: ClipOval(
                      child: _profileImage != null
                          ? Image.file(
                              _profileImage!, 
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => const Icon(Icons.person, size: 50, color: Colors.white),
                            )
                          : (_profileNetImage != null && _profileNetImage!.startsWith('http')
                              ? Image.network(
                                  _profileNetImage!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.person, size: 50, color: Colors.white),
                                )
                              : const Icon(Icons.person, size: 50, color: Colors.white)),
                    ),
                  ),
                  Text(_name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 5),
                  Text(_email, style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.9))),
                ],
              ),
            ),
            const SizedBox(height: 25),

            const Text('Informasi Pribadi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF4B5563))),
            const SizedBox(height: 15),

            Container(
              width: double.infinity, padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFF1F5F9)),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))]
              ),
              child: Column(
                children: [
                  _buildInfoItem(Icons.person_outline, 'Nama Lengkap', _name),
                  const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(color: Color(0xFFF1F5F9), height: 1)),
                  _buildInfoItem(Icons.email_outlined, 'Email', _email),
                  const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(color: Color(0xFFF1F5F9), height: 1)),
                  _buildInfoItem(Icons.phone_outlined, 'Nomor Telepon', _phone),
                  const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(color: Color(0xFFF1F5F9), height: 1)),
                  _buildInfoItem(Icons.calendar_today_outlined, 'Bergabung Sejak', _joinDate),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: const Color(0xFF94A3B8)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 13, color: Color(0xFF64748B), fontWeight: FontWeight.w500)),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
            ],
          ),
        ),
      ],
    );
  }

  void _showEditProfileModal(BuildContext context) {
    // FIX 0% KELEMAHAN: Pastikan state _isLoadingSave selalu di-reset ke false saat modal dibuka
    setState(() => _isLoadingSave = false);

    String initialPhone = _phone == 'Belum diatur' ? '' : _phone;
    
    TextEditingController nameController = TextEditingController.fromValue(
      TextEditingValue(text: _name, selection: TextSelection.collapsed(offset: _name.length))
    );
    TextEditingController phoneController = TextEditingController.fromValue(
      TextEditingValue(text: initialPhone, selection: TextSelection.collapsed(offset: initialPhone.length))
    );

    showDialog(
      context: context,
      barrierDismissible: !_isLoadingSave, 
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: StatefulBuilder(
            builder: (context, setModalState) {
              return SingleChildScrollView(
                child: Container(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 150,
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.topCenter,
                          children: [
                            Container(
                              height: 110,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(colors: [Color(0xFF2563EB), Color(0xFFA855F7)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                                borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
                              ),
                              child: Stack(
                                children: [
                                  const Center(child: Padding(padding: EdgeInsets.only(bottom: 20.0), child: Text('Edit Profil', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)))),
                                  Positioned(top: 10, right: 10, child: IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => _isLoadingSave ? null : Navigator.pop(context))),
                                ],
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              child: Stack(
                                children: [
                                  Container(
                                    width: 90, height: 90,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 4), color: Colors.white,
                                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 12, offset: const Offset(0, 4))]
                                    ),
                                    child: ClipOval(
                                      child: _profileImage != null
                                          ? Image.file(_profileImage!, fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.person, size: 42, color: Color(0xFF2563EB)))
                                          : (_profileNetImage != null && _profileNetImage!.startsWith('http')
                                              ? Image.network(_profileNetImage!, fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.person, size: 42, color: Color(0xFF2563EB)))
                                              : const Icon(Icons.person, size: 42, color: Color(0xFF2563EB))),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 0, right: 0,
                                    child: GestureDetector(
                                      onTap: () async {
                                        if (_isLoadingSave) return;
                                        await _pickImage();
                                        setModalState(() {});
                                      },
                                      child: Container(
                                        width: 32, height: 32,
                                        decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 6, offset: const Offset(0, 2))]),
                                        child: const Icon(Icons.camera_alt, size: 16, color: Color(0xFF2563EB)),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildInputLabel('Nama Lengkap'),
                            _buildTextField(nameController, enabled: !_isLoadingSave),
                            const SizedBox(height: 16),
                            _buildInputLabel('Nomor Telepon'),
                            _buildTextField(phoneController, hintText: 'Contoh: 0812xxxxxx', isNumber: true, enabled: !_isLoadingSave),
                            const SizedBox(height: 16),
                            _buildInputLabel('Email'),
                            TextField(
                              controller: TextEditingController(text: _email), readOnly: true,
                              decoration: InputDecoration(
                                filled: true, fillColor: const Color(0xFFF8FAFC), contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                              ),
                            ),
                            const SizedBox(height: 28),
                            
                            if (!_isGoogleUser) ...[
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: _isLoadingSave ? null : () {
                                    Navigator.pop(context);
                                    _showChangePasswordModal(context);
                                  },
                                  icon: const Icon(Icons.key, color: Color(0xFFF59E0B), size: 18),
                                  label: const Text('Ganti Password', style: TextStyle(color: Color(0xFFF59E0B), fontWeight: FontWeight.bold)),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 14), side: const BorderSide(color: Color(0xFFF59E0B)),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],

                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _isLoadingSave ? null : () async {
                                  String rawPhone = phoneController.text.trim();
                                  if (rawPhone.isNotEmpty && !RegExp(r'^[0-9]{10,15}$').hasMatch(rawPhone)) {
                                    _showFrontSnackBar(context, 'Nomor telepon hanya boleh angka (10-15 digit)!', false);
                                    return;
                                  }

                                  setModalState(() => _isLoadingSave = true);
                                  setState(() => _isLoadingSave = true); // Pastikan state utama ter-sync juga
                                  
                                  String finalPhone = rawPhone.isEmpty ? 'Belum diatur' : rawPhone;
                                  
                                  final authService = getIt<AuthService>();
                                  final user = authService.currentUser;
                                  
                                  if (user != null) {
                                    Map<String, dynamic> updatedData = {
                                      'name': nameController.text,
                                      'phone_number': finalPhone == 'Belum diatur' ? '' : finalPhone,
                                    };
                                    
                                    String? base64ImageToSend; 
                                    
                                    if (_profileImage != null) {
                                      if (user['profile_picture_local'] != _profileImage!.path) {
                                        try {
                                          final bytes = await _profileImage!.readAsBytes();
                                          base64ImageToSend = 'data:image/png;base64,${base64Encode(bytes)}';
                                        } catch (e) {}

                                        try {
                                          final String? oldPicPath = user['profile_picture_local'];
                                          if (oldPicPath != null && File(oldPicPath).existsSync()) {
                                            try { File(oldPicPath).deleteSync(); } catch (e) {}
                                          }

                                          final directory = await getApplicationDocumentsDirectory();
                                          final String fileExt = _profileImage!.path.split('.').last;
                                          final String timestamp = DateTime.now().millisecondsSinceEpoch.toString(); 
                                          final String newPath = '${directory.path}/profile_${user['email']}_$timestamp.$fileExt';
                                          
                                          final savedImage = await _profileImage!.copy(newPath);
                                          updatedData['profile_picture_local'] = savedImage.path;
                                        } catch (e) {
                                          updatedData['profile_picture_local'] = _profileImage!.path; 
                                        }
                                      } else {
                                        updatedData['profile_picture_local'] = _profileImage!.path;
                                      }
                                    }
                                    
                                    final apiResult = await getIt<UserService>().updateProfile(
                                      name: nameController.text, 
                                      phone: updatedData['phone_number'],
                                      profilePicture: base64ImageToSend, 
                                    );

                                    if (apiResult['success'] == false) {
                                      setModalState(() => _isLoadingSave = false);
                                      setState(() => _isLoadingSave = false); // Reset saat gagal
                                      if (context.mounted) {
                                        _showFrontSnackBar(context, apiResult['message'], false);
                                      }
                                      return;
                                    }

                                    if (base64ImageToSend != null) {
                                      updatedData['profile_picture'] = base64ImageToSend; 
                                    }

                                    await authService.updateUserSession(updatedData);
                                    
                                    setState(() { 
                                      _name = nameController.text; 
                                      _phone = finalPhone; 
                                      if (updatedData['profile_picture_local'] != null) {
                                        _profileImage = File(updatedData['profile_picture_local']);
                                      }
                                      if (updatedData['profile_picture'] != null) {
                                        _profileNetImage = updatedData['profile_picture'];
                                      }
                                    });
                                  }

                                  if (widget.onProfileUpdated != null) {
                                    widget.onProfileUpdated!();
                                  }

                                  if (context.mounted) {
                                    // FIX: Reset loading state dan tutup modal dengan aman
                                    setModalState(() => _isLoadingSave = false);
                                    setState(() => _isLoadingSave = false);
                                    _showFrontSnackBar(context, 'Profil berhasil diperbarui!', true);
                                    Navigator.pop(context);
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2563EB), padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0
                                ),
                                child: _isLoadingSave 
                                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                  : const Text('Simpan Perubahan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _showChangePasswordModal(BuildContext context) {
    final oldPasswordCtrl = TextEditingController();
    final newPasswordCtrl = TextEditingController();
    final confirmPasswordCtrl = TextEditingController();
    bool isChangingPassword = false;

    showDialog(
      context: context,
      barrierDismissible: false, 
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: StatefulBuilder(
            builder: (context, setModalState) {
              return SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Ganti Password', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                          GestureDetector(
                            onTap: () => isChangingPassword ? null : Navigator.pop(context), 
                            child: const Icon(Icons.close, color: Colors.grey)
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _buildInputLabel('Password Lama'),
                      _buildTextField(oldPasswordCtrl, isPassword: true, hintText: 'Masukkan password saat ini', enabled: !isChangingPassword),
                      const SizedBox(height: 16),
                      _buildInputLabel('Password Baru'),
                      _buildTextField(newPasswordCtrl, isPassword: true, hintText: 'Min. 6 karakter', enabled: !isChangingPassword),
                      const SizedBox(height: 16),
                      _buildInputLabel('Konfirmasi Password Baru'),
                      _buildTextField(confirmPasswordCtrl, isPassword: true, hintText: 'Ulangi password baru', enabled: !isChangingPassword),
                      const SizedBox(height: 28),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: isChangingPassword ? null : () async {
                            final oldPass = oldPasswordCtrl.text.trim();
                            final newPass = newPasswordCtrl.text.trim();
                            final confirmPass = confirmPasswordCtrl.text.trim();

                            if (oldPass.isEmpty || newPass.isEmpty || confirmPass.isEmpty) {
                              _showFrontSnackBar(context, 'Semua kolom password wajib diisi!', false);
                              return;
                            }

                            if (newPass.length < 6) {
                              _showFrontSnackBar(context, 'Password baru minimal 6 karakter!', false);
                              return;
                            }

                            if (newPass != confirmPass) {
                              _showFrontSnackBar(context, 'Konfirmasi password tidak cocok!', false);
                              return;
                            }

                            setModalState(() => isChangingPassword = true);

                            final authService = getIt<AuthService>();
                            final userId = authService.currentUser?['id'];

                            if (userId == null) {
                              setModalState(() => isChangingPassword = false);
                              _showFrontSnackBar(context, 'Sesi login tidak valid, silakan login ulang.', false);
                              return;
                            }

                            final result = await authService.changePassword(
                              oldPassword: oldPass,
                              newPassword: newPass,
                            );

                            setModalState(() => isChangingPassword = false);

                            if (context.mounted) {
                              if (result['success'] == true) {
                                _showFrontSnackBar(context, result['message'], true);
                                Navigator.pop(context); 
                              } else {
                                _showFrontSnackBar(context, result['message'], false);
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2563EB), padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0
                          ),
                          child: isChangingPassword 
                            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Text('Simpan Password Baru', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
          ),
        );
      },
    );
  }

  Widget _buildInputLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
    );
  }

  Widget _buildTextField(TextEditingController controller, {bool isPassword = false, String hintText = '', bool isNumber = false, bool enabled = true}) {
    return TextField(
      controller: controller, 
      obscureText: isPassword,
      enabled: enabled,
      keyboardType: isNumber ? TextInputType.phone : TextInputType.text,
      inputFormatters: isNumber
          ? [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(15),
            ]
          : null,
      decoration: InputDecoration(
        hintText: hintText, hintStyle: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2)),
      ),
    );
  }

  void _showFrontSnackBar(BuildContext context, String message, bool isSuccess) {
    _currentOverlay?.remove(); 
    _currentOverlay = null;
    
    final overlay = Overlay.of(context, rootOverlay: true);
    
    final OverlayEntry overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        bottom: MediaQuery.of(context).viewInsets.bottom + 40, 
        left: 20,
        right: 20,
        child: SafeArea(
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: isSuccess ? Colors.green : Colors.red,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))],
              ),
              child: Text(
                message,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );

    _currentOverlay = overlayEntry;
    overlay.insert(overlayEntry);
    
    Future.delayed(const Duration(seconds: 3), () {
      if (_currentOverlay == overlayEntry) {
        overlayEntry.remove();
        _currentOverlay = null;
      }
    });
  }
}