import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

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
  // CEK KETERSEDIAAN SLOT BERDASARKAN TANGGAL
  // ==========================================

  static Future<Map<String, dynamic>> checkSlotAvailability({
    required int storagePlaceId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final start = startDate.toIso8601String().split('T').first;
    final end = endDate.toIso8601String().split('T').first;

    final uri = Uri.parse(
      '$baseUrl/storage-places/$storagePlaceId/availability',
    ).replace(queryParameters: {
      'start_date': start,
      'end_date': end,
    });

    final response = await http.get(uri, headers: headers);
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
    XFile? photo,

    // Informasi metode pengiriman barang
    String deliveryMethod = 'self',
    String? pickupAddress,
    double? pickupLatitude,
    double? pickupLongitude,
    double? distanceKm,
    int deliveryFee = 0,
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

      // Metode serah terima dan biaya kurir
      'delivery_method': deliveryMethod,
      'delivery_fee': deliveryMethod == 'courier'
          ? deliveryFee.toString()
          : '0',
    });

    if (itemDescription != null) {
      request.fields['item_description'] = itemDescription;
    }

    if (estimatedWeight != null) {
      request.fields['estimated_weight'] = estimatedWeight.toString();
    }

    if (specialNotes != null) {
      request.fields['special_notes'] = specialNotes;
    }

    // Alamat dan koordinat hanya dikirim jika menggunakan kurir.
    if (deliveryMethod == 'courier') {
      if (pickupAddress != null && pickupAddress.trim().isNotEmpty) {
        request.fields['pickup_address'] = pickupAddress.trim();
      }

      if (pickupLatitude != null) {
        request.fields['pickup_latitude'] = pickupLatitude.toString();
      }

      if (pickupLongitude != null) {
        request.fields['pickup_longitude'] = pickupLongitude.toString();
      }

      if (distanceKm != null) {
        request.fields['distance_km'] = distanceKm.toStringAsFixed(2);
      }
    }

    if (photo != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
  'photo',
  await photo.readAsBytes(),
  filename: photo.name,
)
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
  // MENGUBAH KATA SANDI PENGGUNA
  // ==========================================

  static Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    if (token == null) {
      throw Exception(
        'Token tidak ditemukan. Silakan login kembali.',
      );
    }

    final response = await http.put(
      Uri.parse('$baseUrl/change-password'),
      headers: headers,
      body: jsonEncode({
        'current_password': currentPassword,
        'new_password': newPassword,
        'new_password_confirmation': newPasswordConfirmation,
      }),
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
  XFile? photo,
}) async {
  if (token == null) {
    throw Exception(
      'Token tidak ditemukan. Silakan login kembali.',
    );
  }

  final request = http.MultipartRequest(
    'POST',
    Uri.parse('$baseUrl/profile'),
  );

  request.headers.addAll({
    'Accept': 'application/json',
    'Authorization': 'Bearer $token',
  });

  // Menggunakan method spoofing untuk route PUT Laravel.
  request.fields['_method'] = 'PUT';

  request.fields['name'] = name;
  request.fields['email'] = email;
  request.fields['phone'] = phone ?? '';
  request.fields['address'] = address ?? '';

  // Mengirim foto jika pengguna memilih foto baru.
  if (photo != null) {
    request.files.add(
      http.MultipartFile.fromBytes(
        'photo',
        await photo.readAsBytes(),
        filename: photo.name,
      ),
    );
  }

  final streamedResponse = await request.send();

  final response = await http.Response.fromStream(
    streamedResponse,
  );

  final result = _handleResponse(response);

  // Memperbarui data pengguna dengan respons Laravel.
  if (result['data'] is Map) {
    user = {
      ...?user,
      ...Map<String, dynamic>.from(result['data']),
    };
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
  // MENGAMBIL RIWAYAT PENITIPAN PENYEDIA
  // ==========================================

  static Future<Map<String, dynamic>> getOwnerHistory() async {
    if (user == null || user!['id'] == null) {
      throw Exception(
        'Data penyedia belum tersedia. Silakan login kembali.',
      );
    }

    if (token == null) {
      throw Exception(
        'Token tidak ditemukan. Silakan login kembali.',
      );
    }

    final userId = user!['id'];

    final response = await http.get(
      Uri.parse('$baseUrl/owner-history/$userId'),
      headers: headers,
    );

    return _handleResponse(response);
  }

  // ==========================================
  // MENGAMBIL PERMOHONAN MASUK PENYEDIA
  // ==========================================

  static Future<Map<String, dynamic>> getIncomingRequests() async {
    if (user == null || user!['id'] == null) {
      throw Exception('Data penyedia belum tersedia. Silakan login kembali.');
    }

    if (token == null) {
      throw Exception('Token tidak ditemukan. Silakan login kembali.');
    }

    final userId = user!['id'];

    final response = await http.get(
      Uri.parse('$baseUrl/incoming-requests/$userId'),
      headers: headers,
    );

    return _handleResponse(response);
  }

  // ==========================================
  // CHECK-IN DAN CHECK-OUT OLEH PENYEDIA
  // ==========================================

  static Future<Map<String, dynamic>> updateOwnerRequestStatus({
    required int requestId,
    required String status,
  }) async {
    if (token == null) {
      throw Exception('Token tidak ditemukan. Silakan login kembali.');
    }

    if (!['checked_in', 'checked_out'].contains(status)) {
      throw Exception('Status penitipan tidak valid.');
    }

    final response = await http.patch(
      Uri.parse('$baseUrl/storage-requests/$requestId/status'),
      headers: headers,
      body: jsonEncode({
        'status': status,
      }),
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
