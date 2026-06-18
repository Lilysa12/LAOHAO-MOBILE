import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class InputPromoScreen extends StatefulWidget {
  const InputPromoScreen({super.key});

  @override
  State<InputPromoScreen> createState() => _InputPromoScreenState();
}

class _InputPromoScreenState extends State<InputPromoScreen> {
  final TextEditingController _promoController = TextEditingController();
  final Color primaryRed = const Color(0xFF750300);
  bool _isLoading = false;

  // FUNGSI BACKEND UTAMA: Mengecek validitas kode promo di Supabase
  Future<void> _terapkanPromo() async {
    final kode = _promoController.text.trim();
    if (kode.isEmpty) {
      _showMessage('Kode promo tidak boleh kosong!', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Mencari kode promo di tabel 'promos'
      final response = await Supabase.instance.client
          .from('promos')
          .select()
          .eq('promo_code', kode) // Pastikan kamu punya kolom 'promo_code' di tabel promos
          .maybeSingle();

      if (response != null) {
        _showMessage('Promo ${response['title']} berhasil diterapkan!', isError: false);
        // Kembali ke halaman sebelumnya dan bawa data diskon (bisa disesuaikan nanti)
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) Navigator.pop(context, response); 
        });
      } else {
        _showMessage('Kode promo tidak valid atau sudah kadaluarsa.', isError: true);
      }
    } catch (e) {
      _showMessage('Terjadi kesalahan saat mengecek promo.', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showMessage(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: isError ? Colors.red : Colors.green),
    );
  }

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F8),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: primaryRed),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Masukkan Kode Promo', style: TextStyle(color: primaryRed, fontWeight: FontWeight.bold, fontSize: 18)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Punya kode promo?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  const Icon(Icons.confirmation_number_outlined, color: Colors.grey),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _promoController,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Ketik kodemu di sini...',
                        hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _terapkanPromo,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryRed,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isLoading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Terapkan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            )
          ],
        ),
      ),
    );
  }
}