import 'package:flutter/material.dart';
import 'edit_profil_screen.dart'; // Import halaman Edit Profil yang baru dibuat

class AkunScreen extends StatefulWidget {
  const AkunScreen({super.key});

  @override
  State<AkunScreen> createState() => _AkunScreenState();
}

class _AkunScreenState extends State<AkunScreen> {
  // Variabel untuk Bottom Navigation (Akun ada di index 4)
  int _currentIndex = 4;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F8), // Warna krem sangat muda sesuai palet
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFA31D1D)),
          onPressed: () {}, // Nanti diisi untuk kembali ke Home
        ),
        title: const Text(
          'AKUN',
          style: TextStyle(color: Color(0xFFA31D1D), fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              _buildProfileHeader(),
              const SizedBox(height: 32),
              _buildWalletCards(),
              const SizedBox(height: 32),
              
              // Teks PENGATURAN AKUN
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'PENGATURAN AKUN',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54, letterSpacing: 1),
                ),
              ),
              const SizedBox(height: 16),
              _buildSettingsList(context),
              
              const SizedBox(height: 40),
              const Text(
                'LAO-HAO APP VERSION 2.4.1',
                style: TextStyle(fontSize: 10, color: Colors.grey, letterSpacing: 1.5, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // --- WIDGET KOMPONEN ---

  Widget _buildProfileHeader() {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center, 
          clipBehavior: Clip.none, 
          children: [
            // Foto Profil (Placeholder)
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08), 
                    blurRadius: 15, 
                    offset: const Offset(0, 5)
                  )
                ]
              ),
              child: const Icon(Icons.person, size: 60, color: Colors.grey), 
            ),
            // Tombol Edit kecil merah di sudut kanan bawah
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: 32, 
                height: 32, 
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFA31D1D),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(Icons.edit, size: 14, color: Colors.white), 
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'Budi Santoso',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        const SizedBox(height: 4),
        const Text(
          'budi.santoso@email.com • +62 812 3456 789',
          style: TextStyle(fontSize: 12, color: Colors.black54),
        ),
      ],
    );
  }

  Widget _buildWalletCards() {
    return Row(
      children: [
        // Kartu Hemat (Kiri) - Dikembalikan ke desain awal (terang) agar ikon hijau aslinya terlihat
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5), // Background abu-abu terang
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                // PROPERTI COLOR DIHAPUS agar warna hijau dari hemat.png aslimu keluar!
                Image.asset('assets/icons/hemat.png', width: 32, height: 32),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('Hemat', style: TextStyle(fontSize: 10, color: Colors.black54)),
                    Text('Rp 125rd', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
                  ],
                )
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        // Kartu Poin (Kanan)
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFC627), // Warna kuning sesuai palet
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: const Color(0xFFFFC627).withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))
              ]
            ),
            child: Row(
              children: [
                // PROPERTI COLOR DIHAPUS agar ikon poin.png aslimu keluar!
                Image.asset('assets/icons/poin.png', width: 32, height: 32),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('POIN TERSEDIA', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.black87)),
                    Text('2,450', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                  ],
                )
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsList(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 5))
        ]
      ),
      child: Column(
        children: [
          _buildListItem('assets/icons/profil.png', 'Edit Profil', onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const EditProfilScreen()));
          }),
          _buildDivider(),
          _buildListItem('assets/icons/alamat.png', 'Alamat Tersimpan'),
          _buildDivider(),
          _buildListItem('assets/icons/metodePembayaran.png', 'Metode Pembayaran'),
          _buildDivider(),
          _buildListItem('assets/icons/voucherSaya.png', 'Voucher Saya'),
          _buildDivider(),
          _buildListItem('assets/icons/bantuan.png', 'Bantuan & Pusat Dukungan'),
          _buildDivider(),
          _buildListItem('assets/icons/syaratKetentuan.png', 'Syarat & Ketentuan'),
          _buildDivider(),
          // Teks "Keluar" tetap merah, tapi ikonnya mengambil warna asli dari file PNG
          _buildListItem('assets/icons/keluar.png', 'Keluar', isRed: true),
        ],
      ),
    );
  }

  // Fungsi pembantu untuk membuat baris menu
  Widget _buildListItem(String iconPath, String title, {bool isRed = false, Widget? trailing, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap ?? () {},
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            // SAYA HAPUS LOGIKA PEWARNAAN DI SINI! 
            // Sekarang Flutter akan menampilkan warna persis seperti file PNG yang kamu download.
            Image.asset(
              iconPath, 
              width: 20, 
              height: 20, 
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  // Teks tetap merah jika isRed true (untuk menu Keluar)
                  color: isRed ? const Color(0xFFA31D1D) : Colors.black87,
                ),
              ),
            ),
            if (trailing != null) trailing,
            if (trailing != null) const SizedBox(width: 8),
            Icon(Icons.chevron_right, color: isRed ? const Color(0xFFA31D1D) : Colors.grey.shade400, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFA31D1D),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Divider(height: 1, color: Colors.grey.shade100),
    );
  }

  // --- WIDGET BOTTOM NAVIGATION BAR ---
  
  Widget _buildBottomNav() {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: _currentIndex,
      selectedItemColor: const Color(0xFFA31D1D), 
      unselectedItemColor: Colors.grey,
      selectedLabelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
      unselectedLabelStyle: const TextStyle(fontSize: 10),
      onTap: (index) {
        setState(() {
          _currentIndex = index;
        });
      },
      items: [
        _buildNavItem('assets/icons/home.png', 'Home', 0),
        _buildNavItem('assets/icons/menu.png', 'Menu', 1),
        _buildNavItem('assets/icons/voucher.png', 'Voucher', 2),
        _buildNavItem('assets/icons/pesanan.png', 'Pesanan', 3),
        _buildNavItem('assets/icons/akun.png', 'Akun', 4),
      ],
    );
  }

  BottomNavigationBarItem _buildNavItem(String iconPath, String label, int index) {
    return BottomNavigationBarItem(
      icon: Image.asset(
        iconPath,
        width: 24,
        height: 24,
        // Khusus Bottom Nav, warnanya tetap diatur kode agar bisa berubah saat di-klik
        color: _currentIndex == index ? const Color(0xFFA31D1D) : Colors.grey, 
      ),
      label: label,
    );
  }
}