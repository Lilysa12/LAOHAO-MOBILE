import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:convert'; // Wajib untuk parse JSON items
import 'main_screen.dart';

class RiwayatPesananScreen extends StatefulWidget {
  final String tableNumber; // ✅ Tambahkan parameter tableNumber
  const RiwayatPesananScreen({super.key, required this.tableNumber});

  @override
  State<RiwayatPesananScreen> createState() => _RiwayatPesananScreenState();
}

class _RiwayatPesananScreenState extends State<RiwayatPesananScreen> {
  final _supabase = Supabase.instance.client;
  final Color primaryRed = const Color(0xFF750300);

  @override
  Widget build(BuildContext context) {
    // ✅ Peringatan jika nomor meja kosong
    if (widget.tableNumber.isEmpty) {
      return const Center(
        child: Text(
          'Nomor meja tidak ditemukan.',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      // Gunakan StreamBuilder agar REAL-TIME sama seperti tab Status
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _supabase
            .from('orders')
            .stream(primaryKey: ['id'])
            .eq('table_number', widget.tableNumber), // Filter berdasarkan meja
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Terjadi kesalahan: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _buildEmptyState();
          }

          // ✅ AMBIL HANYA YANG STATUSNYA SELESAI ATAU READY
          final allOrders = List<Map<String, dynamic>>.from(snapshot.data!);
          final historyOrders = allOrders.where((o) {
            final st = (o['status'] ?? '').toString().toLowerCase();
            return st == 'completed' || st == 'ready' || st == 'selesai';
          }).toList();

          // Urutkan dari yang paling baru
          historyOrders.sort(
            (a, b) => b['created_at'].toString().compareTo(
              a['created_at'].toString(),
            ),
          );

          if (historyOrders.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            physics: const BouncingScrollPhysics(),
            itemCount: historyOrders.length,
            itemBuilder: (context, index) {
              final order = historyOrders[index];
              final String id = order['id'].toString();
              final String status = order['status'] ?? 'completed';
              final int total = order['total_payment'] ?? 0;
              final String date = (order['created_at'] != null)
                  ? order['created_at'].toString().substring(0, 10)
                  : 'Hari ini';

              // ✅ PARSING SUPER KEBAL DI RIWAYAT (Bisa JSON, bisa Teks Biasa)
              String itemsText = 'Detail item tidak tersedia';
              final rawItems = order['items'];

              try {
                if (rawItems != null) {
                  if (rawItems is String) {
                    // Cek apakah teks ini bentuk JSON (diawali '[' atau '{')
                    if (rawItems.trim().startsWith('[') ||
                        rawItems.trim().startsWith('{')) {
                      final decoded = jsonDecode(rawItems);
                      List<dynamic> temp = (decoded is List)
                          ? decoded
                          : (decoded['items'] ?? []);
                      if (temp.isNotEmpty) {
                        itemsText = temp
                            .map(
                              (e) =>
                                  "${e['name'] ?? e['nama_menu']} x${e['qty'] ?? e['quantity'] ?? 1}",
                            )
                            .join(', ');
                      }
                    } else {
                      // JIKA TEKS BIASA (Contoh: "Nasi Ayam (1), Es Teh (2)")
                      itemsText = rawItems;
                    }
                  } else if (rawItems is List) {
                    itemsText = rawItems
                        .map(
                          (e) =>
                              "${e['name'] ?? e['nama_menu']} x${e['qty'] ?? e['quantity'] ?? 1}",
                        )
                        .join(', ');
                  } else if (rawItems is Map && rawItems.containsKey('items')) {
                    List<dynamic> temp = rawItems['items'];
                    itemsText = temp
                        .map(
                          (e) =>
                              "${e['name'] ?? e['nama_menu']} x${e['qty'] ?? e['quantity'] ?? 1}",
                        )
                        .join(', ');
                  }
                }
              } catch (e) {
                debugPrint('🔴 Parse error items RIWAYAT: $e');
                itemsText = rawItems
                    .toString(); // Fallback paling aman jika semua gagal
              }

              return _buildHistoryCard(
                context,
                id: id,
                date: date,
                items: itemsText,
                status: status,
                total: 'Rp ${_formatPrice(total)}',
                primaryRed: primaryRed,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Text(
        'Belum ada riwayat pesanan.',
        style: TextStyle(color: Colors.grey),
      ),
    );
  }

  Widget _buildHistoryCard(
    BuildContext context, {
    required String id,
    required String date,
    required String items,
    required String status,
    required String total,
    required Color primaryRed,
  }) {
    Color statusColor =
        (status.toLowerCase() == 'completed' ||
            status.toLowerCase() == 'ready' ||
            status.toLowerCase() == 'selesai')
        ? Colors.green
        : Colors.orange;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                date,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            items,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  Text(
                    total,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MainScreen(initialIndex: 1),
                    ),
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryRed,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Pesan Lagi',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }
}
