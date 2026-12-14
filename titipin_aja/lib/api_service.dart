
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class ApiService {
  // ==========================================
  // ALAMAT API LARAVEL
  // ==========================================

  static const String baseUrl = 'http://localhost:8000/api';

  // ==========================================
  // DATA LOGIN
  // ==========================================

  static String? token;
  static Map<String, dynamic>? user;

  // HEADER REQUEST API
  static Map<String, String> get headers => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  // ==========================================
  // HITUNG JARAK DAN ONGKIR KURIR
  // ==========================================

  static Future<Map<String, dynamic>> estimateCourier({
    required int storagePlaceId,
    required double customerLatitude,
    required double customerLongitude,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/courier/estimate'),
      headers: headers,
      body: jsonEncode({
        'storage_place_id': storagePlaceId,
        'customer_latitude': customerLatitude,
        'customer_longitude': customerLongitude,
      }),
    );

    return _handleResponse(response);
  }

  // ==========================================
  // REGISTER
  // ==========================================

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String role,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: headers,
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'role': role,
      }),
    );

    final result = _handleResponse(response);
    _saveLoginData(result);

    return result;
  }

  // ==========================================
  // LOGIN
  // ==========================================

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: headers,
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final result = _handleResponse(response);
    _saveLoginData(result);

    return result;
  }

  // ==========================================
  // SIMPAN TOKEN DAN DATA USER
  // ==========================================

  static void _saveLoginData(Map<String, dynamic> result) {
    final data = result['data'];

    if (data is Map) {
      token = data['token']?.toString();

      if (data['user'] is Map) {
        user = Map<String, dynamic>.from(data['user']);
      }
    }
  }

  // ==========================================
  // LOGOUT
  // ==========================================

  static Future<void> logout() async {
    if (token != null) {
      final response = await http.post(
        Uri.parse('$baseUrl/logout'),
        headers: headers,
      );

      _handleResponse(response);
    }

    token = null;
    user = null;
  }

  // ==========================================
  // AMBIL DATA TEMPAT PENYIMPANAN
  // ==========================================

  static Future<Map<String, dynamic>> getStoragePlaces() async {
    final response = await http.get(
      Uri.parse('$baseUrl/storage-places'),
      headers: headers,
    );

    return _handleResponse(response);
  }

  // ==========================================
  // AMBIL DATA SLOT PENYIMPANAN
  // ==========================================

  static Future<Map<String, dynamic>> getStorageSlots() async {
    final response = await http.get(
      Uri.parse('$baseUrl/storage-slots'),
      headers: headers,
    );

    return _handleResponse(response);
  }

  // ==========================================
  // SIMPAN PENGAJUAN PENITIPAN BARANG
  // ==========================================

  static Future<Map<String, dynamic>> createStorageRequest({
    required int storagePlaceId,
    required int storageSlotId,
    required String itemName,
    required String itemCategory,
    required int quantity,
    required DateTime startDate,
    required DateTime endDate,
    String? itemDescription,
    double? estimatedWeight,
    String? specialNotes,
    File? photo,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/storage-requests'),
    );

    request.headers.addAll({
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    });

    request.fields.addAll({
      'storage_place_id': storagePlaceId.toString(),
      'storage_slot_id': storageSlotId.toString(),
      'item_name': itemName,
      'item_category': itemCategory,
      'quantity': quantity.toString(),
      'start_date': startDate.toIso8601String().split('T')[0],
      'end_date': endDate.toIso8601String().split('T')[0],
    });

    if (itemDescription != null) {
      request.fields['item_description'] = itemDescription;
    }

    if (estimatedWeight != null) {
      request.fields['estimated_weight'] =
          estimatedWeight.toString();
    }

    if (specialNotes != null) {
      request.fields['special_notes'] = specialNotes;
    }

    if (photo != null) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'photo',
          photo.path,
        ),
      );
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(
      streamedResponse,
    );

    return _handleResponse(response);
  }

  // ==========================================
  // MEMBUAT TAGIHAN PEMBAYARAN QRIS
  // ==========================================

  static Future<Map<String, dynamic>> createPayment({
    required int storageRequestId,
  }) async {
    final response = await http.post(
      Uri.parse(
        '$baseUrl/storage-requests/$storageRequestId/payment',
      ),
      headers: headers,
      body: jsonEncode({
        'payment_method': 'qris',
      }),
    );

    return _handleResponse(response);
  }

  // ==========================================
  // MENGAMBIL DETAIL PEMBAYARAN
  // ==========================================

  static Future<Map<String, dynamic>> getPayment({
    required int paymentId,
  }) async {
    final response = await http.get(
      Uri.parse('$baseUrl/payments/$paymentId'),
      headers: headers,
    );

    return _handleResponse(response);
  }

  // ==========================================
  // SIMULASI PEMBAYARAN BERHASIL
  // KHUSUS DEVELOPMENT
  // ==========================================

  static Future<Map<String, dynamic>> simulatePaymentSuccess({
    required int paymentId,
  }) async {
    final response = await http.post(
      Uri.parse(
        '$baseUrl/payments/$paymentId/simulate-success',
      ),
      headers: headers,
    );

    return _handleResponse(response);
  }


  // ==========================================
  // MEMPERBARUI PROFIL PENGGUNA
  // ==========================================

  static Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String email,
    String? phone,
    String? address,
  }) async {
    if (token == null) {
      throw Exception('Token tidak ditemukan. Silakan login kembali.');
    }

    final response = await http.put(
      Uri.parse('$baseUrl/profile'),
      headers: headers,
      body: jsonEncode({
        'name': name,
        'email': email,
        'phone': phone,
        'address': address,
      }),
    );

    final result = _handleResponse(response);

    // Memperbarui data user di aplikasi
    if (result['data'] is Map) {
      user = Map<String, dynamic>.from(result['data']);
    }

    return result;
  }

  // ==========================================
  // MENGAMBIL RIWAYAT PENITIPAN PELANGGAN
  // ==========================================

  static Future<Map<String, dynamic>> getMyRequests() async {
    if (user == null || user!['id'] == null) {
      throw Exception('Data pengguna belum tersedia. Silakan login kembali.');
    }

    final userId = user!['id'];

    final response = await http.get(
      Uri.parse('$baseUrl/my-requests/$userId'),
      headers: headers,
    );

    return _handleResponse(response);
  }

  // ==========================================
  // PERIKSA RESPONS LARAVEL
  // ==========================================

  static Map<String, dynamic> _handleResponse(
    http.Response response,
  ) {
    dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw Exception(
        'Respons server tidak valid. '
        'Kode HTTP: ${response.statusCode}',
      );
    }

    final data = decoded is Map<String, dynamic>
        ? decoded
        : <String, dynamic>{};

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return data;
    }

    final message = data['message'] ??
        'Terjadi kesalahan pada server.';

    throw Exception(message);
  }
}
