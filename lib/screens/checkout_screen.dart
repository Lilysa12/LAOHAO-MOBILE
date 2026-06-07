import 'dart:ui';
import 'package:flutter/material.dart';
import 'konfirmasi_pesanan_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final Map<String, int> cartQuantities;
  final int totalPrice;
  final List<Map<String, dynamic>> allMenuItems;
  final String initialNote;

  const CheckoutScreen({
    super.key,
    required this.cartQuantities,
    required this.totalPrice,
    required this.allMenuItems,
    this.initialNote = '',
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  late TextEditingController _noteController;
  late Map<String, int> localCart;
  late int localTotalPrice;

  final Color primaryRed = const Color(0xFF750300);

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(text: widget.initialNote);
    localCart = Map.from(widget.cartQuantities);
    localTotalPrice = widget.totalPrice;
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _updateQty(String name, int price, int delta) {
    setState(() {
      int currentQty = localCart[name] ?? 0;
      int newQty = currentQty + delta;

      if (newQty > 0) {
        localCart[name] = newQty;
        localTotalPrice += (price * delta);
      } else {
        localCart.remove(name);
        localTotalPrice += (price * delta);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final checkoutItems = widget.allMenuItems
        .where((item) => localCart.containsKey(item['name']))
        .toList();

    double tax = localTotalPrice * 0.1;
    double finalTotal = localTotalPrice + tax;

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
            errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          ),
          onPressed: () => Navigator.pop(context, _noteController.text),
        ),
        title: const Text(
          'Pesanan Anda',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),

                  // =======================================================
                  // 1. LIST PESANAN & CATATAN
                  // =======================================================
                  _buildItemsAndNote(checkoutItems),

                  const SizedBox(height: 20),

                  // =======================================================
                  // 2. TOMBOL TAMBAH MENU LAIN (Garis Putus-Putus)
                  // =======================================================
                  _buildAddMenuButton(),

                  const SizedBox(height: 20),

                  // =======================================================
                  // 3. KARTU POIN LAO-HAO
                  // =======================================================
                  _buildPoinCard(),

                  // =======================================================
                  // 4. KARTU PROMO / VOUCHER
                  // =======================================================
                  _buildPromoCard(),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),

          // =======================================================
          // 5. STICKY BOTTOM
          // =======================================================
          _buildMergedBottomAction(tax, finalTotal),
        ],
      ),
    );
  }

  Widget _buildItemsAndNote(List<Map<String, dynamic>> items) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF3F4F6), width: 1.5),
      ),
      child: Column(
        children: [
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final qty = localCart[item['name']]!;
              return Padding(
                padding: EdgeInsets.only(
                  bottom: items.length > 1 && index != items.length - 1
                      ? 16
                      : 16,
                ),
                child: _buildSingleItem(item, qty),
              );
            },
          ),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FA),
              borderRadius: BorderRadius.circular(10),
            ),
            child: TextField(
              controller: _noteController,
              style: const TextStyle(fontSize: 13),
              decoration: const InputDecoration(
                hintText: 'Tambah catatan (opsional)',
                hintStyle: TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSingleItem(Map<String, dynamic> item, int qty) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            color: const Color(0xFFF8F9FA),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFDEE2E6), width: 1.5),
          ),
          child: Center(
            child: Image.asset(
              'assets/icons/pesanan.png',
              width: 24,
              height: 24,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.image_outlined, color: Color(0xFFA0AEC0)),
            ),
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item['name'],
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Rp ${item['price']}',
                style: TextStyle(
                  color: primaryRed,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFDEE2E6)),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => _updateQty(item['name'], item['price'], -1),
                child: const Icon(
                  Icons.remove,
                  size: 16,
                  color: Colors.black87,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  '$qty',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              GestureDetector(
                onTap: () => _updateQty(item['name'], item['price'], 1),
                child: Icon(Icons.add, size: 16, color: primaryRed),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAddMenuButton() {
    return InkWell(
      onTap: () => Navigator.pop(context, _noteController.text),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        width: double.infinity,
        child: CustomPaint(
          painter: DashedRectPainter(
            color: const Color(0xFFCBD5E1),
            strokeWidth: 1.5,
            gap: 6.0,
            dashWidth: 6.0,
            radius: 12.0,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFFEF3C7),
                      width: 1.5,
                    ),
                  ),
                  child: const Center(
                    child: Icon(Icons.add, color: Color(0xFFFDBA2F), size: 20),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Tambah Menu Lain',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPoinCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9E6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Image.asset(
                'assets/icons/kumpulPoin.png',
                width: 22,
                height: 22,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.star_border, color: Color(0xFFFDBA2F)),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kumpulkan Poin Lao-Hao',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Dapat 57 poin dari pesanan ini',
                  style: TextStyle(color: Color(0xFF6B7280), fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromoCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFCE4E4), width: 1.5),
        color: Colors.white,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFFCE4E4)),
            ),
            child: Center(
              child: Image.asset(
                'assets/icons/promo.png',
                width: 20,
                height: 20,
                errorBuilder: (context, error, stackTrace) => Text(
                  '%',
                  style: TextStyle(
                    color: primaryRed,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Promo/ Diskon Voucher',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                ),
                SizedBox(height: 2),
                Text(
                  'Masukan promo atau kode voucjer disini!',
                  style: TextStyle(color: Color(0xFF6B7280), fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMergedBottomAction(double tax, double total) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(25, 25, 25, 15),
            child: Column(
              children: [
                _sumRow('Subtotal', 'Rp $localTotalPrice'),
                const SizedBox(height: 12),
                _sumRow('Pajak Restoran (10%)', 'Rp ${tax.toInt()}'),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Pesanan',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      'Rp ${total.toInt()}',
                      style: TextStyle(
                        color: primaryRed,
                        fontWeight: FontWeight.w900,
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
            child: ElevatedButton(
              onPressed: () {
                // <-- UBAH NAVIGASI: Arahkan ke halaman Konfirmasi Pesanan dulu
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => KonfirmasiPesananScreen(
                      subtotal: localTotalPrice,
                      cartQuantities: localCart,
                      note: _noteController.text,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryRed,
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              // <-- UBAH TEKS TOMBOL CTA
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Lanjut Konfirmasi',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
                ],
              ),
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
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF6C757D),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          val,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: Colors.black,
          ),
        ),
      ],
    );
  }
}

// =======================================================
// CUSTOM PAINTER UNTUK GARIS PUTUS-PUTUS PADA KARTU
// =======================================================
class DashedRectPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double gap;
  final double dashWidth;
  final double radius;

  DashedRectPainter({
    this.color = Colors.grey,
    this.strokeWidth = 1.0,
    this.gap = 4.0,
    this.dashWidth = 4.0,
    this.radius = 12.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    var paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    var path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          Radius.circular(radius),
        ),
      );

    var dashPath = Path();
    for (var metric in path.computeMetrics()) {
      double distance = 0.0;
      bool draw = true;
      while (distance < metric.length) {
        var len = draw ? dashWidth : gap;
        if (draw) {
          dashPath.addPath(
            metric.extractPath(distance, distance + len),
            Offset.zero,
          );
        }
        distance += len;
        draw = !draw;
      }
    }
    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
