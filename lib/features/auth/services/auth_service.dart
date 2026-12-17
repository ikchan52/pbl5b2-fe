import 'package:google_sign_in/google_sign_in.dart';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:watercharger/core/constants/api_endpoints.dart'; 

class AuthService {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  Map<String, dynamic>? currentUser;

  // FIX: Fungsi baru untuk mengambil token JWT yang dibutuhkan oleh screen lain
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  Future<void> _saveUserSession(Map<String, dynamic> user, {String? token}) async {
    final prefs = await SharedPreferences.getInstance();
    
    user.remove('profile_picture_local'); 

    final savedLocalPic = prefs.getString('profile_pic_${user['email']}');
    if (savedLocalPic != null && File(savedLocalPic).existsSync()) {
      user['profile_picture_local'] = savedLocalPic;
    }

    await prefs.setString('user_session', jsonEncode(user));
    currentUser = user;

    if (token != null && token.isNotEmpty) {
      await prefs.setString('auth_token', token);      
      await prefs.setString('admin_auth_token', token); 
    }

    if (user['role'] == 'admin') {
      await prefs.setString('admin_name', user['name'] ?? 'Admin');
      if (user['profile_picture'] != null && user['profile_picture'].toString().isNotEmpty) {
        await prefs.setString('admin_photo', user['profile_picture']);
      }
    }
  }

  Future<void> updateUserSession(Map<String, dynamic> updatedData) async {
    if (currentUser != null) {
      currentUser!.addAll(updatedData);
      final prefs = await SharedPreferences.getInstance();
      
      if (updatedData['profile_picture_local'] != null) {
        await prefs.setString('profile_pic_${currentUser!['email']}', updatedData['profile_picture_local']);
      }
      
      await prefs.setString('user_session', jsonEncode(currentUser));
    }
  }

  Future<bool> checkLoginStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final sessionData = prefs.getString('user_session');
      
      if (sessionData != null) {
        currentUser = jsonDecode(sessionData);
        
        final savedLocalPic = prefs.getString('profile_pic_${currentUser!['email']}');
        
        if (savedLocalPic != null && File(savedLocalPic).existsSync()) {
          currentUser!['profile_picture_local'] = savedLocalPic;
        } else {
          currentUser!.remove('profile_picture_local');
        }

        return true; 
      }
      return false; 
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, dynamic>> loginUser({
    required String email, 
    required String password
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiEndpoints.login), 
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email, 
          'password': password
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        await _saveUserSession(data['user'], token: data['token']);
        return {'success': true, 'message': 'Login Berhasil!', 'user': data['user']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Email atau password salah!'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan server: $e'};
    }
  }

  Future<Map<String, dynamic>> registerUser({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiEndpoints.register), 
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'phone_number': phone,
          'password': password, 
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final prefs = await SharedPreferences.getInstance();
        final oldPic = prefs.getString('profile_pic_$email');
        if (oldPic != null) {
          try { File(oldPic).deleteSync(); } catch (e) {}
          await prefs.remove('profile_pic_$email');
        }
        return {'success': true, 'message': 'Akun berhasil dibuat! Silakan masuk.'};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Gagal membuat akun.'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Gagal terhubung ke server: $e'};
    }
  }

  Future<Map<String, dynamic>> loginWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        return {'success': false, 'message': 'Login Google dibatalkan.'};
      }

      final response = await http.post(
        Uri.parse(ApiEndpoints.loginGoogle), 
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': googleUser.displayName ?? 'User Google',
          'email': googleUser.email,
          'profile_picture': googleUser.photoUrl ?? '', 
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        if (data['is_new_user'] == true) {
          final prefs = await SharedPreferences.getInstance();
          final oldPic = prefs.getString('profile_pic_${googleUser.email}');
          if (oldPic != null) {
            try { File(oldPic).deleteSync(); } catch (e) {}
            await prefs.remove('profile_pic_${googleUser.email}');
          }
        }
        
        await _saveUserSession(data['user'], token: data['token']);
        return {'success': true, 'message': 'Login Google Berhasil!', 'user': data['user']};
      } else {
        await _googleSignIn.signOut();
        return {'success': false, 'message': data['message'] ?? 'Login Google gagal.'};
      }
      
    } catch (e) {
      await _googleSignIn.signOut(); 
      return {'success': false, 'message': 'Gagal terhubung ke layanan Google: $e'};
    }
  }

  Future<Map<String, dynamic>> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      // FIX: Gunakan getToken() agar token valid terbaca
      String? token = await getToken(); 

      Map<String, String> headers = {'Content-Type': 'application/json'};
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await http.put(
        Uri.parse('${ApiEndpoints.baseApi}/user/change-password'),
        headers: headers,
        body: jsonEncode({
          'old_password': oldPassword,
          'new_password': newPassword,
        }),
      );
      
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Kesalahan jaringan: $e'};
    }
  }

  Future<void> logout() async {
    currentUser = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_session'); 
      // FIX: Hapus auth_token secara eksplisit
      await prefs.remove('auth_token'); 
      await prefs.remove('admin_auth_token');
      await prefs.remove('admin_name');
      await prefs.remove('admin_photo');
      
      await _googleSignIn.signOut();
    } catch (e) {
    }
  }
}