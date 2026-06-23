import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/api_service.dart';
import 'checkout_screen.dart';
import 'detail_menu_screen.dart';
import 'semua_promo_paket_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  @override
  void initState() {
    super.initState();
    loadMenus();
  }

  String selectedCategory = 'Main Dish';
  List<Map<String, dynamic>> allMenuItems = [];
  bool isLoading = true;
  Map<String, int> cartQuantities = {};
  int totalPrice = 0;
  String currentNote = "";

  Future<void> loadMenus() async {
    try {
      final menus = await ApiService.getMenus();
      print('JUMLAH MENU DARI LARAVEL: ${menus.length}');
      setState(() {
        allMenuItems = List<Map<String, dynamic>>.from(menus);
        isLoading = false;
      });
    } catch (e) {
      print('LARAVEL EROR, BELOK LANGSUNG KE DATABASE PUSAT SUPABASE: $e');
      try {
        final supabaseUrl = 'https://supabase.com/dashboard/project/jxeaplzfgydytostlvmi';
        final supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imp4ZWFwbHpmZ3lkeXRvc3Rsdm1pIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzU5ODE1MzMsImV4cCI6MjA5MTU1NzUzM30.rdITJUsZwc-kX029j39TiyMDlTEYyPtUF1xsrBPli3s';

        if (!Supabase.instance.client.headers.containsKey('Authorization')) {
          await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
        }

        final List<dynamic> dataMenusAsli = await Supabase.instance.client
            .from('menus')
            .select()
            .order('id', ascending: true);

        print(
          'SUKSES BYPASS! JUMLAH MENU ASLI SUPABASE: ${dataMenusAsli.length}',
        );

        setState(() {
          allMenuItems = List<Map<String, dynamic>>.from(dataMenusAsli);
          isLoading = false;
        });
      } catch (supabaseError) {
        print('Koneksi Supabase Darurat Gagal: $supabaseError');
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  final Color primaryRed = const Color(0xFF750300);

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }

  final List<String> categories = [
    'Main Dish',
    'Snack',
    'Dimsum',
    'Hot Drink',
    'Cold Drink',
    'Ice & Dessert',
  ];

  void _navigateToCheckout() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CheckoutScreen(
          cartQuantities: cartQuantities,
          totalPrice: totalPrice,
          allMenuItems: allMenuItems,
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

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    List<Map<String, dynamic>> filteredMenu = allMenuItems
        .where((item) => item['category'] == selectedCategory)
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios_new,
                  color: Colors.black,
                  size: 20,
                ),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: Text(
          'Menu Kami',
          style: TextStyle(
            color: primaryRed,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSearchBar(),
            _buildPromoSection(),
            _buildCategoryTabs(),
            _buildProductGrid(filteredMenu),
            const SizedBox(height: 120),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: cartQuantities.isNotEmpty
          ? _buildFloatingCart()
          : null,
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          children: [
            Icon(Icons.search, color: Colors.grey),
            SizedBox(width: 12),
            Text(
              'Cari menu favoritmu...',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPromoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Promo Paket',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: primaryRed,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SemuaPromoPaketScreen(),
                  ),
                ),
                child: Text(
                  'LIHAT SEMUA',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: primaryRed,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 180,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(left: 20),
            children: [
              _buildPromoCard(
                'Paket Kenyang Pagi',
                'Kopi O + Roti Bakar + Telur...',
                '35000',
                '20%',
              ),
              _buildPromoCard(
                'Dimsum Party',
                '6 Varian Dimsum Pilihan',
                '88000',
                '15%',
              ),
              Padding(
                padding: const EdgeInsets.only(right: 20),
                child: Center(
                  child: CircleAvatar(
                    backgroundColor: Colors.white,
                    child: Icon(Icons.chevron_right, color: primaryRed),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPromoCard(
    String title,
    String desc,
    String priceRaw,
    String diskon,
  ) {
    final int parsedPrice = int.tryParse(priceRaw) ?? 0;
    final Map<String, dynamic> promoItem = {
      'name': title,
      'price': parsedPrice,
      'category': 'Promo',
    };

    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DetailMenuScreen(
            item: promoItem,
            cartQuantities: cartQuantities,
            cartTotalPrice: totalPrice,
            onUpdateCart: _updateCart,
          ),
        ),
      ),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 280,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
          ],
        ),
        child: Column(
          children: [
            Container(
              height: 80,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: Image.network(
                  'https://photos.smugmug.com/photos/i-VTWKsSr/0/LB4rdW49jvWwTrxq8jGS4bpPRfjfpGdkmftH7Zf2K/L/i-VTWKsSr-L.jpg',
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const Center(
                    child: Icon(Icons.image, color: Colors.grey),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Rp ${_formatPrice(parsedPrice)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF6D5200),
                        ),
                      ),
                      Text(
                        'HEMAT $diskon',
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Row(
        children: categories.map((cat) {
          bool isSelected = selectedCategory == cat;
          return GestureDetector(
            onTap: () => setState(() => selectedCategory = cat),
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? primaryRed : Colors.white,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color: isSelected ? primaryRed : Colors.grey.shade300,
                ),
              ),
              child: Text(
                cat,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.grey,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildProductGrid(List<Map<String, dynamic>> menu) {
    if (menu.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40.0),
          child: Text('Tidak ada varian menu di kategori ini.'),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.62,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: menu.length,
        itemBuilder: (context, index) => _buildProductCard(menu[index]),
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> item) {
    int qty = cartQuantities[item['name']] ?? 0;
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
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFFEEEEEE),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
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
                          errorBuilder: (context, error, stackTrace) {
                            print("Gagal memuat gambar: $error");
                            return const Center(
                              child: Icon(
                                Icons.broken_image,
                                color: Colors.grey,
                                size: 32,
                              ),
                            );
                          },
                        )
                      : const Center(
                          child: Icon(
                            Icons.image,
                            color: Colors.grey,
                            size: 32,
                          ),
                        ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['name'] ?? 'Menu',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Rp ${_formatPrice(int.parse(item['price'].toString()))}',
                    style: TextStyle(
                      color: primaryRed,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  qty == 0
                      ? Align(
                          alignment: Alignment.centerRight,
                          child: InkWell(
                            onTap: () => _updateCart(
                              item['name'],
                              int.parse(item['price'].toString()),
                              true,
                            ),
                            child: CircleAvatar(
                              radius: 14,
                              backgroundColor: primaryRed,
                              child: const Icon(
                                Icons.add,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            InkWell(
                              onTap: () => _updateCart(
                                item['name'],
                                int.parse(item['price'].toString()),
                                false,
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  border: Border.all(color: primaryRed),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.remove,
                                  size: 14,
                                  color: primaryRed,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              child: Text(
                                '$qty',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () => _updateCart(
                                item['name'],
                                int.parse(item['price'].toString()),
                                true,
                              ),
                              child: CircleAvatar(
                                radius: 12,
                                backgroundColor: primaryRed,
                                child: const Icon(
                                  Icons.add,
                                  color: Colors.white,
                                  size: 14,
                                ),
                              ),
                            ),
                          ],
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
          color: primaryRed,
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
                        color: Colors.black,
                      ),
                    ),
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
