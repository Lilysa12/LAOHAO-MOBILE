import 'package:flutter/material.dart';

class BantuanDetailScreen extends StatelessWidget {
  const BantuanDetailScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAFAFA),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF981A1A)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- 1. Judul Pertanyaan dengan Aksen Garis Merah ---
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 4, right: 16),
                  width: 6,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFF981A1A),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const Expanded(
                  child: Text(
                    'Metode pembayaran apa saja yang tersedia?',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.black87,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // --- 2. Isi Jawaban (Paragraf Pembuka) ---
            _buildParagraph(
              'Halo! Saat ini LaoHao menyediakan berbagai metode pembayaran untuk memudahkan transaksi kamu. Berikut adalah daftar metode pembayaran yang tersedia:',
            ),
            const SizedBox(height: 12),

            // --- 3. Bullet Points ---
            _buildBulletPoint(
              'Tunai (Cash): Khusus untuk pembayaran langsung di kasir cabang.',
            ),
            _buildBulletPoint(
              'QRIS: Bisa di-scan menggunakan aplikasi m-banking atau e-wallet apa saja.',
            ),
            _buildBulletPoint(
              'E-Wallet: Mendukung GoPay, OVO, DANA, dan ShopeePay.',
            ),
            _buildBulletPoint(
              'Virtual Account (Transfer Bank): Tersedia untuk BCA, Bank Mandiri, BNI, dan BRI.',
            ),

            const SizedBox(height: 12),

            // --- 4. Paragraf Penutup ---
            _buildParagraph(
              'Silakan pilih metode pembayaran yang paling nyaman untukmu saat proses checkout ya!',
            ),
            const SizedBox(height: 40),

            // --- 5. Card Bantuan CS Bawah ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF750300), // Merah gelap
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF750300).withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Masih bingung?',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Jika Anda memiliki pertanyaan, silakan hubungi pusat bantuan kami melalui menu profil.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: 140,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: () {
                        // Action hubungi CS
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF750300),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Hubungi Kami',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // Helper untuk teks paragraf biasa
  Widget _buildParagraph(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        color: Color(0xFF4B5563),
        height: 1.6,
      ),
      textAlign: TextAlign.justify,
    );
  }

  // Helper untuk list (bullet point)
  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 8.0, right: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(
              top: 6.0,
            ), // Menyesuaikan posisi titik dengan baris pertama teks
            child: Icon(Icons.circle, size: 6, color: Color(0xFF4B5563)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF4B5563),
                height: 1.5,
              ),
              textAlign: TextAlign.left,
            ),
          ),
        ],
      ),
    );
  }
}
