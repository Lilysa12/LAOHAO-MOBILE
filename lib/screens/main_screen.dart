import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_screen.dart';
import 'akun_screen.dart';
import 'voucher_screen.dart';
import 'menu_screen.dart';
import 'status_pesanan_screen.dart';

class MainScreen extends StatefulWidget {
  final int initialIndex;
  const MainScreen({super.key, this.initialIndex = 0});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late int _currentIndex;
  String _tableNumber = '';

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _loadTableNumber();
  }

  Future<void> _loadTableNumber() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _tableNumber = prefs.getString('table_number') ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      const HomeScreen(),
      const MenuScreen(),
      const VoucherScreen(),
      StatusPesananScreen(tableNumber: _tableNumber),
      const AkunScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        selectedItemColor: const Color(0xFF750300),
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          // ✅ Refresh tableNumber setiap kali tab Pesanan dibuka
          if (index == 3) _loadTableNumber();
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
      ),
    );
  }

  BottomNavigationBarItem _buildNavItem(
    String iconPath,
    String label,
    int index,
  ) {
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
