import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // Import SDK Supabase
import 'pembayaran_screen.dart';

class KonfirmasiPesananScreen extends StatefulWidget {
  final int subtotal;
  final Map<String, int> cartQuantities;
  final String note;

  const KonfirmasiPesananScreen({
    super.key,
    required this.subtotal,
    required this.cartQuantities,
    required this.note,
  });

  @override
  State<KonfirmasiPesananScreen> createState() => _KonfirmasiPesananScreenState();
}

class _KonfirmasiPesananScreenState extends State<KonfirmasiPesananScreen> {
  final TextEditingController _noMejaController = TextEditingController();
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _noHpController = TextEditingController();

  final Color primaryRed = const Color(0xFF750300);
  
  // Inisialisasi Supabase Client untuk mengambil session user aktif
  final SupabaseClient _supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _loadCurrentUserData();
  }

  // FUNGSI BACKEND UTAMA: Mengambil data user yang sedang login di Supabase Auth
  void _loadCurrentUserData() {
    final user = _supabase.auth.currentUser;
    if (user != null) {
      setState(() {
        // Mengambil nama lengkap dari user_metadata yang didaftarkan saat sign up
        _namaController.text = user.userMetadata?['full_name'] ?? "";
        // Mengambil email atau phone dari data kredensial akun
        _noHpController.text = user.phone ?? user.email ?? "";
      });
    }
  }

  @override
  void dispose() {
    _noMejaController.dispose();
    _namaController.dispose();
    _noHpController.dispose();
    super.dispose();
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }

  @override
  Widget build(BuildContext context) {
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
          'Konfirmasi Pesanan',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Informasi Pelanggan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(height: 20),

            // FORM INPUT NOMOR MEJA (Wajib diisi customer)
            _buildInputField(
              label: 'NOMOR MEJA',
              hint: 'Contoh: 05',
              controller: _noMejaController,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 18),

            // FORM NAMA (Otomatis terisi dari Supabase)
            _buildInputField(
              label: 'NAMA LENGKAP',
              hint: 'Nama Anda',
              controller: _namaController,
              isReadOnly: true, // Di-lock agar sesuai akun login
            ),
            const SizedBox(height: 18),

            // FORM KONTAK (Otomatis terisi dari Supabase)
            _buildInputField(
              label: 'NOMOR TELEPON / EMAIL',
              hint: '08xxxxxxxxxx',
              controller: _noHpController,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 40),

            // TOMBOL LANJUT KE PEMBAYARAN
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  if (_noMejaController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Nomor meja harus diisi sebelum melanjutkan!')),
                    );
                    return;
                  }

                  // Mengirimkan data dinamis ke halaman berikutnya
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PembayaranScreen(
                        subtotal: widget.subtotal,
                        cartQuantities: widget.cartQuantities,
                        note: widget.note,
                        customerName: _namaController.text,
                        phoneNumber: _noHpController.text,
                        tableNumber: _noMejaController.text,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryRed,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Lanjut ke Pembayaran', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward, color: Colors.white, size: 18),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    bool isReadOnly = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.grey, letterSpacing: 0.8),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          readOnly: isReadOnly,
          keyboardType: keyboardType,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
            filled: true,
            fillColor: isReadOnly ? const Color(0xFFF8F9FA) : const Color(0xFFF3F4F6),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.transparent),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primaryRed, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}