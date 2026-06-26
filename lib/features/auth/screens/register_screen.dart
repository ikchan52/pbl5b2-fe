import 'package:flutter/material.dart';
import '../../../core/service_locator.dart';
import '../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  // --- JURUS GEMBOK FORM: Master key buat ngecek semua inputan ---
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  Future<void> _handleRegister() async {
    // 1. Cek validasi form (Email, Pass minimal 6, Nama)
    if (!_formKey.currentState!.validate()) {
      return; // Stop di sini kalau ada yang merah-merah bre
    }

    // 2. Cek kecocokan password
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Konfirmasi password tidak cocok!'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);

    final authService = getIt<AuthService>();
    final result = await authService.registerUser(
      name: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      password: _passwordController.text,
      passwordConfirmation: _confirmPasswordController.text,
    );

    setState(() => _isLoading = false);

    if (result['success']) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message']), backgroundColor: Colors.green),
        );
        Navigator.pop(context); // Kembali ke halaman Login
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message']), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE0F2F7), Colors.white],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxWidth: 450),
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 30, offset: const Offset(0, 8)),
                  ],
                ),
                // --- BUNGKUS PAKE FORM: Biar validator-nya aktif ---
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.arrow_back, size: 18, color: Color(0xFF555555)),
                            SizedBox(width: 8),
                            Text('Kembali', style: TextStyle(fontSize: 14, color: Color(0xFF555555))),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Center(
                        child: Text('Buat Akun Baru', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: Color(0xFF333333))),
                      ),
                      const SizedBox(height: 4),
                      const Center(
                        child: Text('Lengkapi data diri Anda untuk membuat akun', style: TextStyle(fontSize: 14, color: Color(0xFF777777))),
                      ),
                      const SizedBox(height: 25),

                      _buildInputLabel('Nama Lengkap'),
                      _buildTextField(
                        controller: _nameController, 
                        hintText: 'Masukkan nama lengkap', 
                        icon: Icons.person_outline,
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Nama gak boleh kosong bre!';
                          return null;
                        }
                      ),
                      const SizedBox(height: 15),

                      _buildInputLabel('Email'),
                      _buildTextField(
                        controller: _emailController, 
                        hintText: 'contoh@email.com', 
                        icon: Icons.email_outlined, 
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Email wajib diisi bre!';
                          // REGEX SAKTI: Cek format email standard
                          final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                          if (!emailRegex.hasMatch(value)) return 'Email lu gak valid, harus ada @-nya bre!';
                          return null;
                        }
                      ),
                      const SizedBox(height: 15),

                      _buildInputLabel('No. Telepon'),
                      _buildTextField(
                        controller: _phoneController, 
                        hintText: '08xxxxxxxxxx (Opsional)', 
                        icon: Icons.phone_outlined, 
                        keyboardType: TextInputType.phone,
                        validator: (value) => null // Opsional: gak perlu dicek bre
                      ),
                      const SizedBox(height: 15),

                      _buildInputLabel('Password'),
                      _buildPasswordField(
                        controller: _passwordController, 
                        hintText: 'Minimal 6 karakter', 
                        isConfirm: false,
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Password jangan kosong bre!';
                          if (value.length < 6) return 'Password minimal 6 karakter biar aman!';
                          return null;
                        }
                      ),
                      const SizedBox(height: 15),

                      _buildInputLabel('Konfirmasi Password'),
                      _buildPasswordField(
                        controller: _confirmPasswordController, 
                        hintText: 'Masukkan ulang password', 
                        isConfirm: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Konfirmasi dulu passwordnya bre!';
                          return null;
                        }
                      ),
                      const SizedBox(height: 25),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleRegister,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1D4ED8),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                          ),
                          child: _isLoading 
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Text('Daftar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                        ),
                      ),
                      const SizedBox(height: 25),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Sudah punya akun? ', style: TextStyle(fontSize: 14, color: Color(0xFF333333))),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: const Text('Masuk di sini', style: TextStyle(fontSize: 14, color: Color(0xFF2563EB), fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF444444))),
    );
  }

  // --- UPDATE: Sekarang nerima validator ---
  Widget _buildTextField({
    required TextEditingController controller, 
    required String hintText, 
    required IconData icon, 
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator, // Tempel validator-nya di sini
      style: const TextStyle(fontSize: 15),
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: Icon(icon, color: const Color(0xFFAAAAAA), size: 20),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFDDDDDD))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF1D4ED8))),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red, width: 2)),
      ),
    );
  }

  // --- UPDATE: Sekarang nerima validator ---
  Widget _buildPasswordField({
    required TextEditingController controller, 
    required String hintText, 
    required bool isConfirm,
    String? Function(String?)? validator,
  }) {
    bool obscure = isConfirm ? _obscureConfirmPassword : _obscurePassword;
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      validator: validator, // Tempel validator-nya di sini
      style: const TextStyle(fontSize: 15),
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFFAAAAAA), size: 20),
        suffixIcon: IconButton(
          icon: Icon(obscure ? Icons.visibility_off : Icons.visibility, color: const Color(0xFFAAAAAA), size: 20),
          onPressed: () => setState(() {
            if (isConfirm) {
              _obscureConfirmPassword = !_obscureConfirmPassword;
            } else {
              _obscurePassword = !_obscurePassword;
            }
          }),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFDDDDDD))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF1D4ED8))),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red, width: 2)),
      ),
    );
  }
}