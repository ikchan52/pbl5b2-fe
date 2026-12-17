import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:watercharger/core/constants/api_endpoints.dart'; 

class AdminService {
  
  Future<Map<String, String>?> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('admin_auth_token'); 
    
    if (token == null || token.isEmpty) {
      return null; 
    }

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>> getDashboardData() async {
    try {
      final headers = await _getHeaders();
      if (headers == null) return {'success': false, 'message': 'Unauthorized'};

      final response = await http.get(Uri.parse(ApiEndpoints.adminDashboard), headers: headers);
      if (response.statusCode == 200) return {'success': true, 'data': jsonDecode(response.body)};
      return {'success': false, 'message': 'Gagal memuat dashboard admin.'};
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> getMachines({String? search}) async {
    try {
      final headers = await _getHeaders();
      if (headers == null) return {'success': false, 'message': 'Unauthorized'};

      String queryParams = search != null ? '?search=$search' : '';
      final response = await http.get(Uri.parse('${ApiEndpoints.adminMachines}$queryParams'), headers: headers);
      
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        List<dynamic> machineList = [];
        if (decoded is Map && decoded.containsKey('data')) {
          machineList = decoded['data'] is List ? decoded['data'] : [];
        } else if (decoded is List) {
          machineList = decoded;
        }
        return {'success': true, 'data': machineList};
      }
      return {'success': false, 'message': 'Gagal memuat daftar mesin.'};
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> updateMachine(String id, Map<String, dynamic> data) async {
    try {
      final headers = await _getHeaders();
      if (headers == null) return {'success': false, 'message': 'Unauthorized'};

      final response = await http.put(
        Uri.parse('${ApiEndpoints.adminMachines}/$id'),
        headers: headers,
        body: jsonEncode(data),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> deleteMachine(String id) async {
    try {
      final headers = await _getHeaders();
      if (headers == null) return {'success': false, 'message': 'Unauthorized'};

      final response = await http.delete(
        Uri.parse('${ApiEndpoints.adminMachines}/$id'),
        headers: headers,
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> getTransactions() async {
    try {
      final headers = await _getHeaders();
      if (headers == null) return {'success': false, 'message': 'Unauthorized'};

      final response = await http.get(Uri.parse(ApiEndpoints.adminTransactions), headers: headers);
      if (response.statusCode == 200) return {'success': true, 'data': jsonDecode(response.body)};
      return {'success': false, 'message': 'Gagal memuat data transaksi.'};
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> getVouchers() async {
    try {
      final headers = await _getHeaders();
      if (headers == null) return {'success': false, 'message': 'Unauthorized'};

      final response = await http.get(Uri.parse(ApiEndpoints.adminVouchers), headers: headers);
      if (response.statusCode == 200) return {'success': true, 'data': jsonDecode(response.body)};
      return {'success': false, 'message': 'Gagal memuat data voucher.'};
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> getUsers({String? search}) async {
    try {
      final headers = await _getHeaders();
      if (headers == null) return {'success': false, 'message': 'Unauthorized'};

      String queryParams = search != null ? '?search=$search' : '';
      final response = await http.get(Uri.parse('${ApiEndpoints.adminUsers}$queryParams'), headers: headers);
      if (response.statusCode == 200) return {'success': true, 'data': jsonDecode(response.body)};
      return {'success': false, 'message': 'Gagal memuat data pelanggan.'};
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> addUser(Map<String, dynamic> data) async {
    try {
      final headers = await _getHeaders();
      if (headers == null) return {'success': false, 'message': 'Unauthorized'};

      final response = await http.post(
        Uri.parse(ApiEndpoints.adminUsers),
        headers: headers,
        body: jsonEncode(data),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> updateUser(String id, Map<String, dynamic> data) async {
    try {
      final headers = await _getHeaders();
      if (headers == null) return {'success': false, 'message': 'Unauthorized'};

      final response = await http.put(
        Uri.parse('${ApiEndpoints.adminUsers}/$id'),
        headers: headers,
        body: jsonEncode(data),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> deleteUser(String id) async {
    try {
      final headers = await _getHeaders();
      if (headers == null) return {'success': false, 'message': 'Unauthorized'};

      final response = await http.delete(
        Uri.parse('${ApiEndpoints.adminUsers}/$id'),
        headers: headers,
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> getWaterInventory() async {
    try {
      final headers = await _getHeaders();
      if (headers == null) return {'success': false, 'message': 'Unauthorized'};

      final response = await http.get(Uri.parse(ApiEndpoints.adminWaterInventory), headers: headers);
      if (response.statusCode == 200) return {'success': true, 'data': jsonDecode(response.body)};
      return {'success': false, 'message': 'Gagal memuat data stok air.'};
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> addWaterInventory(Map<String, dynamic> data) async {
    try {
      final headers = await _getHeaders();
      if (headers == null) return {'success': false, 'message': 'Unauthorized'};

      final response = await http.post(
        Uri.parse(ApiEndpoints.adminWaterInventory),
        headers: headers,
        body: jsonEncode(data),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> updateWaterInventory(String id, Map<String, dynamic> data) async {
    try {
      final headers = await _getHeaders();
      if (headers == null) return {'success': false, 'message': 'Unauthorized'};

      final response = await http.put(
        Uri.parse('${ApiEndpoints.adminWaterInventory}/$id'),
        headers: headers,
        body: jsonEncode(data),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> deleteWaterInventory(String id) async {
    try {
      final headers = await _getHeaders();
      if (headers == null) return {'success': false, 'message': 'Unauthorized'};

      final response = await http.delete(
        Uri.parse('${ApiEndpoints.adminWaterInventory}/$id'),
        headers: headers,
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> getSystemLogs() async {
    try {
      final headers = await _getHeaders();
      if (headers == null) return {'success': false, 'message': 'Unauthorized'};

      final response = await http.get(Uri.parse(ApiEndpoints.adminLogs), headers: headers);
      if (response.statusCode == 200) return {'success': true, 'data': jsonDecode(response.body)};
      return {'success': false, 'message': 'Gagal memuat system logs.'};
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> clearSystemLogs() async {
    try {
      final headers = await _getHeaders();
      if (headers == null) return {'success': false, 'message': 'Unauthorized'};

      final response = await http.delete(
        Uri.parse(ApiEndpoints.adminLogs),
        headers: headers,
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }

  Future<Map<String, dynamic>> updateAdminProfile(String name, String password, String? profilePicture) async {
    try {
      final headers = await _getHeaders();
      if (headers == null) return {'success': false, 'message': 'Unauthorized'};

      final prefs = await SharedPreferences.getInstance();
      final sessionData = prefs.getString('user_session');
      int adminId = 1; 
      
      if (sessionData != null) {
        final user = jsonDecode(sessionData);
        adminId = user['id'] ?? 1;
      }

      final response = await http.post(
        Uri.parse('${ApiEndpoints.baseApi}/admin/profile/update'), 
        headers: headers,
        body: jsonEncode({
          'id': adminId,
          'name': name, 
          'password': password,
          'profile_picture': profilePicture ?? ''
        }),
      );
      
      if (response.statusCode == 200) {
        await prefs.setString('admin_name', name);
        if (profilePicture != null && profilePicture.isNotEmpty) {
           await prefs.setString('admin_photo', profilePicture);
        }
        return {'success': true, 'data': jsonDecode(response.body)};
      }
      return {'success': false, 'message': 'Gagal memperbarui profil.'};
    } catch (e) {
      return {'success': false, 'message': 'Error koneksi: $e'};
    }
  }
}