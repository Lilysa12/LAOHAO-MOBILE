import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'edit_profil_screen.dart';
import 'metode_pembayaran_screen.dart';
import 'syarat_ketentuan_screen.dart';
import 'voucher_screen.dart';
import 'bantuan_screen.dart';

class AkunScreen extends StatefulWidget {
  const AkunScreen({Key? key}) : super(key: key);

  @override
  State<AkunScreen> createState() => _AkunScreenState();
}

class _AkunScreenState extends State<AkunScreen> {
  final _supabase = Supabase.instance.client;
  String _userName = 'Memuat...';
  String _userContact = 'Memuat...';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // FUNGSI BACKEND UTAMA: Ambil profil user dari Supabase
  void _loadUserData() {
    final user = _supabase.auth.currentUser;
    if (user != null) {
      setState(() {
        _userName = user.userMetadata?['full_name'] ?? 'Pelanggan LaoHao';
        _userContact = user.email ?? user.phone ?? '-';
      });
    }
  }

  // FUNGSI BACKEND UTAMA: Proses Logout resmi dari server Supabase
  Future<void> _handleLogout(BuildContext context) async {
    try {
      await _supabase.auth.signOut(); // Menghapus sesi di HP dan Server
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal logout: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final String avatarUrl = 'https://ui-avatars.com/api/?name=${_userName.replaceAll(' ', '+')}&background=981A1A&color=fff';
    final String totalHemat = 'Rp 125.000';
    final String totalPoin = '2,450';
    final String appVersion = '2.4.1';

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text('AKUN', style: TextStyle(color: Color(0xFF981A1A), fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // PROFIL USER ASLI
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Row(
                children: [
                  CircleAvatar(radius: 30, backgroundImage: NetworkImage(avatarUrl)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_userName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                        const SizedBox(height: 4),
                        Text(_userContact, style: const TextStyle(fontSize: 13, color: Colors.grey)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, color: Color(0xFF981A1A)),
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfilScreen())).then((_) => _loadUserData());
                    },
                  )
                ],
              ),
            ),
            
            // MENU NAVIGASI LAINNYA
            _buildMenuSection(context),

            // TOMBOL LOGOUT
            Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton.icon(
                onPressed: () => _showLogoutDialog(context),
                icon: const Icon(Icons.logout, color: Colors.white),
                label: const Text('Keluar dari Akun', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF981A1A),
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('Versi Aplikasi $appVersion', style: const TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuSection(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          _buildMenuItem(context, icon: Icons.payment, title: 'Metode Pembayaran', screen: const MetodePembayaranScreen()),
          const Divider(height: 1),
          _buildMenuItem(context, icon: Icons.help_outline, title: 'Pusat Bantuan', screen: const BantuanScreen()),
          const Divider(height: 1),
          _buildMenuItem(context, icon: Icons.description_outlined, title: 'Syarat & Ketentuan', screen: const SyaratKetentuanScreen()),
        ],
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context, {required IconData icon, required String title, required Widget screen}) {
    return ListTile(
      leading: Icon(icon, color: Colors.black54),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => screen)),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Konfirmasi', style: TextStyle(fontWeight: FontWeight.bold)),
          content: const Text('Apakah Anda yakin ingin keluar dari akun ini?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _handleLogout(context); // Panggil fungsi server logout
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF981A1A)),
              child: const Text('Keluar', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}