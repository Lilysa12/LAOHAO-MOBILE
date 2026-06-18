import 'package:flutter/material.dart';
import 'pembayaran_selesai_screen.dart';
import '../services/api_service.dart'; // Wajib di-import untuk memanggil Backend

class PembayaranScreen extends StatefulWidget {
  final int subtotal;
  final Map<String, int> cartQuantities;
  final String note;

  final String customerName;
  final String phoneNumber;
  final String tableNumber;

  const PembayaranScreen({
    super.key,
    required this.subtotal,
    required this.cartQuantities,
    required this.note,
    required this.customerName,
    required this.phoneNumber,
    required this.tableNumber,
  });

  @override
  State<PembayaranScreen> createState() => _PembayaranScreenState();
}

class _PembayaranScreenState extends State<PembayaranScreen> {
  // Variabel untuk menyimpan metode pembayaran yang dipilih (Default: QRIS)
  String _selectedPayment = 'QRIS';

  final Color primaryRed = const Color(0xFF750300);

  // FUNGSI BACKEND: Mengirim data ke Supabase
  Future<void> _prosesPembayaran(double tax, double finalTotal) async {
    // 1. Menampilkan dialog loading agar user tidak menekan tombol berkali-kali
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      // 2. Format daftar keranjang menjadi sebuah string panjang untuk database
      // Contoh: "Mie Laksa (2), Teh Tarik (1)"
      String itemsString = widget.cartQuantities.entries
          .map((e) => '${e.key} (${e.value})')
          .join(', ');

      // 3. Panggil API ke Supabase untuk membuat order baru
      final newOrder = await ApiService.createOrder(
        customerName: widget.customerName,
        phoneNumber: widget.phoneNumber,
        tableNumber: widget.tableNumber,
        items: itemsString,
        subtotal: widget.subtotal,
        totalPayment: finalTotal.toInt(),
        paymentMethod: _selectedPayment,
      );

      // 4. Tutup dialog loading
      if (mounted) Navigator.pop(context);

      // 5. Pindah ke halaman Selesai dengan membawa ID Pesanan Asli dari database
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PembayaranSelesaiScreen(
              cartQuantities: widget.cartQuantities,
              subtotal: widget.subtotal,
              tax: tax,
              finalTotal: finalTotal,
              paymentMethod: _selectedPayment,
              orderId: newOrder['id'].toString(), // ID dinamis dari Supabase
              noMeja: widget.tableNumber,
              note: widget.note,
            ),
          ),
        );
      }
    } catch (e) {
      // Jika terjadi error (misal koneksi putus), tutup loading dan tampilkan pesan error
      if (mounted) Navigator.pop(context);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membuat pesanan: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Kalkulasi pajak 10% dan total
    double tax = widget.subtotal * 0.1;
    double finalTotal = widget.subtotal + tax;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Pembayaran',
          style: TextStyle(
              color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Metode Pembayaran',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87)),
                  const SizedBox(height: 16),

                  // Pilihan QRIS
                  _buildPaymentOption('QRIS', 'assets/icons/qris.png'),
                  const SizedBox(height: 12),
                  // Pilihan Cash
                  _buildPaymentOption('Cash (Kasir)', 'assets/icons/cash.png', isCash: true),
                  
                  const SizedBox(height: 32),
                  const Text('Ringkasan Pembayaran',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87)),
                  const SizedBox(height: 16),
                  
                  _sumRow('Subtotal', _formatPrice(widget.subtotal)),
                  const SizedBox(height: 8),
                  _sumRow('Pajak (10%)', _formatPrice(tax.toInt())),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Pembayaran',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      Text('Rp ${_formatPrice(finalTotal.toInt())}',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: primaryRed)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          // TOMBOL EKSEKUSI PEMBAYARAN
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: ElevatedButton(
              onPressed: () => _prosesPembayaran(tax, finalTotal),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryRed,
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: const Text('Pilih Pembayaran',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOption(String title, String iconPath, {bool isCash = false}) {
    bool isSelected = _selectedPayment == title;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPayment = title;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
              color: isSelected ? primaryRed : Colors.grey.shade300,
              width: isSelected ? 1.5 : 1.0),
          borderRadius: BorderRadius.circular(12),
          color: isSelected ? primaryRed.withOpacity(0.05) : Colors.white,
        ),
        child: Row(
          children: [
            // Jika icon gagal dimuat (path tidak ada), pakai icon bawaan Flutter
            isCash 
              ? const Icon(Icons.money, color: Colors.green, size: 28)
              : const Icon(Icons.qr_code_2, color: Colors.blue, size: 28),
            const SizedBox(width: 16),
            Text(title,
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87)),
            const Spacer(),
            if (isSelected)
              Icon(Icons.check_circle, color: primaryRed, size: 24)
            else
              Icon(Icons.circle_outlined, color: Colors.grey.shade400, size: 24),
          ],
        ),
      ),
    );
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }

  Widget _sumRow(String label, String val) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF6B7280))),
        Text('Rp $val',
            style: const TextStyle(
                fontWeight: FontWeight.w600, color: Colors.black87)),
      ],
    );
  }
}