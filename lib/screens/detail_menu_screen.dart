import 'package:flutter/material.dart';

class DetailMenuScreen extends StatefulWidget {
  final Map<String, dynamic> item;
  final Map<String, int> cartQuantities;
  final int cartTotalPrice;
  final Function(String, int, bool) onUpdateCart; // Remot kontrol ke MenuScreen

  const DetailMenuScreen({
    Key? key,
    required this.item,
    required this.cartQuantities,
    required this.cartTotalPrice,
    required this.onUpdateCart,
  }) : super(key: key);

  @override
  State<DetailMenuScreen> createState() => _DetailMenuScreenState();
}

class _DetailMenuScreenState extends State<DetailMenuScreen> {
  late Map<String, int> localCart;
  late int localTotalPrice;

  @override
  void initState() {
    super.initState();
    // Salin data keranjang dari MenuScreen saat halaman detail dibuka
    localCart = Map.from(widget.cartQuantities);
    localTotalPrice = widget.cartTotalPrice;
  }

  // Fungsi untuk update keranjang secara lokal & global
  void _updateLocalCart(bool isAdding) {
    String name = widget.item['name'];
    int price = widget.item['price'];

    setState(() {
      int currentQty = localCart[name] ?? 0;
      if (isAdding) {
        localCart[name] = currentQty + 1;
        localTotalPrice += price;
      } else if (currentQty > 0) {
        localCart[name] = currentQty - 1;
        localTotalPrice -= price;
        if (localCart[name] == 0) localCart.remove(name);
      }
    });

    // Panggil remot kontrol untuk update keranjang utama di MenuScreen
    widget.onUpdateCart(name, price, isAdding);
  }

  @override
  Widget build(BuildContext context) {
    int currentItemQty = localCart[widget.item['name']] ?? 0;
    int totalItemsInCart = localCart.values.fold(0, (sum, item) => sum + item);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF981A1A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Detail Menu',
          style: TextStyle(
            color: Color(0xFF981A1A),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey.shade100, height: 1),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Gambar Makanan
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: double.infinity,
                    height: 220,
                    color: Colors.grey.shade200,
                    child: const Center(
                      child: Icon(Icons.fastfood, color: Colors.grey, size: 50),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Judul Makanan (Dinamis)
                Text(
                  widget.item['name'],
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),

                // Deskripsi (Dummy sementara karena di list menu belum ada deskripsi)
                const Text(
                  'Sajian lezat dengan bumbu rahasia pilihan yang memanjakan lidah Anda. Cocok dinikmati kapan saja.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF6B7280),
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 24),

                // Kotak Catatan
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const TextField(
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Tambah catatan (opsional)',
                      hintStyle: TextStyle(color: Colors.grey, fontSize: 13),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Harga & Tombol Add / Plus-Minus
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Rp ${widget.item['price']}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF981A1A),
                      ),
                    ),
                    currentItemQty == 0
                        ? ElevatedButton(
                            onPressed: () => _updateLocalCart(true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFCE8E8),
                              foregroundColor: const Color(0xFF981A1A),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.add, size: 16),
                                SizedBox(width: 4),
                                Text(
                                  'Add',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          )
                        : Row(
                            children: [
                              InkWell(
                                onTap: () => _updateLocalCart(false),
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: const Color(0xFF981A1A),
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.remove,
                                    size: 16,
                                    color: Color(0xFF981A1A),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: Text(
                                  '$currentItemQty',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              InkWell(
                                onTap: () => _updateLocalCart(true),
                                child: CircleAvatar(
                                  radius: 16,
                                  backgroundColor: const Color(0xFF981A1A),
                                  child: const Icon(
                                    Icons.add,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ],
                ),
                const SizedBox(
                  height: 100,
                ), // Jarak supaya teks tidak tertutup sticky bar
              ],
            ),
          ),

          // --- Sticky Bar Keranjang Checkout (Hanya Muncul jika ada barang di keranjang) ---
          if (totalItemsInCart > 0)
            Positioned(
              bottom: 24,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF981A1A),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF981A1A).withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.shopping_cart_outlined,
                            color: Colors.white,
                          ),
                        ),
                        Positioned(
                          top: -2,
                          right: -2,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFC107),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFF981A1A),
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total ($totalItemsInCart item)',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Rp $localTotalPrice',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: () {
                        // Kembali ke menu lalu otomatis buka checkout (Opsional untuk integrasi nanti)
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFC107),
                        foregroundColor: Colors.black87,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      child: const Row(
                        children: [
                          Text(
                            'Simpan',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
