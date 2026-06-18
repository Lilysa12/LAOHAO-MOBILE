import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'main_screen.dart'; 

class DetailPesananScreen extends StatefulWidget {
  final String orderId; // Menerima ID pesanan yang ingin dilihat detailnya

  const DetailPesananScreen({super.key, required this.orderId});

  @override
  State<DetailPesananScreen> createState() => _DetailPesananScreenState();
}

class _DetailPesananScreenState extends State<DetailPesananScreen> {
  final Color primaryRed = const Color(0xFF750300);
  Map<String, dynamic>? orderDetail;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrderDetail();
  }

  // FUNGSI BACKEND: Mengambil detail spesifik dari 1 pesanan berdasarkan ID
  Future<void> _loadOrderDetail() async {
    try {
      final data = await ApiService.getOrderDetail(widget.orderId);
      setState(() {
        orderDetail = data;
        isLoading = false;
      });
    } catch (e) {
      print('Error load detail: $e');
      setState(() => isLoading = false);
    }
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFFF9FAFB),
        appBar: AppBar(backgroundColor: Colors.white, elevation: 0),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (orderDetail == null) {
      return Scaffold(
        appBar: AppBar(backgroundColor: Colors.white, elevation: 0),
        body: const Center(child: Text('Detail pesanan tidak ditemukan')),
      );
    }

    // Ekstrak data dari database
    final String status = orderDetail!['status'] ?? 'pending';
    final String noMeja = orderDetail!['table_number'] ?? '-';
    final String items = orderDetail!['items'] ?? '';
    final String paymentMethod = orderDetail!['payment_method'] ?? 'QRIS';
    final int subtotal = orderDetail!['subtotal'] ?? 0;
    final int totalPayment = orderDetail!['total_payment'] ?? 0;
    final int tax = totalPayment - subtotal; // Menghitung pajak kembali

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Detail Pesanan', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 16)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- 1. Info Pesanan Singkat ---
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  _buildInfoRow('Status', status.toUpperCase(), isStatus: true, statusValue: status),
                  const Divider(height: 24),
                  _buildInfoRow('Nomor Meja', noMeja),
                  const Divider(height: 24),
                  _buildInfoRow('Metode Pembayaran', paymentMethod),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // --- 2. Daftar Item Makanan ---
            const Text('Daftar Pesanan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Text(items, style: const TextStyle(height: 1.5, fontSize: 14)), // Teks keranjang dari database
            ),
            const SizedBox(height: 24),

            // --- 3. Rincian Pembayaran ---
            const Text('Rincian Pembayaran', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  _buildPriceRow('Subtotal', 'Rp ${_formatPrice(subtotal)}'),
                  const SizedBox(height: 12),
                  _buildPriceRow('Pajak (10%)', 'Rp ${_formatPrice(tax)}'),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Pembayaran', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      Text('Rp ${_formatPrice(totalPayment)}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: primaryRed)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20),
        child: ElevatedButton(
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const MainScreen(initialIndex: 1)),
              (route) => false,
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryRed,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 0,
          ),
          child: const Text('Pesan Lagi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isStatus = false, String statusValue = ''}) {
    Color valColor = Colors.black87;
    if (isStatus) {
      valColor = (statusValue == 'ready' || statusValue == 'completed') ? Colors.green : Colors.orange;
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.bold)),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: valColor, fontSize: 13)),
      ],
    );
  }

  Widget _buildPriceRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.bold)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }
}