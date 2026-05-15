import 'dart:async';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Controller untuk slider promo otomatis
  final PageController _promoController = PageController();
  int _promoCurrentPage = 0;
  Timer? _timer;

  // Variabel untuk Bottom Navigation
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Animasi auto-slide berjalan setiap 3 detik
    _timer = Timer.periodic(const Duration(seconds: 3), (Timer timer) {
      if (_promoCurrentPage < 2) {
        _promoCurrentPage++;
      } else {
        _promoCurrentPage = 0;
      }
      
      if (_promoController.hasClients) {
        _promoController.animateToPage(
          _promoCurrentPage,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeIn,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel(); 
    _promoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        // SingleChildScrollView ini yang membuat layar bisa di-scroll ke bawah
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 24),
                _buildLoyaltyPoints(),
                const SizedBox(height: 24),
                _buildPromoSlider(),
                const SizedBox(height: 24),
                _buildPilihanTerbaik(),
                const SizedBox(height: 24),
                _buildPesananTerakhir(),
                const SizedBox(height: 24),
                _buildMenuBaru(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- WIDGET KOMPONEN ---

  Widget _buildHeader() {
    return Row(
      children: [
        Image.asset('assets/icons/lokasi.png', width: 24, height: 24, color: Colors.black87),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'LOKASI ANDA',
                style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold),
              ),
              Text(
                'Laoban - Sudirman Branch',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        const Icon(Icons.keyboard_arrow_down, color: Colors.black),
      ],
    );
  }

  Widget _buildLoyaltyPoints() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'LOYALTY POINTS',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: const [
                  Text(
                    '2,450',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, height: 1),
                  ),
                  SizedBox(width: 4),
                  Text(
                    'Poin',
                    style: TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            right: -20,
            top: -20,
            bottom: -20,
            child: Container(
              width: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Colors.yellow.withOpacity(0.3), Colors.transparent],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildPromoSlider() {
    return Column(
      children: [
        SizedBox(
          height: 160,
          // PageView ini yang memungkinkan geser antar banner dengan jari
          child: PageView.builder(
            controller: _promoController,
            onPageChanged: (int page) {
              setState(() {
                _promoCurrentPage = page;
              });
            },
            itemCount: 3, 
            itemBuilder: (context, index) {
              return Container(
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  // Warna gelap sebagai ganti gambar yang error sebelumnya
                  color: Colors.grey.shade800, 
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                    ),
                  ),
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SPECIAL PROMO',
                        style: TextStyle(color: Colors.yellow, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Nikmati Kehangatan\nKopi & Kaya Toast',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (index) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              height: 6,
              width: _promoCurrentPage == index ? 20 : 6,
              decoration: BoxDecoration(
                color: _promoCurrentPage == index ? Colors.yellow.shade700 : Colors.grey.shade400,
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildPilihanTerbaik() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Pilihan Terbaik',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            GestureDetector(
              onTap: () {},
              child: const Text(
                'Lihat Semua',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 140,
          // ListView horizontal ini memungkinkan swipe ke kiri/kanan dengan jari
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(), // Menambah efek pantulan khas iOS/Android modern
            itemCount: 3, 
            itemBuilder: (context, index) {
              List<Color> cardColors = [const Color(0xFF355E4E), const Color(0xFFFFC107), const Color(0xFFE8505B)];
              List<String> labels = ['VOUCHER SAYA', 'PAKET HEMAT', 'PROMO SPESIAL'];
              List<String> titles = ['Diskon 50%\nMinuman Favorit', 'Lunch Kenyang\nNasi Lemak', 'Beli 1\nGratis 1'];
              List<String> subtitles = ['Berlaku s.d. 30 Nov 2024', 'Rp 35.000', 'Khusus Kopi Susu'];

              return Container(
                width: 240,
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColors[index],
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        labels[index],
                        style: TextStyle(
                          color: index == 1 ? Colors.black87 : Colors.white, 
                          fontSize: 10, 
                          fontWeight: FontWeight.bold
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      titles[index],
                      style: TextStyle(
                        color: index == 1 ? Colors.black87 : Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      subtitles[index],
                      style: TextStyle(
                        color: index == 1 ? Colors.black54 : Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPesananTerakhir() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pesanan Terakhir',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 5,
                offset: const Offset(0, 2),
              )
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300, 
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('Kopi Laoban', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    SizedBox(height: 4),
                    Text('10 Mei • Laoban Sudirman', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
              ),
              const Icon(Icons.receipt_long, color: Colors.grey),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMenuBaru() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Menu Baru',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            GestureDetector(
              onTap: () {},
              child: const Text(
                'Eksplor',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildMenuItem('Mie Laksa', 'Rp 48.000', true)),
            const SizedBox(width: 16),
            Expanded(child: _buildMenuItem('Teh Tarik Special', 'Rp 18.000', false)),
          ],
        )
      ],
    );
  }

  Widget _buildMenuItem(String title, String price, bool isNew) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 5,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Container(
                height: 120,
                decoration: const BoxDecoration(
                  color: Colors.grey, 
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                ),
              ),
              if (isNew)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.yellow.shade700,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text('NEW', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 4),
                Text(price, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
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
        color: _currentIndex == index ? const Color(0xFFA31D1D) : Colors.grey, 
      ),
      label: label,
    );
  }
}