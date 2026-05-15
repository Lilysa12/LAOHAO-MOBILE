import 'package:flutter/material.dart';
import 'home_screen.dart'; 
import 'akun_screen.dart'; 
import 'voucher_screen.dart';
import 'menu_screen.dart';
import 'status_pesanan_screen.dart';
import 'riwayat_pesanan_screen.dart'; // <-- 1. Import file riwayat yang baru dibuat

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0; 

  // Daftar halaman utama
  final List<Widget> _pages = [
    const HomeScreen(),                         
    const MenuScreen(),                         
    const VoucherScreen(),                      
    const StatusPesananScreen(),                
    const AkunScreen(),                         
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: _currentIndex,
      selectedItemColor: const Color(0xFF750300), 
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
        color: _currentIndex == index ? const Color(0xFF750300) : Colors.grey, 
      ),
      label: label,
    );
  }
}