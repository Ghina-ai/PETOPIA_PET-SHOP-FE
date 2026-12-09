import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiServices {
  static const String _baseUrl = "https://petopia-pet-shop-be-xl33.vercel.app/api/v1";
  static const String _tokenKey = "token-flutter";

  // MENYIMPAN TOKEN
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  // MENGAMBIL TOKEN
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // MENGHAPUS TOKEN
  static Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  // LOGOUT
  static Future<void> logout() async {
    await removeToken();
  }

  // HEADER
  static Future<Map<String, String>> _headers() async {
    final token = await getToken();

    return {
      "Content-Type": "application/json",
      "Accept": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };
  }

  // HANDLE RESPONSE
  static dynamic _handleResponse(http.Response response) {
    dynamic body;

    try {
      body = response.body.isNotEmpty ? jsonDecode(response.body) : null;
    } catch (e) {
      debugPrint('STATUS CODE: ${response.statusCode}');
      debugPrint('RESPONSE SERVER: ${response.body}');

      throw Exception(
        'Server mengirim respons bukan JSON. '
        'Status: ${response.statusCode}.',
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }

    if (body is Map) {
      throw Exception(body['message'] ?? 'Terjadi kesalahan');
    }

    throw Exception('Terjadi kesalahan pada server');
  }

  // GET
  static Future<dynamic> get(String endpoint) async {
    final response = await http
        .get(Uri.parse("$_baseUrl$endpoint"), headers: await _headers())
        .timeout(const Duration(seconds: 20));

    return _handleResponse(response);
  }

  // POST JSON
  static Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final response = await http.post(
      Uri.parse("$_baseUrl$endpoint"),
      headers: await _headers(),
      body: jsonEncode(data),
    );

    return _handleResponse(response);
  }

  // PATCH
  static Future<dynamic> patch(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final response = await http.patch(
      Uri.parse("$_baseUrl$endpoint"),
      headers: await _headers(),
      body: jsonEncode(data),
    );

    return _handleResponse(response);
  }

  // DELETE
  static Future<dynamic> delete(String endpoint) async {
    final response = await http.delete(
      Uri.parse("$_baseUrl$endpoint"),
      headers: await _headers(),
    );

    return _handleResponse(response);
  }

  // UPLOAD IMAGE
  static Future<dynamic> uploadImage(
    String endpoint,
    Map<String, dynamic> data,
    Uint8List imageBytes,
    String imageName,
  ) async {
    final token = await getToken();
    final extension = imageName.split('.').last.toLowerCase();

    MediaType contentType;

    switch (extension) {
      case 'jpg':
      case 'jpeg':
        contentType = MediaType('image', 'jpeg');
        break;
      case 'png':
        contentType = MediaType('image', 'png');
        break;
      case 'webp':
        contentType = MediaType('image', 'webp');
        break;
      default:
        throw Exception('Format gambar tidak didukung');
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse("$_baseUrl$endpoint"),
    );

    request.headers.addAll({
      "Accept": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    });

    data.forEach((key, value) {
      if (value != null) {
        request.fields[key] = value.toString();
      }
    });

    request.files.add(
      http.MultipartFile.fromBytes(
        'image',
        imageBytes,
        filename: imageName,
        contentType: contentType,
      ),
    );

    final streamedResponse = await request.send().timeout(
      const Duration(seconds: 30),
    );

    final response = await http.Response.fromStream(streamedResponse);

    debugPrint('STATUS: ${response.statusCode}');
    debugPrint('BODY: ${response.body}');

    return _handleResponse(response);
  }

  // MENGAMBIL USER ID DARI TOKEN
  static Future<int> getUserIdFromToken() async {
    final token = await getToken();

    if (token == null) {
      throw Exception("Token tidak ditemukan. Silakan login.");
    }

    final parts = token.split('.');

    if (parts.length != 3) {
      throw Exception("Format token tidak valid");
    }

    final payload = jsonDecode(
      utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
    );

    final id = payload['id'];

    if (id is int) return id;

    if (id is String) {
      final parsedId = int.tryParse(id);
      if (parsedId != null) return parsedId;
    }

    throw Exception("User ID tidak ditemukan");
  }

  // MENGAMBIL DATA USER DARI TOKEN
  static Future<Map<String, dynamic>> getUserFromToken() async {
    final token = await getToken();

    if (token == null) {
      throw Exception("Token tidak ditemukan. Silakan login.");
    }

    final parts = token.split('.');

    if (parts.length != 3) {
      throw Exception("Format token tidak valid");
    }

    final payload = jsonDecode(
      utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      ),
    );

    return {
      'id': payload['id'],
      'username': payload['username'],
      'email': payload['email'],
      'roleId': payload['roleId'],
    };
  }

  // UPDATE IMAGE (OPSIONAL)
  static Future<dynamic> updateImage(
    String endpoint,
    Map<String, dynamic> data, {
    Uint8List? imageBytes,
    String? imageName,
  }) async {
    final token = await getToken();

    final request = http.MultipartRequest(
      'PATCH',
      Uri.parse("$_baseUrl$endpoint"),
    );

    request.headers.addAll({
      "Accept": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    });

    data.forEach((key, value) {
      if (value != null) {
        request.fields[key] = value.toString();
      }
    });

    if (imageBytes != null && imageName != null) {
      final extension = imageName.split('.').last.toLowerCase();

      MediaType contentType;

      switch (extension) {
        case 'jpg':
        case 'jpeg':
          contentType = MediaType('image', 'jpeg');
          break;
        case 'png':
          contentType = MediaType('image', 'png');
          break;
        case 'webp':
          contentType = MediaType('image', 'webp');
          break;
        default:
          throw Exception('Format gambar tidak didukung');
      }

      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          imageBytes,
          filename: imageName,
          contentType: contentType,
        ),
      );
    }

    final streamedResponse = await request.send().timeout(
      const Duration(seconds: 30),
    );

    final response = await http.Response.fromStream(streamedResponse);

    return _handleResponse(response);
  }

  // GET PROFILE TERBARU
static Future<Map<String, dynamic>> getProfile() async {
  final response = await get('/users/profile');

  if (response is Map && response['success'] == true) {
    return Map<String, dynamic>.from(response['data']);
  }

  throw Exception('Gagal mengambil data profile');
}

  // UPDATE PROFILE
  static Future<Map<String, dynamic>> updateProfile({
    required String username,
    String? bio,
    Uint8List? imageBytes,
    String? imageName,
  }) async {
    final response = await updateImage(
      '/users/profile',
      {
        'username': username,
        'bio': bio ?? '',
      },
      imageBytes: imageBytes,
      imageName: imageName,
    );

    if (response is Map && response['success'] == true) {
      return Map<String, dynamic>.from(response['data']);
    }

    throw Exception('Gagal memperbarui profile');
  }

  // PEMBAYARAN DP
  static Future<Map<String, dynamic>> createPaymentDP(int bookingId) async {
    final response = await post('/payment/$bookingId/dp', {});

    if (response is Map) {
      return Map<String, dynamic>.from(response);
    }

    throw Exception('Respons pembayaran DP tidak valid');
  }

  // PEMBAYARAN PELUNASAN
  static Future<Map<String, dynamic>> createPaymentPelunasan(
    int bookingId,
  ) async {
    final response = await post('/payment/$bookingId/pelunasan', {});

    if (response is Map) {
      return Map<String, dynamic>.from(response);
    }

    throw Exception('Respons pembayaran pelunasan tidak valid');
  }

  // CREATE BOOKING GROOMING
  static Future<Map<String, dynamic>> createBooking({
    required int petId,
    required int layanan,
    required String bookingDate,
    String? notes,
  }) async {
    final response = await post('/booking', {
      'petId': petId,
      'layanan': layanan,
      'bookingDate': bookingDate,
      'notes': notes,
    });

    if (response is Map && response['success'] == true) {
      return Map<String, dynamic>.from(response['data']);
    }

    throw Exception(
      response is Map
          ? response['message'] ?? 'Gagal membuat booking'
          : 'Respons booking tidak valid',
    );
  }

  // PEMBAYARAN FULL 100%
  static Future<Map<String, dynamic>> createPaymentFull(
    int bookingId,
  ) async {
    final response = await post('/payment/$bookingId/full', {});

    if (response is Map) {
      return Map<String, dynamic>.from(response);
    }

    throw Exception('Respons pembayaran Full tidak valid');
  }

  // CEK STATUS PEMBAYARAN BOOKING
  static Future<List<Map<String, dynamic>>> getPaymentStatus(
    int bookingId,
  ) async {
    final response = await get('/payment/$bookingId');

    if (response is Map && response['data'] is List) {
      return List<Map<String, dynamic>>.from(
        (response['data'] as List).map(
          (item) => Map<String, dynamic>.from(item),
        ),
      );
    }

    throw Exception('Gagal mengambil status pembayaran');
  }

  // PEMBAYARAN PRODUK
  static Future<Map<String, dynamic>> createProductPayment({
    required List<Map<String, dynamic>> items,
  }) async {
    final response = await post('/orders/checkout', {
      'items': items.map((item) {
        return {
          'productId': item['id'],
          'quantity': item['quantity'] ?? 1,
        };
      }).toList(),
    });

    if (response is Map && response['success'] == true) {
      return Map<String, dynamic>.from(response['data']);
    }

    throw Exception(
      response is Map
          ? response['message'] ?? 'Gagal membuat pembayaran produk'
          : 'Respons pembayaran tidak valid',
    );
  }

  // CEK STATUS PEMBAYARAN PRODUK
  static Future<Map<String, dynamic>> getProductOrderStatus(
    String orderId,
  ) async {
    final response = await get('/orders');

    if (response is Map && response['data'] is List) {
      final orders = response['data'] as List;

      for (final item in orders) {
        if (item['orderId']?.toString() == orderId) {
          return Map<String, dynamic>.from(item);
        }
      }
    }

    throw Exception('Pesanan tidak ditemukan');
  }

  // MENGAMBIL BOOKING AKTIF USER
  static Future<List<Map<String, dynamic>>> getMyGroomingBookings() async {
    final response = await get('/booking');

    if (response is Map && response['success'] == true) {
      final data = response['data'];

      if (data is List) {
        return data
            .map((item) => Map<String, dynamic>.from(item))
            .where((booking) {
              final status = booking['status']?.toString().toLowerCase();

              return [
                'pending',
                'confirmed',
                'processing',
              ].contains(status);
            }).toList();
      }
    }

    throw Exception('Gagal mengambil booking grooming');
  }

  // MENGAMBIL GROOMING HISTORY USER
  static Future<List<Map<String, dynamic>>> getGroomingHistory() async {
    final response = await get('/booking/history');

    if (response is Map && response['success'] == true) {
      final data = response['data'];

      if (data is List) {
        return data
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }
    }

    throw Exception('Gagal mengambil grooming history');
  }

}
