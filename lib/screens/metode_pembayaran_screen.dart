import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MetodePembayaranScreen extends StatefulWidget {
  const MetodePembayaranScreen({Key? key}) : super(key: key);

  @override
  State<MetodePembayaranScreen> createState() => _MetodePembayaranScreenState();
}

class _MetodePembayaranScreenState extends State<MetodePembayaranScreen> {
  final _supabase = Supabase.instance.client;
  String _selectedMethod = 'QRIS'; // Default
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSavedPaymentMethod();
  }

  // Mengambil metode pembayaran favorit yang tersimpan di metadata akun user
  void _loadSavedPaymentMethod() {
    final user = _supabase.auth.currentUser;
    if (user != null && user.userMetadata != null) {
      setState(() {
        _selectedMethod = user.userMetadata!['preferred_payment'] ?? 'QRIS';
      });
    }
  }

  // FUNGSI BACKEND UTAMA: Menyimpan metode ke metadata
  Future<void> _savePaymentMethod() async {
    setState(() => _isLoading = true);
    try {
      await _supabase.auth.updateUser(
        UserAttributes(data: {'preferred_payment': _selectedMethod}),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Metode pembayaran utama berhasil disimpan!'), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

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
        title: const Text('Metode Pembayaran', style: TextStyle(color: Color(0xFF981A1A), fontWeight: FontWeight.bold, fontSize: 16)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('E-Wallet & Transfer', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 12),
            _buildPaymentOption(title: 'QRIS', subtitle: 'Scan semua E-Wallet & Bank', icon: Icons.qr_code_2, iconColor: Colors.blue),
            _buildPaymentOption(title: 'OVO', subtitle: 'Pembayaran praktis via OVO', icon: Icons.account_balance_wallet, iconColor: Colors.purple),
            _buildPaymentOption(title: 'GoPay', subtitle: 'Pembayaran praktis via GoPay', icon: Icons.account_balance_wallet, iconColor: Colors.green),
            
            const SizedBox(height: 24),
            const Text('Lainnya', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 12),
            _buildPaymentOption(title: 'Cash (Kasir)', subtitle: 'Bayar langsung di kasir', icon: Icons.money, iconColor: Colors.green.shade700),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(24.0),
        child: ElevatedButton(
          onPressed: _isLoading ? null : _savePaymentMethod,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF981A1A),
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: _isLoading 
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : const Text('Simpan Metode Pembayaran', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
        ),
      ),
    );
  }

  Widget _buildPaymentOption({required String title, required String subtitle, required IconData icon, required Color iconColor}) {
    bool isSelected = _selectedMethod == title;
    return GestureDetector(
      onTap: () => setState(() => _selectedMethod = title),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF981A1A).withOpacity(0.05) : Colors.white,
          border: Border.all(color: isSelected ? const Color(0xFF981A1A) : Colors.grey.shade300, width: isSelected ? 1.5 : 1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: iconColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
            Container(
              width: 22, height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: isSelected ? const Color(0xFF981A1A) : Colors.grey[400]!, width: 2),
              ),
              child: isSelected ? Center(child: Container(width: 10, height: 10, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF981A1A)))) : null,
            ),
          ],
        ),
      ),
    );
  }
}