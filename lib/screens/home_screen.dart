import 'dart:async';
import 'package:flutter/material.dart';
// === MERGE LOGIC: Hubungkan ke ApiService bawaan file baru ===
import '../services/api_service.dart';
// ============================================================
import 'menu_screen.dart';
import 'voucher_screen.dart';
import 'status_pesanan_screen.dart';
import 'detail_menu_screen.dart';
import 'checkout_screen.dart';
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

  Map<String, int> cartQuantities = {};
  int totalPrice = 0;
  String currentNote = "";

  // === MERGE LOGIC: Gunakan state data dari file baru ===
  List<Map<String, dynamic>> homeMenuItems = [];
  bool isLoading = true;
  final Color primaryRed = const Color(0xFF750300);
  // =====================================================

  // Helper format harga ribuan (48000 → "48.000")
  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }

  // === MERGE LOGIC: Ambil data asli dari ApiService milik file baru ===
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
        // === TERAPKAN LOOPING OTOMATIS DI SINI ===
        // Kode ini akan otomatis membuat 57 variasi menu tiruan
        // menggunakan link foto SmugMug kamu tanpa ngetik manual!
        homeMenuItems = List.generate(57, (index) {
          // Selang-seling nama menunya biar kelihatan variatif
          String namaMenu = index % 2 == 0
              ? 'Mie Laksa Spesial'
              : 'Teh Tarik Premium';
          int hargaMenu = index % 2 == 0 ? 48000 : 18000;
          String kategori = index % 2 == 0 ? 'Menu Baru' : 'Promo';

          return {
            'id': index + 1,
            'name': '$namaMenu #${index + 1}',
            'price': hargaMenu,
            'category': kategori,
            'image_url':
                'https://photos.smugmug.com/photos/i-VTWKsSr/0/LB4rdW49jvWwTrxq8jGS4bpPRfjfpGdkmftH7Zf2K/L/i-VTWKsSr-L.jpg',
          };
        });

        isLoading = false;
      });
    }
  }
  // ===================================================================

  void _updateCart(String name, int price, bool isAdding) {
    setState(() {
      int currentQty = cartQuantities[name] ?? 0;
      if (isAdding) {
        cartQuantities[name] = currentQty + 1;
        totalPrice += price;
      } else if (currentQty > 0) {
        cartQuantities[name] = currentQty - 1;
        totalPrice -= price;
        if (cartQuantities[name] == 0) cartQuantities.remove(name);
      }
    });
  }

  void _navigateToCheckout() async {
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
    } else {
      setState(() {
        cartQuantities.clear();
        totalPrice = 0;
        currentNote = "";
      });
    }
  }

  @override
  void initState() {
    super.initState();
    // === MERGE LOGIC: Picu fungsi load data pas init ===
    loadHomeMenus();
    // ==================================================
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

  void _showLocationModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pilih Lokasi Cabang',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const TextField(
                  decoration: InputDecoration(
                    hintText: 'Cari lokasi cabang...',
                    icon: Icon(Icons.search, color: Colors.grey),
                    border: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 250,
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _buildBranchOption('Laoban - Sudirman Branch'),
                    _buildBranchOption('Laoban - Purwokerto Branch'),
                    _buildBranchOption('Laoban - Ledug Branch'),
                    _buildBranchOption('Laoban - Banyumas Branch'),
                    _buildBranchOption('Laoban - Sokaraja Branch'),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBranchOption(String branchName) {
    return ListTile(
      onTap: () {
        setState(() => _selectedLocation = branchName);
        if (Navigator.canPop(context)) Navigator.pop(context);
      },
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.storefront, color: Color(0xFF981A1A)),
      title: Text(
        branchName,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      trailing: _selectedLocation == branchName
          ? const Icon(Icons.check_circle, color: Colors.green)
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: _buildHomeContent(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: cartQuantities.isNotEmpty
          ? _buildFloatingCart()
          : null,
    );
  }

  // === 100% LAYOUT LAMA DIPERTAHANKAN ===
  Widget _buildHomeContent() {
    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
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
              const SizedBox(height: 120),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return InkWell(
      onTap: _showLocationModal,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          children: [
            const Icon(Icons.location_on, size: 24, color: Colors.black87),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'LOKASI ANDA',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    _selectedLocation,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.keyboard_arrow_down, color: Colors.black),
          ],
        ),
      ),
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
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: const [
                  Text(
                    '2,450',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      height: 1,
                    ),
                  ),
                  SizedBox(width: 4),
                  Text(
                    'Poin',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPromoSlider() {
    return Column(
      children: [
        SizedBox(
          height: 160,
          child: PageView.builder(
            controller: _promoController,
            onPageChanged: (int page) =>
                setState(() => _promoCurrentPage = page),
            itemCount: 3,
            itemBuilder: (context, index) {
              return Container(
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade800,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.7),
                      ],
                    ),
                  ),
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'SPECIAL PROMO',
                        style: TextStyle(
                          color: Colors.yellow,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Nikmati Kehangatan\nKopi & Kaya Toast',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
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
          children: List.generate(
            3,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              height: 6,
              width: _promoCurrentPage == index ? 20 : 6,
              decoration: BoxDecoration(
                color: _promoCurrentPage == index
                    ? Colors.yellow.shade700
                    : Colors.grey.shade400,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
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
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SemuaPromoScreen()),
              ),
              child: const Text(
                'Lihat Semua',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 140,
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : homeMenuItems.length < 3
              ? const Center(child: Text("Menu kurang dari 3"))
              : ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: 3,
                  itemBuilder: (context, index) {
                    final List<Color> cardColors = [
                      const Color(0xFF355E4E),
                      const Color(0xFFFFC107),
                      const Color(0xFFE8505B),
                    ];
                    final List<String> labels = [
                      'VOUCHER SAYA',
                      'PAKET HEMAT',
                      'PROMO SPESIAL',
                    ];
                    final List<String> titles = [
                      'Diskon 50%\nMinuman Favorit',
                      'Lunch Kenyang\nNasi Lemak',
                      'Beli 1\nGratis 1',
                    ];
                    final List<String> subtitles = [
                      'Berlaku s.d. 30 Nov 2024',
                      'Rp 35.000',
                      'Khusus Kopi Susu',
                    ];

                    return GestureDetector(
                      onTap: () {
                        if (index == 0) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const VoucherScreen(),
                            ),
                          );
                        } else if (index == 1) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DetailMenuScreen(
                                item:
                                    homeMenuItems[2], // Dinamis mengacu ke data index ke-2
                                cartQuantities: cartQuantities,
                                cartTotalPrice: totalPrice,
                                onUpdateCart: _updateCart,
                              ),
                            ),
                          );
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SemuaPromoScreen(),
                            ),
                          );
                        }
                      },
                      child: Container(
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
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                labels[index],
                                style: TextStyle(
                                  color: index == 1
                                      ? Colors.black87
                                      : Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              titles[index],
                              style: TextStyle(
                                color: index == 1
                                    ? Colors.black87
                                    : Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              subtitles[index],
                              style: TextStyle(
                                color: index == 1
                                    ? Colors.black54
                                    : Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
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
        InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const StatusPesananScreen()),
          ),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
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
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: isLoading || homeMenuItems.isEmpty
                        ? const Icon(Icons.coffee, color: Colors.grey)
                        : Image.network(
                            homeMenuItems[0]['image_url'] ??
                                homeMenuItems[0]['image'] ??
                                '',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.coffee, color: Colors.grey),
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kopi Laoban',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '10 Mei • Laoban Sudirman',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.receipt_long, color: Colors.grey),
              ],
            ),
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
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MenuScreen()),
              ),
              child: const Text(
                'Eksplor',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        isLoading
            ? const Center(child: CircularProgressIndicator())
            : homeMenuItems.isEmpty
            ? const Center(child: Text("Tidak ada data menu."))
            : Row(
                children: [
                  Expanded(
                    child: _buildMenuItem(homeMenuItems[0], isNew: true),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: homeMenuItems.length > 1
                        ? _buildMenuItem(homeMenuItems[1], isNew: false)
                        : const SizedBox(),
                  ),
                ],
              ),
      ],
    );
  }

  Widget _buildMenuItem(Map<String, dynamic> item, {required bool isNew}) {
    // === MERGE LOGIC: Mengakomodasi key 'image_url' (file baru) maupun 'image' (file lama) ===
    String? imageUrl = item['image_url'] ?? item['image'];

    return InkWell(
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
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  height: 120,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.grey,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(12),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(12),
                    ),
                    child: (imageUrl != null && imageUrl.isNotEmpty)
                        ? Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return const Center(
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                                  color: Colors.grey.shade300,
                                  child: const Icon(
                                    Icons.fastfood,
                                    color: Colors.grey,
                                  ),
                                ),
                          )
                        : Container(
                            color: Colors.grey.shade300,
                            child: const Icon(
                              Icons.fastfood,
                              color: Colors.grey,
                            ),
                          ),
                  ),
                ),
                if (isNew)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.yellow.shade700,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'NEW',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['name'] ?? 'No Name',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Rp ${_formatPrice(item['price'] ?? 0)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingCart() {
    int totalQty = cartQuantities.values.fold(0, (sum, item) => sum + item);
    return SizedBox(
      width: MediaQuery.of(context).size.width - 40,
      height: 70,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF750300),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.shopping_basket_outlined, color: Colors.white),
            const SizedBox(width: 12),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$totalQty ITEMS',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Rp ${_formatPrice(totalPrice)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const Spacer(),
            InkWell(
              onTap: _navigateToCheckout,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDC424),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Text(
                      'Checkout',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    Icon(Icons.chevron_right, size: 18),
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
