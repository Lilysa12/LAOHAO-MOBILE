import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

class ApiService {
  // Inisialisasi client Supabase untuk query ke database
  static final SupabaseClient _supabase = Supabase.instance.client;

  // URL untuk endpoint eksternal seperti Midtrans
  static const String webBackendUrl = '/api';

  // =========================
  // MENU
  // =========================
  static Future<List<dynamic>> getMenus() async {
    try {
      final data = await _supabase.from('menus').select();
      return data;
    } catch (e) {
      throw Exception('Gagal mengambil menu: $e');
    }
  }

  // =========================
  // VOUCHER
  // =========================
  static Future<List<dynamic>> getVouchers() async {
    try {
      final data = await _supabase.from('vouchers').select();
      return data;
    } catch (e) {
      throw Exception('Gagal mengambil voucher: $e');
    }
  }

  // =========================
  // PROMO
  // =========================
  static Future<List<dynamic>> getPromos() async {
    try {
      final data = await _supabase.from('promos').select();
      return data;
    } catch (e) {
      throw Exception('Gagal mengambil promo: $e');
    }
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
    try {
      // Mengirimkan data order baru ke tabel 'orders'
      // .select().single() digunakan untuk langsung mengambil baris data yang baru dibuat
      final response = await _supabase
          .from('orders')
          .insert({
            'customer_name': customerName,
            'phone_number': phoneNumber,
            'table_number': tableNumber,
            'items': items,
            'subtotal': subtotal,
            'total_payment': totalPayment,
            'payment_method': paymentMethod,
            'branch_id': 1,
            'status': 'pending', // Status awal pesanan
          })
          .select()
          .single();

      return response;
    } catch (e) {
      throw Exception('Gagal membuat order: $e');
    }
  }

  // =========================
  // RIWAYAT PESANAN
  // =========================
  static Future<List<dynamic>> getOrderHistory(String phoneNumber) async {
    try {
      // Mengambil semua order berdasarkan nomor telepon customer
      final data = await _supabase
          .from('orders')
          .select()
          .eq('phone_number', phoneNumber)
          .order('created_at', ascending: false); // Diurutkan dari yang terbaru

      return data;
    } catch (e) {
      throw Exception('Gagal mengambil riwayat pesanan: $e');
    }
  }

  // =========================
  // DETAIL PESANAN
  // =========================
  static Future<Map<String, dynamic>> getOrderDetail(String orderId) async {
    try {
      final data = await _supabase
          .from('orders')
          .select()
          .eq('id', orderId)
          .single();

      return data;
    } catch (e) {
      throw Exception('Gagal mengambil detail pesanan: $e');
    }
  }

  // =========================
  // STATUS PESANAN (One-time fetch)
  // =========================
  static Future<Map<String, dynamic>> getOrderStatus(String orderId) async {
    try {
      final data = await _supabase
          .from('orders')
          .select('status')
          .eq('id', orderId)
          .single();

      return data;
    } catch (e) {
      throw Exception('Gagal mengambil status pesanan: $e');
    }
  }

  // ============================================================
  // STATUS PESANAN REAL-TIME (STREAM)
  // Tambahan fitur untuk mendeteksi perubahan status secara otomatis
  // ============================================================
  static Stream<List<Map<String, dynamic>>> streamOrderStatus(String orderId) {
    return _supabase
        .from('orders')
        .stream(primaryKey: ['id'])
        .eq('id', orderId);
  }

  // =========================
  // CANCEL ORDER
  // =========================
  static Future<void> cancelOrder(String orderId) async {
    try {
      await _supabase
          .from('orders')
          .update({'status': 'cancelled'})
          .eq('id', orderId);
    } catch (e) {
      throw Exception('Gagal membatalkan pesanan: $e');
    }
  }

  // ============================================================
  // MIDTRANS TOKEN
  // Tetap menggunakan HTTP karena pembuatan token membutuhkan server-side secure key
  // ============================================================
  static Future<String> getMidtransToken({
    required String orderId,
    required int total,
    required String name,
    required String phone,
    required String paymentType,
  }) async {
    final response = await http.post(
      Uri.parse('$webBackendUrl/midtrans/token'),
      headers: {'Content-Type': 'application/json'},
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

    throw Exception('Gagal mengambil token Midtrans');
  }
}
