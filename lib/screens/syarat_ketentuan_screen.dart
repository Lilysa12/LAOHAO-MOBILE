import 'package:flutter/material.dart';

class SyaratKetentuanScreen extends StatelessWidget {
  const SyaratKetentuanScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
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
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Syarat & Ketentuan',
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
      // Menggunakan Column utama untuk memisahkan area scroll dan area tombol bawah
      body: Column(
        children: [
          // --- 1. Area Teks (Bisa di-scroll) ---
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 24.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Syarat & Ketentuan\nLaoHao App',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: Colors.black,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Terakhir diperbarui: 24 Mei 2024',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF6B7280),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 32),

                  _buildSection(
                    '1. Ketentuan Umum',
                    'Dengan mengunduh, memasang, dan/atau menggunakan Aplikasi LaoHao, Anda setuju bahwa Anda telah membaca, memahami, menerima dan menyetujui Syarat dan Ketentuan ini. Syarat dan Ketentuan ini merupakan perjanjian sah antara Anda dan LaoHao.',
                  ),
                  _buildSection(
                    '2. Penggunaan Aplikasi',
                    'Anda setuju untuk menggunakan aplikasi ini hanya untuk tujuan yang sah. Anda dilarang menggunakan aplikasi untuk tindakan penipuan, merusak sistem keamanan, menyalin, atau memodifikasi konten tanpa izin tertulis dari pihak LaoHao.',
                  ),
                  _buildSection(
                    '3. Akun & Keamanan',
                    'Untuk menggunakan beberapa fitur pemesanan, Anda wajib mendaftarkan akun. Anda bertanggung jawab penuh untuk menjaga kerahasiaan kata sandi dan akun Anda. Setiap aktivitas pemesanan yang terjadi di bawah akun Anda adalah tanggung jawab Anda sepenuhnya.',
                  ),
                  _buildSection(
                    '4. Pemesanan & Pembayaran',
                    'Semua pesanan yang masuk bergantung pada ketersediaan produk di cabang LaoHao yang dipilih. Harga yang tertera pada aplikasi dapat berubah sewaktu-waktu. Transaksi yang sudah diproses, dibayar, dan masuk ke dapur tidak dapat dibatalkan secara sepihak oleh pengguna.',
                  ),
                  // Tambahan padding bawah agar teks terakhir tidak terlalu mepet
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          // --- 2. Container Merah (Sticky Bottom) ---
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(
              24,
              16,
              24,
              24,
            ), // Padding bawah disesuaikan untuk layar HP
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5), // Bayangan mengarah ke atas
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: () {
                // Aksi kembali setelah setuju
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(
                  0xFF981A1A,
                ), // Warna merah khas aplikasimu
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Saya Setuju',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget helper untuk teks pasal
  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF4B5563),
              height: 1.6,
            ),
            textAlign: TextAlign.justify,
          ),
        ],
      ),
    );
  }
}
