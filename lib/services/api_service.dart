import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000/api/customer';

  // =========================
  // MENU
  // =========================
  static Future<List<dynamic>> getMenus() async {
    final response = await http.get(
      Uri.parse('$baseUrl/menus'),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception('Gagal mengambil menu');
  }

  // =========================
  // VOUCHER
  // =========================
  static Future<List<dynamic>> getVouchers() async {
    final response = await http.get(
      Uri.parse('$baseUrl/vouchers'),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception('Gagal mengambil voucher');
  }

  // =========================
  // PROMO
  // =========================
  static Future<List<dynamic>> getPromos() async {
    final response = await http.get(
      Uri.parse('$baseUrl/promos'),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception('Gagal mengambil promo');
  }

  // =========================
  // CREATE ORDER
  // =========================
  static Future<Map<String, dynamic>> createOrder({
    required String customerName,
    required String phoneNumber,
    required String tableNumber,
    required String items,
    required int subtotal,
    required int totalPayment,
    required String paymentMethod,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/orders'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'customer_name': customerName,
        'phone_number': phoneNumber,
        'table_number': tableNumber,
        'items': items,
        'subtotal': subtotal,
        'total_payment': totalPayment,
        'payment_method': paymentMethod,
        'branch_id': 1,
      }),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    }

    throw Exception('Gagal membuat order');
  }

  // =========================
  // RIWAYAT PESANAN
  // =========================
  static Future<List<dynamic>> getOrderHistory(
    String phoneNumber,
  ) async {
    final response = await http.get(
      Uri.parse(
        '$baseUrl/orders/history/$phoneNumber',
      ),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      return data['data'];
    }

    throw Exception(
      'Gagal mengambil riwayat pesanan',
    );
  }

  // =========================
  // DETAIL PESANAN
  // =========================
  static Future<Map<String, dynamic>> getOrderDetail(
    String orderId,
  ) async {
    final response = await http.get(
      Uri.parse(
        '$baseUrl/orders/$orderId',
      ),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      return data['data'];
    }

    throw Exception(
      'Gagal mengambil detail pesanan',
    );
  }

  // =========================
  // STATUS PESANAN
  // =========================
  static Future<Map<String, dynamic>> getOrderStatus(
    String orderId,
  ) async {
    final response = await http.get(
      Uri.parse(
        '$baseUrl/orders/$orderId/status',
      ),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception(
      'Gagal mengambil status pesanan',
    );
  }

  // =========================
  // CANCEL ORDER
  // =========================
  static Future<void> cancelOrder(
    String orderId,
  ) async {
    final response = await http.post(
      Uri.parse(
        '$baseUrl/orders/$orderId/cancel',
      ),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Gagal membatalkan pesanan',
      );
    }
  }

  // =========================
  // MIDTRANS
  // =========================
  static Future<String> getMidtransToken({
    required String orderId,
    required int total,
    required String name,
    required String phone,
    required String paymentType,
  }) async {
    final response = await http.post(
      Uri.parse(
        'http://127.0.0.1:8000/api/midtrans/token',
      ),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'order_id': orderId,
        'total': total,
        'name': name,
        'phone': phone,
        'payment_type': paymentType,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      return data['token'];
    }

    throw Exception(
      'Gagal mengambil token Midtrans',
    );
  }
}