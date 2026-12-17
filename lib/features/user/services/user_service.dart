import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:watercharger/core/constants/api_endpoints.dart'; 
import 'package:shared_preferences/shared_preferences.dart'; // <-- Ganti FlutterSecureStorage dengan SharedPreferences[cite: 23]
import '../../../core/service_locator.dart'; 
import '../../auth/services/auth_service.dart';

class UserService {
  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    // Ambil token yang disimpan oleh AuthService di SharedPreferences
    String? token = prefs.getString('auth_token') ?? prefs.getString('admin_auth_token'); 
    
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token', 
    };
  }

  Future<Map<String, dynamic>> getDashboardData() async {
    try {
      final response = await http.get(
        Uri.parse(ApiEndpoints.userDashboard), 
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': jsonDecode(response.body), 
        };
      }
      return {'success': false, 'message': 'Gagal memuat data dashboard.'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  Future<Map<String, dynamic>> getTransactionHistory({String? status, String? search}) async {
    try {
      String queryParams = '';
      if (status != null || search != null) {
         queryParams = '?';
         if (status != null) queryParams += 'status=$status&';
         if (search != null) queryParams += 'search=$search';
      }

      final response = await http.get(
        Uri.parse('${ApiEndpoints.userHistory}$queryParams'), 
        headers: await _getHeaders(),
      );

      if (response.statusCode == 200) {
         return {
          'success': true,
          'data': jsonDecode(response.body), 
        };
      }
      return {'success': false, 'message': 'Gagal memuat riwayat transaksi.'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  Future<Map<String, dynamic>> initializePayment({
    required int price,
    required String volume,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiEndpoints.transaksiSimpan), 
        headers: await _getHeaders(),
        body: jsonEncode({
          'price': price,
          'volume': volume,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'snap_token': data['snap_token'] ?? '', 
          'order_id': data['order_id'] ?? '',
        };
      }
      return {'success': false, 'message': data['error'] ?? 'Gagal inisialisasi pembayaran.'};
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String phone,
    String? profilePicture,
  }) async {
    try {
      final userId = getIt<AuthService>().currentUser?['id'];

      Map<String, dynamic> bodyData = {
        'id': userId, 
        'name': name,
        'phone_number': phone,
      };

      if (profilePicture != null && profilePicture.isNotEmpty) {
        bodyData['profile_picture'] = profilePicture;
      }

      final response = await http.put(
        Uri.parse(ApiEndpoints.userProfileUpdate), 
        headers: await _getHeaders(),
        body: jsonEncode(bodyData),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
         return {'success': true, 'message': 'Profil berhasil diperbarui'};
      }
      return {'success': false, 'message': 'Gagal memperbarui profil'};
    } catch (e) {
      return {'success': false, 'message': 'Error Jaringan: Gagal nyambung ke server'};
    }
  }
}