import 'package:flutter/material.dart';
import 'checkout_screen.dart';
import 'detail_menu_screen.dart'; // Import halaman checkout

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  // Variabel Utama
  String selectedCategory = 'Main Dish';
  Map<String, int> cartQuantities = {};
  int totalPrice = 0;
  String currentNote = ""; // Variabel untuk menyimpan catatan dari Checkout

  final Color primaryRed = const Color(0xFF750300);

  final List<String> categories = [
    'Main Dish',
    'Snack',
    'Dimsum',
    'Toast',
    'Hot Drink',
    'Cold Drink',
    'Ice & Dessert',
    'Yuzu Series',
    'Havana Series',
  ];

  final List<Map<String, dynamic>> allMenuItems = [
    // TOAST
    {
      'name': 'Butter Kaya Toast',
      'price': 20000,
      'category': 'Toast',
      'label': 'FAVORITE',
    },
    {'name': 'Choco Toast', 'price': 18000, 'category': 'Toast', 'label': ''},
    {'name': 'Chessy Toast', 'price': 18000, 'category': 'Toast', 'label': ''},
    {'name': 'Peanut Toast', 'price': 18000, 'category': 'Toast', 'label': ''},
    {
      'name': 'Sugar Butter Toast',
      'price': 16000,
      'category': 'Toast',
      'label': '',
    },
    {
      'name': 'Telur Kampung 1/2 Matang',
      'price': 12000,
      'category': 'Toast',
      'label': '',
    },

    // MAIN DISH
    {
      'name': 'Mie Laksa',
      'price': 27000,
      'category': 'Main Dish',
      'label': 'BEST SELLER',
    },
    {
      'name': 'Nasi Lemak',
      'price': 30000,
      'category': 'Main Dish',
      'label': 'SIGNATURE',
    },
    {
      'name': 'Nasi Hainan',
      'price': 31000,
      'category': 'Main Dish',
      'label': '',
    },
    {
      'name': 'Mie Ayam Jasio',
      'price': 33000,
      'category': 'Main Dish',
      'label': '',
    },
    {
      'name': 'Mee Curry Uncle',
      'price': 34000,
      'category': 'Main Dish',
      'label': '',
    },

    // DIMSUM & SNACK
    {
      'name': 'Dimsum Udang Keju',
      'price': 23000,
      'category': 'Dimsum',
      'label': '',
    },
    {'name': 'Siomay Ayam', 'price': 18000, 'category': 'Dimsum', 'label': ''},
    {'name': 'Hakau', 'price': 21000, 'category': 'Dimsum', 'label': ''},
    {'name': 'Gyoza', 'price': 19000, 'category': 'Dimsum', 'label': ''},
    {
      'name': 'Pisang Goreng Wijen Kaya',
      'price': 23000,
      'category': 'Snack',
      'label': '',
    },
    {
      'name': 'Kulit Crispy Original',
      'price': 15000,
      'category': 'Snack',
      'label': '',
    },

    // DRINKS
    {
      'name': 'Kopi Laoban (Hot)',
      'price': 12000,
      'category': 'Hot Drink',
      'label': '',
    },
    {
      'name': 'Kopi Susu Laoban (Hot)',
      'price': 16000,
      'category': 'Hot Drink',
      'label': '',
    },
    {
      'name': 'Es Kopi Susu Laoban',
      'price': 18000,
      'category': 'Cold Drink',
      'label': '',
    },
    {
      'name': 'Es Teh Tarik',
      'price': 18000,
      'category': 'Cold Drink',
      'label': '',
    },
    {
      'name': 'Es Kopi Susu Havana',
      'price': 20000,
      'category': 'Havana Series',
      'label': '',
    },
  ];

  // Fungsi navigasi ke Checkout
  void _navigateToCheckout() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CheckoutScreen(
          cartQuantities: cartQuantities,
          totalPrice: totalPrice,
          allMenuItems: allMenuItems,
          initialNote: currentNote, // Mengirim catatan lama agar tetap muncul
        ),
      ),
    );

    if (result != null && result is String) {
      // Menerima kembali catatan jika customer menekan tombol back/tambah pesanan dari layar Checkout
      setState(() {
        currentNote = result;
      });
    } else {
      // LOGIKA BARU: Jika result null, artinya navigasi kembali dari halaman "Pembayaran Selesai"
      // yang menggunakan popUntil. Maka kita reset keranjang agar siap melayani pelanggan baru.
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
    List<Map<String, dynamic>> filteredMenu = allMenuItems
        .where((item) => item['category'] == selectedCategory)
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Menu Kami',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [IconButton(icon: const Icon(Icons.search), onPressed: () {})],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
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
          if (cartQuantities.isNotEmpty) _buildFloatingCart(),
        ],
      ),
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
              const Text(
                'Promo Paket',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF750300),
                ),
              ),
              Text(
                'LIHAT SEMUA',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: primaryRed,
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
                '35.000',
                '20%',
              ),
              _buildPromoCard(
                'Dimsum Party',
                '6 Varian Dimsum Pilihan',
                '88.000',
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
    String price,
    String diskon,
  ) {
    // 1. Kita buat "dummy data" agar formatnya sama dengan menu lainnya
    Map<String, dynamic> promoItem = {
      'name': title,
      // Hapus titik pada string "35.000" lalu ubah jadi angka 35000
      'price': int.parse(price.replaceAll('.', '')),
      'category': 'Promo',
    };

    // 2. Bungkus dengan InkWell agar bisa diklik
    return InkWell(
      onTap: () {
        // 3. Panggil halaman Detail Menu
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailMenuScreen(
              item: promoItem, // Lempar dummy data yang barusan dibuat
              cartQuantities: cartQuantities,
              cartTotalPrice: totalPrice,
              onUpdateCart: _updateCart,
            ),
          ),
        );
      },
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
              child: const Center(child: Icon(Icons.image, color: Colors.grey)),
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
                        'Rp $price',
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

    // [REVISI DI SINI]: Kita tambahkan InkWell agar card-nya bisa diklik
    return InkWell(
      onTap: () {
        // [REVISI DI SINI]: Perintah pindah ke halaman Detail
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailMenuScreen(
              item: item,
              cartQuantities: cartQuantities,
              cartTotalPrice: totalPrice,
              onUpdateCart: _updateCart,
            ),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16),

      // Di bawah ini adalah Container bawaanmu yang dimasukkan ke dalam child InkWell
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
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                ),
                child: const Center(
                  child: Icon(Icons.image, color: Colors.grey),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['name'],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Rp ${item['price']}',
                    style: TextStyle(
                      color: primaryRed,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // [PENTING]: Bungkus tombol Add/Plus-Minus pakai GestureDetector
                  // agar kliknya tidak bentrok dengan klik buka detail menu
                  GestureDetector(
                    onTap: () {},
                    child: qty == 0
                        ? Align(
                            alignment: Alignment.centerRight,
                            child: InkWell(
                              onTap: () => _updateCart(
                                item['name'],
                                item['price'],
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
                                  item['price'],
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
                                  item['price'],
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
    return Positioned(
      bottom: 20,
      left: 20,
      right: 20,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: primaryRed,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 15),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.shopping_basket_outlined, color: Colors.white),
            const SizedBox(width: 12),
            Column(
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
                  'Rp $totalPrice',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const Spacer(),
            // Hubungkan tombol Checkout ke fungsi navigasi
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
