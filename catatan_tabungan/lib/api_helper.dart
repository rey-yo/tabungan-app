import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiHelper {
  // ============================================================
  // PILIH BASE URL SESUAI KEBUTUHAN!
  // ============================================================
  // UNTUK ANDROID EMULATOR:
  final String baseUrl = 'http://192.168.149.38/api_tabungan/api.php';
  
  // UNTUK WEB / LOCALHOST:
  // final String baseUrl = 'http://localhost/api_tabungan/api.php';
  
  // UNTUK HP REAL + HOTSPOT:
  // final String baseUrl = 'http://192.168.43.146/api_tabungan/api.php';
  // ============================================================

  final Duration timeout = Duration(seconds: 30);

  Future<Map<String, dynamic>> register(String username, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl?action=register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'username': username,
              'password': password,
            }),
          )
          .timeout(timeout);
      return _parseResponse(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Koneksi gagal: $e'};
    }
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl?action=login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'username': username,
              'password': password,
            }),
          )
          .timeout(timeout);
      return _parseResponse(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Koneksi gagal: $e'};
    }
  }

  Future<int?> getUserId(String username) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl?action=getUserId&username=$username'),
          )
          .timeout(timeout);
      var data = _parseResponse(response.body);
      if (data['status'] == 'sukses' && data['data'] != null) {
        return data['data']['userId'] as int?;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>> insertTabungan(String nominal, String kategori, int userId) async {
    try {
      final response = await http
          .post(
            Uri.parse(baseUrl),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'nominal': nominal,
              'kategori': kategori,
              'userId': userId,
            }),
          )
          .timeout(timeout);
      return _parseResponse(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Koneksi gagal: $e'};
    }
  }

  Future<List<dynamic>> getTabunganByUser(int userId) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl?userId=$userId'),
          )
          .timeout(timeout);
      var data = _parseResponse(response.body);
      if (data['status'] == 'sukses') {
        return data['data'] ?? [];
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>> updateTabungan(int id, String nominal, String kategori) async {
    try {
      final response = await http
          .put(
            Uri.parse(baseUrl),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'id': id,
              'nominal': nominal,
              'kategori': kategori,
            }),
          )
          .timeout(timeout);
      return _parseResponse(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Koneksi gagal: $e'};
    }
  }

  Future<Map<String, dynamic>> deleteTabungan(int id) async {
    try {
      final response = await http
          .delete(
            Uri.parse('$baseUrl?id=$id'),
          )
          .timeout(timeout);
      return _parseResponse(response.body);
    } catch (e) {
      return {'status': 'error', 'message': 'Koneksi gagal: $e'};
    }
  }

  // ============================================================
  // FUNGSI PARSE RESPONSE (CEK VALID JSON)
  // ============================================================
  Map<String, dynamic> _parseResponse(String body) {
    String trimmed = body.trim();
    if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
      return jsonDecode(trimmed);
    } else {
      return {'status': 'error', 'message': 'Respon tidak valid: $trimmed'};
    }
  }
}