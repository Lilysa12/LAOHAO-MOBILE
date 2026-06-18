import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart'; // Menghubungkan ke Backend Supabase Service
import 'checkout_screen.dart';
import 'detail_menu_screen.dart';
import 'semua_promo_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _promoController = PageController();
  int _promoCurrentPage = 0;
  Timer? _timer;
  String _selectedLocation = 'Laoban - Sudirman Branch';

  // State Manajemen Keranjang Belanja Sementara
  Map<String, int> cartQuantities = {};
  int totalPrice = 0;
  String currentNote = "";

  // State Backend Data Supabase
  List<Map<String, dynamic>> homeMenuItems = [];
  bool isLoading = true;
  final Color primaryRed = const Color(0xFF750300);

  @override
  void initState() {
    super.initState();
    loadHomeMenus(); // Mengambil data menu asli dari Supabase saat halaman dibuka
    _startPromoTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _promoController.dispose();
    super.dispose();
  }

  // FUNGSI BACKEND UTAMA: Menarik data real dari tabel 'menus' di Supabase
  Future<void> loadHomeMenus() async {
    try {
      final menus = await ApiService.getMenus();
      setState(() {
        homeMenuItems = List<Map<String, dynamic>>.from(menus);
        isLoading = false;
      });
    } catch (e) {
      print('ERROR HOME API: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  // Pengatur slider promo otomatis
  void _startPromoTimer() {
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

  // Helper format harga ribuan (48000 → "48.000")
  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }

  // Sinkronisasi data perubahan jumlah keranjang
  void _updateCart(String name, int price, bool isAdding) {
    setState(() {
      if (isAdding) {
        cartQuantities[name] = (cartQuantities[name] ?? 0) + 1;
        totalPrice += price;
      } else {
        if (cartQuantities.containsKey(name)) {
          cartQuantities[name] = cartQuantities[name]! - 1;
          totalPrice -= price;
          if (cartQuantities[name] == 0) {
            cartQuantities.remove(name);
          }
        }
      }
    });
  }

  void _navigateToCheckout() async {
    if (cartQuantities.isEmpty) return;
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CheckoutScreen(
          cartQuantities: cartQuantities,
          totalPrice: totalPrice,
          allMenuItems: homeMenuItems,
          initialNote: currentNote,
        ),
      ),
    );
    if (result != null && result is String) {
      setState(() {
        currentNote = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    int totalQty = cartQuantities.values.fold(0, (sum, item) => sum + item);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. TOP HEADER & LOKASI BRANCH
                  _buildHeaderSection(),

                  // 2. BANNER PROMO SLIDER
                  _buildPromoSlider(),

                  const SizedBox(height: 24),

                  // 3. DAFTAR MENU REKOMENDASI (REAL SUPABASE DATA)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Rekomendasi Menu',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                        TextButton(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SemuaPromoScreen())),
                          child: Text('Lihat Semua', style: TextStyle(color: primaryRed, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // KONDISI LOADING ATAU TAMPIL DATA
                  isLoading
                      ? const Center(child: Padding(padding: EdgeInsets.all(40.0), child: CircularProgressIndicator()))
                      : _buildMenuGridSection(),
                ],
              ),
            ),
          ),

          // 4. STICKY BOTTOM BAR CHECKOUT
          if (totalQty > 0) _buildStickyBottomBar(totalQty),
        ],
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Selamat Datang di,', style: TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.location_on, color: primaryRed, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    _selectedLocation,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87),
                  ),
                ],
              ),
            ],
          ),
          CircleAvatar(
            backgroundColor: Colors.grey[200],
            child: Icon(Icons.notifications_none, color: primaryRed),
          )
        ],
      ),
    );
  }

  Widget _buildPromoSlider() {
    return SizedBox(
      height: 160,
      child: PageView(
        controller: _promoController,
        onPageChanged: (index) => setState(() => _promoCurrentPage = index),
        children: [
          _buildPromoCard('assets/images/banner1.png', Colors.amber),
          _buildPromoCard('assets/images/banner2.png', Colors.teal),
          _buildPromoCard('assets/images/banner3.png', Colors.redAccent),
        ],
      ),
    );
  }

  Widget _buildPromoCard(String imagePath, Color fallbackColor) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: fallbackColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.asset(
          imagePath,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => const Center(
            child: Icon(Icons.broken_image, color: Colors.white, size: 40),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuGridSection() {
    if (homeMenuItems.isEmpty) {
      return const Center(child: Text('Tidak ada menu tersedia saat ini.'));
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.75,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: homeMenuItems.length > 4 ? 4 : homeMenuItems.length, // Menampilkan maks 4 item di beranda
        itemBuilder: (context, index) {
          final item = homeMenuItems[index];
          String name = item['name'] ?? 'Menu';
          int price = item['price'] ?? 0;
          int qty = cartQuantities[name] ?? 0;

          return GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailMenuScreen(
                  item: item,
                  cartQuantities: cartQuantities,
                  cartTotalPrice: totalPrice,
                  onUpdateCart: _updateCart,
                ),
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                      ),
                      child: const Center(child: Icon(Icons.fastfood, color: Colors.grey, size: 32)),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Rp ${_formatPrice(price)}', style: TextStyle(color: primaryRed, fontWeight: FontWeight.bold, fontSize: 13)),
                            qty == 0
                                ? InkWell(
                                    onTap: () => _updateCart(name, price, true),
                                    child: CircleAvatar(radius: 12, backgroundColor: primaryRed, child: const Icon(Icons.add, size: 14, color: Colors.white)),
                                  )
                                : Row(
                                    children: [
                                      InkWell(onTap: () => _updateCart(name, price, false), child: const Icon(Icons.remove_circle, size: 20, color: Colors.grey)),
                                      Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: Text('$qty', style: const TextStyle(fontWeight: FontWeight.bold))),
                                      InkWell(onTap: () => _updateCart(name, price, true), child: Icon(Icons.add_circle, size: 20, color: primaryRed)),
                                    ],
                                  )
                          ],
                        )
                      ],
                    ),
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStickyBottomBar(int totalQty) {
    return Positioned(
      bottom: 16,
      left: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: primaryRed,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: primaryRed.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$totalQty ITEMS', style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold)),
                Text('Rp ${_formatPrice(totalPrice)}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
            const Spacer(),
            InkWell(
              onTap: _navigateToCheckout,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(color: const Color(0xFFFDC424), borderRadius: BorderRadius.circular(12)),
                child: const Row(
                  children: [
                    Text('Checkout', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black)),
                    Icon(Icons.chevron_right, size: 18, color: Colors.black),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}