import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// FIX: Jalur Absolute, anti nyasar!
import 'package:watercharger/core/constants/api_endpoints.dart'; 

class AdminService {
  final _storage = const FlutterSecureStorage();

  Future<Map<String, String>> _getHeaders() async {
    String? token = await _storage.read(key: 'admin_auth_token'); 
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>> getDashboardData() async {
    try {
      final response = await http.get(Uri.parse('${ApiEndpoints.baseApi}/admin/dashboard'), headers: await _getHeaders());
      if (response.statusCode == 200) return {'success': true, 'data': jsonDecode(response.body)};
      return {'success': false, 'message': 'Gagal memuat dashboard admin.'};
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> getMachines({String? search}) async {
    try {
      String queryParams = search != null ? '?search=$search' : '';
      final response = await http.get(Uri.parse('${ApiEndpoints.baseApi}/admin/machines$queryParams'), headers: await _getHeaders());
      if (response.statusCode == 200) return {'success': true, 'data': jsonDecode(response.body)};
      return {'success': false, 'message': 'Gagal memuat daftar mesin.'};
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> updateMachine(String id, Map<String, dynamic> data) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiEndpoints.baseApi}/admin/machines/$id'),
        headers: await _getHeaders(),
        body: jsonEncode(data),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> deleteMachine(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiEndpoints.baseApi}/admin/machines/$id'),
        headers: await _getHeaders(),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> getTransactions() async {
    try {
      final response = await http.get(Uri.parse('${ApiEndpoints.baseApi}/admin/transactions'), headers: await _getHeaders());
      if (response.statusCode == 200) return {'success': true, 'data': jsonDecode(response.body)};
      return {'success': false, 'message': 'Gagal memuat data transaksi.'};
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> getVouchers() async {
    try {
      final response = await http.get(Uri.parse('${ApiEndpoints.baseApi}/admin/vouchers'), headers: await _getHeaders());
      if (response.statusCode == 200) return {'success': true, 'data': jsonDecode(response.body)};
      return {'success': false, 'message': 'Gagal memuat data voucher.'};
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> getUsers({String? search}) async {
    try {
      String queryParams = search != null ? '?search=$search' : '';
      final response = await http.get(Uri.parse('${ApiEndpoints.baseApi}/admin/users$queryParams'), headers: await _getHeaders());
      if (response.statusCode == 200) return {'success': true, 'data': jsonDecode(response.body)};
      return {'success': false, 'message': 'Gagal memuat data pelanggan.'};
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> addUser(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiEndpoints.baseApi}/admin/users'),
        headers: await _getHeaders(),
        body: jsonEncode(data),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> updateUser(String id, Map<String, dynamic> data) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiEndpoints.baseApi}/admin/users/$id'),
        headers: await _getHeaders(),
        body: jsonEncode(data),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> deleteUser(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiEndpoints.baseApi}/admin/users/$id'),
        headers: await _getHeaders(),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> getWaterInventory() async {
    try {
      final response = await http.get(Uri.parse('${ApiEndpoints.baseApi}/admin/water_inventory'), headers: await _getHeaders());
      if (response.statusCode == 200) return {'success': true, 'data': jsonDecode(response.body)};
      return {'success': false, 'message': 'Gagal memuat data stok air.'};
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> addWaterInventory(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiEndpoints.baseApi}/admin/water_inventory'),
        headers: await _getHeaders(),
        body: jsonEncode(data),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> updateWaterInventory(String id, Map<String, dynamic> data) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiEndpoints.baseApi}/admin/water_inventory/$id'),
        headers: await _getHeaders(),
        body: jsonEncode(data),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> deleteWaterInventory(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiEndpoints.baseApi}/admin/water_inventory/$id'),
        headers: await _getHeaders(),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> getSystemLogs() async {
    try {
      final response = await http.get(Uri.parse('${ApiEndpoints.baseApi}/admin/logs'), headers: await _getHeaders());
      if (response.statusCode == 200) return {'success': true, 'data': jsonDecode(response.body)};
      return {'success': false, 'message': 'Gagal memuat system logs.'};
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  // --- TAMBAHAN BARU: Hapus System Logs ---
  Future<Map<String, dynamic>> clearSystemLogs() async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiEndpoints.baseApi}/admin/logs'),
        headers: await _getHeaders(),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> updateAdminProfile(String name, String password, String? profilePicture) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiEndpoints.baseApi}/admin/profile/update'),
        headers: await _getHeaders(),
        body: jsonEncode({
          'name': name, 
          'password': password,
          'profile_picture': profilePicture ?? ''
        }),
      );
      
      if (response.statusCode == 200) {
        await _storage.write(key: 'admin_name', value: name);
        if (profilePicture != null && profilePicture.isNotEmpty) {
           await _storage.write(key: 'admin_photo', value: profilePicture);
        }
        return {'success': true, 'data': jsonDecode(response.body)};
      }
      return {'success': false, 'message': 'Gagal memperbarui profil.'};
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }
}