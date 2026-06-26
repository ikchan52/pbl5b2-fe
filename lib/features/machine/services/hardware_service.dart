import 'dart:convert';
import 'package:http/http.dart' as http;
// FIX: Jalur Absolute, anti nyasar!
import 'package:watercharger/core/constants/api_endpoints.dart'; 
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class HardwareService {
  final _storage = const FlutterSecureStorage();

  Future<Map<String, String>> _getHeaders() async {
    String? token = await _storage.read(key: 'admin_auth_token');
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token', 
    };
  }

  Future<Map<String, dynamic>> triggerAdminRefill({
    required String macAddress,
    required String refillCode,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiEndpoints.mesinAdminRefill), 
        headers: await _getHeaders(),
        body: jsonEncode({
          'mac_address': macAddress,
          'refill_code': refillCode, 
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': data['message'] ?? 'Refill berhasil, inventory direset.',
        };
      }
      
      return {
        'success': false,
        'message': data['message'] ?? 'Gagal melakukan refill.',
      };
    } catch (e) {
      return {
        'success': false, 
        'message': 'Terjadi kesalahan koneksi ke server: $e',
      };
    }
  }
}