import 'package:flutter/material.dart';

class MetodePembayaranScreen extends StatefulWidget {
  const MetodePembayaranScreen({Key? key}) : super(key: key);

  @override
  State<MetodePembayaranScreen> createState() => _MetodePembayaranScreenState();
}

class _MetodePembayaranScreenState extends State<MetodePembayaranScreen> {
  // =========================================================================
  // [TODO: KONEK API] 1. VARIABEL STATE PENYIMPAN PILIHAN
  // Variabel ini akan menyimpan ID atau Nama metode pembayaran yang dipilih.
  // Saat tombol "Simpan/Tambah" diklik, data ini yang dikirim ke API.
  // =========================================================================
  String _selectedMethod = 'OVO';

  // =========================================================================
  // [TODO: KONEK API] 2. DUMMY DATA METODE PEMBAYARAN
  // Nanti data ini ditarik pakai FutureBuilder / Provider dari database.
  // =========================================================================
  final String ovoBalance = 'Rp 245.000';
  final String bcaCardNumber = '•••• 8821';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF981A1A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Metode Pembayaran',
          style: TextStyle(
            color: Color(0xFF981A1A),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- 1. Banner Keamanan ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B1212), // Merah gelap
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF8B1212).withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Keamanan\nTransaksi Anda',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Semua metode pembayaran\ntelah terenkripsi secara\naman.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // --- 2. Kategori: E-Wallet ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'E-Wallet',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFC107),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Terhubung',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Item OVO
              _buildPaymentItem(
                id: 'OVO',
                title: 'OVO',
                subtitle: 'Saldo: $ovoBalance',
                logoUrl:
                    'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e1/OVO_logo.svg/1200px-OVO_logo.svg.png',
              ),
              // Item GoPay
              _buildPaymentItem(
                id: 'GOPAY',
                title: 'GoPay',
                subtitle: 'Klik untuk hubungkan',
                logoUrl:
                    'https://upload.wikimedia.org/wikipedia/commons/thumb/8/86/Gopay_logo.svg/1200px-Gopay_logo.svg.png',
              ),
              // Item ShopeePay
              _buildPaymentItem(
                id: 'SHOPEEPAY',
                title: 'ShopeePay',
                subtitle: 'Klik untuk hubungkan',
                logoUrl:
                    'https://upload.wikimedia.org/wikipedia/commons/thumb/f/fe/Shopee.svg/1200px-Shopee.svg.png',
              ),
              const SizedBox(height: 24),

              // --- 3. Kategori: Kartu Debit/Kredit ---
              const Text(
                'Kartu Debit/Kredit',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 16),

              // Item BCA
              _buildPaymentItem(
                id: 'BCA',
                title: 'BCA Debit',
                subtitle: bcaCardNumber,
                isCard: true,
              ),

              const SizedBox(height: 16),

              // Kotak Tambah Kartu Baru
              // (Menggunakan solid border agar praktis tanpa perlu package dotted_border)
              InkWell(
                onTap: () {
                  // [TODO: KONEK API] 3. Navigasi ke form tambah kartu
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF5F5), // Warna merah sangat pudar
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFF5D6D6),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEBEBEB),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.credit_card_outlined,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Tambahkan kartu baru untuk\npembayaran yang lebih cepat.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.black87,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // --- 4. Tombol Aksi Bawah ---
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    // [TODO: KONEK API] 4. Simpan pilihan metode pembayaran
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Metode $_selectedMethod dipilih!'),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF981A1A),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 5,
                    shadowColor: const Color(0xFF981A1A).withOpacity(0.5),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.add, color: Colors.white, size: 22),
                      SizedBox(width: 8),
                      Text(
                        'Tambah Metode Pembayaran',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // Helper Widget untuk List Metode Pembayaran
  Widget _buildPaymentItem({
    required String id,
    required String title,
    required String subtitle,
    String? logoUrl,
    bool isCard = false,
  }) {
    final isSelected = _selectedMethod == id;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedMethod = id; // Mengubah state saat diklik
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF981A1A).withOpacity(0.3)
                : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF981A1A).withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            // Ikon / Logo
            Container(
              width: 50,
              height: 35,
              decoration: BoxDecoration(
                color: isCard ? const Color(0xFF1E1E1E) : Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: isCard
                  ? const Center(
                      child: Text(
                        'BCA',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  : logoUrl != null
                  ? Padding(
                      padding: const EdgeInsets.all(6.0),
                      child: Image.network(logoUrl, fit: BoxFit.contain),
                    )
                  : const Icon(
                      Icons.account_balance_wallet,
                      color: Colors.grey,
                    ),
            ),
            const SizedBox(width: 16),

            // Teks Nama & Subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),

            // Custom Radio Button
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF981A1A)
                      : Colors.grey[400]!,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF981A1A),
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
