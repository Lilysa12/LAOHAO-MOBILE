import 'package:flutter/material.dart';
import 'bantuan_detail_screen.dart';

class BantuanScreen extends StatelessWidget {
  const BantuanScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAFAFA),
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF981A1A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Bantuan',
          style: TextStyle(
            color: Color(0xFF981A1A),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- 1. Search Bar ---
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: const TextField(
                decoration: InputDecoration(
                  hintText: 'Cari bantuan...',
                  hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                  prefixIcon: Icon(Icons.search, color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // --- 2. Kategori: Pesanan ---
            _buildCategoryHeader(Icons.receipt_long_outlined, 'Pesanan'),
            // DI SINI KITA KIRIM CONTEXT-NYA
            _buildFaqItem(context, 'Bagaimana cara melacak pesanan saya?'),
            _buildFaqItem(context, 'Bisa saya membatalkan pesanan?'),

            // --- 3. Kategori: Pembayaran ---
            _buildCategoryHeader(Icons.payments_outlined, 'Pembayaran'),
            _buildFaqItem(context, 'Metode pembayaran apa saja yang tersedia?'),
            _buildFaqItem(context, 'Estimasi pengembalian dana (refund)?'),

            // --- 4. Kategori: Promo & Loyalty ---
            _buildCategoryHeader(
              Icons.confirmation_number_outlined,
              'Promo & Loyalty',
            ),
            _buildFaqItem(context, 'Cara menukarkan poin reward?'),
            _buildFaqItem(context, 'Promo diskon hari ini?'),

            // --- 5. Kategori: Akun ---
            _buildCategoryHeader(Icons.person_outline, 'Akun'),
            _buildFaqItem(context, 'Ubah informasi profil'),
            _buildFaqItem(context, 'Masalah login atau keamanan'),

            const SizedBox(height: 40),

            // --- 6. Kontak CS (Butuh Bantuan) ---
            const Text(
              'Masih butuh bantuan?',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildContactButton(
                    icon: Icons.chat_bubble_outline,
                    label: 'Chat dengan CS',
                    onTap: () {},
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildContactButton(
                    icon: Icons.email_outlined,
                    label: 'Email Kami',
                    onTap: () {},
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // --- Helper Widgets ---

  Widget _buildCategoryHeader(IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 24.0, bottom: 8.0),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF981A1A), size: 20),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF981A1A),
            ),
          ),
        ],
      ),
    );
  }

  // DI SINI KITA TERIMA CONTEXT & TAMBAH PERINTAH NAVIGATOR
  Widget _buildFaqItem(BuildContext context, String question) {
    return Column(
      children: [
        InkWell(
          onTap: () {
            // PERINTAH PINDAH HALAMAN
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const BantuanDetailScreen(),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    question,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
              ],
            ),
          ),
        ),
        Divider(height: 1, color: Colors.grey.shade200),
      ],
    );
  }

  Widget _buildContactButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF981A1A), size: 24),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
