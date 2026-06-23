import 'package:flutter/material.dart';

class DetailVoucherScreen extends StatelessWidget {
  const DetailVoucherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryRed = Color(0xFF750300);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: primaryRed),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Detail Voucher',
          style: TextStyle(
            color: primaryRed,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header: Gambar Voucher (Placeholder)
            _buildImageHeader(primaryRed),

            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTitleSection(),
                  const SizedBox(height: 20),
                  _buildDescriptionSection(),
                  const SizedBox(height: 32),
                  _buildInfoCards(),
                  const SizedBox(height: 32),
                  _buildUsageSteps(primaryRed),
                  const SizedBox(height: 32),
                  _buildTermsAndConditions(),
                  const SizedBox(height: 40),
                  _buildActionButton(
                    context,
                    primaryRed,
                  ), // ✅ Kirim context agar bisa pop
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageHeader(Color primaryRed) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          height: 220,
          margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.grey.shade300, // Background backend placeholder
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.image, size: 80, color: Colors.grey),
        ),
        Positioned(
          top: 25,
          left: 40,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: primaryRed,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'DISKON 50%',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTitleSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Diskon 50%\nMinuman Favorit',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
              ),
              SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                  SizedBox(width: 6),
                  Text(
                    'Berlaku s.d. 30 Nov 2024',
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                ],
              ),
            ],
          ),
        ),
        Icon(Icons.star, color: Colors.yellow.shade700, size: 28),
      ],
    );
  }

  Widget _buildDescriptionSection() {
    return const Text(
      'Nikmati potongan harga 50% untuk semua varian minuman kopi dan non-kopi di semua cabang Laoban Kopitiam.',
      style: TextStyle(color: Colors.black54, fontSize: 14, height: 1.5),
    );
  }

  Widget _buildInfoCards() {
    return Row(
      children: [
        _buildSmallInfoCard(
          'assets/icons/tipe.png',
          'TIPE',
          'Dine-in Only',
          Icons.restaurant,
        ),
        const SizedBox(width: 16),
        _buildSmallInfoCard(
          'assets/icons/limit.png',
          'LIMIT',
          'Maks. 25rb',
          Icons.money_off,
        ),
      ],
    );
  }

  Widget _buildSmallInfoCard(
    String iconPath,
    String label,
    String value,
    IconData fallbackIcon,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFEEEEED),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            // ✅ Beri pengaman ErrorBuilder jika gambar tidak ada
            Image.asset(
              iconPath,
              width: 32,
              height: 32,
              errorBuilder: (context, error, stackTrace) =>
                  Icon(fallbackIcon, size: 32, color: Colors.grey.shade600),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 9,
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUsageSteps(Color primaryRed) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Cara Penggunaan',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        _buildStepItem(
          primaryRed,
          '1',
          'Pilih menu favorit Anda di kasir atau melalui menu digital.',
        ),
        _buildStepItem(
          primaryRed,
          '2',
          'Klik tombol Gunakan Voucher pada layar detail voucher ini.',
        ),
        _buildStepItem(
          primaryRed,
          '3',
          'Scan kode QR yang diberikan oleh kasir Laoban Kopitiam.',
        ),
      ],
    );
  }

  Widget _buildStepItem(Color primaryRed, String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: primaryRed,
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }

  Widget _buildTermsAndConditions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Syarat & Ketentuan',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 12),
          _buildBulletPoint(
            'Tidak dapat digabungkan dengan promo lain yang sedang berlangsung.',
          ),
          _buildBulletPoint(
            'Hanya berlaku untuk layanan dine-in dan takeaway (tidak berlaku pesan antar).',
          ),
          _buildBulletPoint(
            'Maksimal potongan harga adalah Rp 25.000 per transaksi.',
          ),
          _buildBulletPoint(
            'Berlaku di seluruh outlet Laoban Kopitiam se-Indonesia.',
          ),
        ],
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 12, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, Color primaryRed) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: () {
          // ✅ KUNCI PERBAIKAN: Lempar nilai 'true' saat kembali ke halaman sebelumnya
          Navigator.pop(context, true);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryRed,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text(
          'Gunakan Voucher',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
