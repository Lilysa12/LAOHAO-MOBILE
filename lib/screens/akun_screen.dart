import 'package:flutter/material.dart';
import 'edit_profil_screen.dart';
import 'metode_pembayaran_screen.dart';
import 'syarat_ketentuan_screen.dart';
import 'voucher_screen.dart';
import 'bantuan_screen.dart';

class AkunScreen extends StatelessWidget {
  const AkunScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // =========================================================================
    // [TODO: KONEK API] 1. VARIABEL PENAMPUNG DATA
    // Nanti semua variabel di bawah ini tidak lagi di-hardcode,
    // melainkan diambil dari model data (misal: userModel.nama, userModel.poin)
    // =========================================================================

    final String avatarUrl = 'https://randomuser.me/api/portraits/men/32.jpg';
    final String userName = 'Budi Santoso';
    final String userContact = 'budi.santoso@email.com • +62 812 3456 789';
    final String totalHemat = 'Rp 125.000'; // Format uang dari backend
    final String totalPoin = '2,450';
    final int newVoucherCount =
        3; // Angka dinamis dari jumlah voucher yang belum dibaca
    final String appVersion = '2.4.1'; // Bisa pakai package_info_plus nantinya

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
          'AKUN',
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
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // --- Bagian Profil ---
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 50,
                    // [TODO: KONEK API] 2. Mengambil URL gambar profil dari database
                    backgroundImage: NetworkImage(avatarUrl),
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFF981A1A),
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(8),
                    child: const Icon(
                      Icons.edit,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                // [TODO: KONEK API] 3. Menampilkan Nama User
                userName,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                // [TODO: KONEK API] 4. Menampilkan Email dan No HP User
                userContact,
                style: const TextStyle(fontSize: 13, color: Colors.grey),
              ),
              const SizedBox(height: 24),

              // --- Bagian Poin & Hemat ---
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F7F5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: Color(0xFF2C5E4A),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.account_balance_wallet,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Hemat',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.black54,
                                ),
                              ),
                              Text(
                                // [TODO: KONEK API] 5. Menampilkan Data Total Hemat
                                totalHemat,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFC107),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.workspace_premium_outlined,
                            color: Colors.black87,
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'POIN TERSEDIA',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              Text(
                                // [TODO: KONEK API] 6. Menampilkan Data Poin dari Database
                                totalPoin,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // --- Bagian Menu ---
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'PENGATURAN AKUN',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    color: Colors.grey,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildMenuItem(
                      icon: Icons.person_outline,
                      title: 'Edit Profil',
                      onTap: () {
                        // Perintah untuk pindah ke halaman EditProfilScreen
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const EditProfilScreen(),
                          ),
                        );
                      },
                    ),
                    _buildDivider(),
                    _buildMenuItem(
                      icon: Icons.payment,
                      title: 'Metode Pembayaran',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            // Panggil class dari metode_pembayaran_screen.dart
                            builder: (context) =>
                                const MetodePembayaranScreen(),
                          ),
                        );
                      },
                    ),
                    _buildDivider(),
                    _buildMenuItem(
                      icon: Icons.confirmation_number_outlined,
                      title: 'Voucher Saya',
                      // [TODO: KONEK API] 8. Menampilkan jumlah voucher baru jika ada
                      badgeText: newVoucherCount > 0
                          ? '$newVoucherCount BARU'
                          : null,
                      onTap: () {
                        // Routing ke halaman VoucherScreen
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const VoucherScreen(),
                          ),
                        );
                      },
                    ),
                    _buildDivider(),
                    _buildMenuItem(
                      icon: Icons.help_outline,
                      title: 'Bantuan',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const BantuanScreen(),
                          ),
                        );
                      },
                    ),
                    _buildDivider(),
                    _buildMenuItem(
                      icon: Icons.description_outlined,
                      title: 'Syarat & Ketentuan',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SyaratKetentuanScreen(),
                          ),
                        );
                      },
                    ),
                    _buildDivider(),
                    _buildMenuItem(
                      icon: Icons.logout,
                      title: 'Keluar',
                      isDestructive:
                          true, // Biar teksnya warna merah (kalau ada parameternya)
                      onTap: () {
                        _showLogoutDialog(
                          context,
                        ); // <--- Panggil popup-nya di sini
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              Text(
                'LAO-HAO APP VERSION $appVersion',
                style: const TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.bold,
                  color: Colors.black26,
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // Widget builder helper untuk memperingkas kodingan list menu
  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    String? badgeText,
    bool isDestructive = false,
    required VoidCallback onTap,
  }) {
    final color = isDestructive ? const Color(0xFF981A1A) : Colors.black87;
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: color,
          fontSize: 15,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (badgeText != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF981A1A),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                badgeText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
      onTap: onTap,
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      thickness: 1,
      color: Color(0xFFF0F0F0),
      indent: 16,
      endIndent: 16,
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true, // Bisa ditutup dengan klik luar kotak
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.0), // Ujung membulat
          ),
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize:
                  MainAxisSize.min, // Agar tinggi popup menyesuaikan isi
              children: [
                // 1. Ikon Bulat Merah Muda
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFCE8E8), // Merah muda pudar
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.logout,
                    color: Color(0xFF981A1A), // Merah gelap
                    size: 28,
                  ),
                ),
                const SizedBox(height: 24),

                // 2. Judul
                const Text(
                  'Keluar dari Akun?',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 12),

                // 3. Subjudul
                const Text(
                  'Apakah Anda yakin ingin keluar dari\nakun Lao-Hao?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF6B7280),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 32),

                // 4. Tombol Keluar (Merah)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // [TODO: KONEK API] Logika hapus token/session di sini
                      Navigator.pop(context); // Tutup popup-nya dulu

                      // Nanti tambahkan routing ke halaman Login di sini
                      // Navigator.pushReplacementNamed(context, '/login');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF981A1A),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Keluar',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // 5. Tombol Batal
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () {
                      Navigator.pop(context); // Menutup popup
                    },
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Batal',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87, // Warna teks hitam
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
