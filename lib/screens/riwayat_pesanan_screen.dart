import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'detail_pesanan_screen.dart';
import 'main_screen.dart';
import '../services/api_service.dart';

class RiwayatPesananScreen extends StatefulWidget {
  const RiwayatPesananScreen({super.key});

  @override
  State<RiwayatPesananScreen> createState() => _RiwayatPesananScreenState();
}

class _RiwayatPesananScreenState extends State<RiwayatPesananScreen> {
  List<dynamic> historyOrders = [];
  bool isLoading = true;
  String _userContact = "";

  // Ambil instance Supabase
  final _supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _loadUserAndHistory();
  }

  // FUNGSI BACKEND UTAMA: Ambil kontak user aktif, lalu tarik riwayatnya
  Future<void> _loadUserAndHistory() async {
    final user = _supabase.auth.currentUser;
    if (user != null) {
      _userContact = user.phone ?? user.email ?? "";
    }

    if (_userContact.isNotEmpty) {
      try {
        final data = await ApiService.getOrderHistory(_userContact);
        setState(() {
          historyOrders = data;
          isLoading = false;
        });
      } catch (e) {
        print('Error load riwayat: $e');
        setState(() {
          isLoading = false;
        });
      }
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryRed = const Color(0xFF750300);

    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (historyOrders.isEmpty) {
      return const Center(
        child: Text('Belum ada riwayat pesanan.', style: TextStyle(color: Colors.grey)),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: const Text(
          'Riwayat Pesanan',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        itemCount: historyOrders.length,
        itemBuilder: (context, index) {
          final order = historyOrders[index];
          final String id = order['id'].toString();
          final String status = order['status'] ?? 'pending';
          final String items = order['items'] ?? '';
          final int total = order['total_payment'] ?? 0;
          // Format tanggal sederhana dari 'created_at' Supabase
          final String date = (order['created_at'] != null) 
              ? order['created_at'].toString().substring(0, 10) 
              : 'Hari ini';

          return _buildHistoryCard(
            context,
            id: id,
            date: date,
            items: items,
            status: status,
            total: 'Rp ${_formatPrice(total)}',
            primaryRed: primaryRed,
          );
        },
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
    Color statusColor = status == 'completed' || status == 'ready' ? Colors.green : Colors.orange;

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
              Text(date, style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w600)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                child: Text(status.toUpperCase(), style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(items, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  Text(total, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                ],
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const MainScreen(initialIndex: 1)),
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryRed,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  elevation: 0,
                ),
                child: const Text('Pesan Lagi', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
  }
}