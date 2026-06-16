import 'package:flutter/material.dart';
import 'pembayaran_selesai_screen.dart';
import '../services/api_service.dart';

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
  // Variabel untuk menyimpan metode pembayaran yang dipilih (Default: QRIS seperti di desain)
  String _selectedPayment = 'QRIS';

  final Color primaryRed = const Color(0xFF750300);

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
          icon: Image.asset(
            'assets/icons/back.png',
            width: 24,
            height: 24,
            errorBuilder: (context, error, stackTrace) => const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          ),
          onPressed: () => Navigator.pop(context), // Kembali ke halaman Checkout
        ),
        title: const Text('Pembayaran', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800, fontSize: 18)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFF3F4F6), height: 1),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ==========================================
                    // KATEGORI: TUNAI/CASH
                    // ==========================================
                    const Text(
                      'TUNAI/CASH',
                      style: TextStyle(color: Color(0xFF6B7280), fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    _buildPaymentOption(
                      id: 'Kasir',
                      title: 'Bayar di kasir',
                      iconPath: 'assets/icons/kasir.png',
                    ),

                    const SizedBox(height: 24),

                    // ==========================================
                    // KATEGORI: E-WALLET & QRIS
                    // ==========================================
                    const Text(
                      'E-WALLET & QRIS',
                      style: TextStyle(color: Color(0xFF6B7280), fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    _buildPaymentOption(
                      id: 'QRIS',
                      title: 'QRIS',
                      iconPath: 'assets/icons/qris.png',
                    ),
                    _buildPaymentOption(
                      id: 'GoPay',
                      title: 'GoPay',
                      iconPath: 'assets/icons/gopay.png',
                    ),
                    _buildPaymentOption(
                      id: 'ShopeePay',
                      title: 'ShopeePay',
                      iconPath: 'assets/icons/shopee.png',
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ==========================================
          // BAGIAN BAWAH (STICKY TOTAL & TOMBOL)
          // ==========================================
          _buildMergedBottomAction(tax, finalTotal),
        ],
      ),
    );
  }

  // Widget custom untuk membuat kartu pilihan pembayaran
  Widget _buildPaymentOption({required String id, required String title, required String iconPath}) {
    bool isSelected = _selectedPayment == id;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPayment = id;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? primaryRed : const Color(0xFFE5E7EB), width: 1.5),
          gradient: isSelected
              ? const LinearGradient(
                  colors: [Colors.white, Color(0xFFFDE8E8)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                )
              : null,
          color: isSelected ? null : Colors.white,
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6), 
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
              ),
              child: Center(
                child: Image.asset(
                  iconPath,
                  width: 36,
                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.image_not_supported, size: 16, color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Colors.black),
              ),
            ),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? primaryRed : const Color(0xFFD1D5DB),
                  width: isSelected ? 7 : 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMergedBottomAction(double tax, double total) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(25, 25, 25, 15),
            child: Column(
              children: [
                _sumRow('Subtotal', 'Rp ${widget.subtotal}'),
                const SizedBox(height: 12),
                _sumRow('Pajak Restoran (10%)', 'Rp ${tax.toInt()}'),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Pembayaran', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600, fontSize: 14)),
                    Text('Rp ${total.toInt()}', style: TextStyle(color: primaryRed, fontWeight: FontWeight.w900, fontSize: 20)),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
            child: ElevatedButton(
              onPressed: () async {
  try {
    final result = await ApiService.createOrder(
      customerName: widget.customerName,
      phoneNumber: widget.phoneNumber,
      tableNumber: widget.tableNumber,

      items: widget.cartQuantities.entries
          .map((e) => '${e.key} x${e.value}')
          .join(', '),

      subtotal: widget.subtotal,
      totalPayment: total.toInt(),
      paymentMethod: _selectedPayment,
    );

    final orderData = result['data'];

    if (!context.mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PembayaranSelesaiScreen(
          cartQuantities: widget.cartQuantities,
          subtotal: widget.subtotal,
          tax: tax,
          finalTotal: total,
          paymentMethod: _selectedPayment,

          orderId: orderData['order_id'],
          noMeja: widget.tableNumber,
          note: widget.note,
        ),
      ),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Gagal membuat pesanan: $e'),
      ),
    );
  }
},
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryRed,
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: const Text('Pilih Pembayaran', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sumRow(String label, String val) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF6C757D), fontSize: 13, fontWeight: FontWeight.w500)),
        Text(val, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black)),
      ],
    );
  }
}