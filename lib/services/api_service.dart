import 'dart:convert';
import 'package:http/http.dart' as http;
import 'storage_service.dart';

class ApiService {
  // Base URL sesuai screenshot Anda
  final String baseUrl = "https://freeapi.tahuaci.com/api";
  final StorageService _storageService = StorageService();

  // 1. REGISTER (Sesuai Screenshot)
  Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
  ) async {
    final url = Uri.parse("$baseUrl/register");

    try {
      final response = await http.post(
        url,
        body: {'name': name, 'email': email, 'password': password},
        // Header kadang diperlukan, tapi form-data default http package biasanya cukup
      );

      print("Register Response: ${response.body}"); // Debugging

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 || data['status'] == 'success') {
        // API ini mengembalikan token saat register, jadi bisa langsung login otomatis
        if (data['data'] != null) {
          String token = data['data']['token'];
          Map<String, dynamic> user = data['data']['user'];
          await _storageService.saveSession(token, user);
        }
        return {'success': true, 'message': data['message']};
      } else {
        // Menangani error validasi (misal email sudah ada)
        return {
          'success': false,
          'message': data['message'] ?? 'Register Gagal',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Koneksi Error: $e'};
    }
  }

  // 2. LOGIN (Asumsi Endpoint /login)
  Future<Map<String, dynamic>> login(String email, String password) async {
    final url = Uri.parse("$baseUrl/login");

    try {
      final response = await http.post(
        url,
        body: {'email': email, 'password': password},
      );

      print("Login Response: ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || data['status'] == 'success') {
        String token = data['data']['token'];
        Map<String, dynamic> user = data['data']['user'];

        // Simpan token ke HP
        await _storageService.saveSession(token, user);

        return {'success': true, 'message': 'Login Berhasil'};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Login Gagal'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Koneksi Error: $e'};
    }
  }

  // 3. GET ALL USERS (Asumsi Endpoint /users)
  // Catatan: Jika API tidak punya endpoint ini, function ini akan error/kosong.
  Future<List<dynamic>> getAllUsers() async {
    final url = Uri.parse("$baseUrl/users"); // Mencoba akses list user
    final token = await _storageService.getToken();

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token', // Mengirim token
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // Sesuaikan dengan struktur JSON API jika berbeda
        // Misal data['data'] berisi list user
        return data['data'] ?? [];
      }
    } catch (e) {
      print("Gagal ambil user: $e");
    }
    return []; // Return list kosong jika gagal
  }
}
