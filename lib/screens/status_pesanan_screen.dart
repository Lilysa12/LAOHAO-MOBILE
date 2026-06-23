import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'riwayat_pesanan_screen.dart';
import 'dart:convert'; // Tambahkan ini untuk membaca JSON

class StatusPesananScreen extends StatefulWidget {
  final String tableNumber;
  const StatusPesananScreen({super.key, required this.tableNumber});

  @override
  State<StatusPesananScreen> createState() => _StatusPesananScreenState();
}

class _StatusPesananScreenState extends State<StatusPesananScreen> {
  final Color primaryRed = const Color(0xFF750300);
  final Color darkGreen = const Color(0xFF165C39);

  bool isProcessingTab = true;

  final _supabase = Supabase.instance.client;

  Future<void> _launchWhatsApp() async {
    final Uri whatsappUrl = Uri.parse(
      'https://api.whatsapp.com/send/?phone=6282244503221&text=Halo+Admin+Lao-Hao+saya+mengalami+kendala+pesanan+dan+butuh+bantuan&type=phone_number&app_absent=0',
    );
    if (await canLaunchUrl(whatsappUrl)) {
      await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal membuka WhatsApp.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9FAFB),
        elevation: 0,
        centerTitle: false,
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
          'STATUS PESANAN',
          style: TextStyle(
            color: primaryRed,
            fontWeight: FontWeight.w900,
            fontSize: 16,
            letterSpacing: 0.5,
          ),
        ),
      ),
      body: Column(
        children: [
          // TAB CUSTOM
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFEFEFEF),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              children: [
                _buildTabButton("Sedang Diproses", isProcessingTab, () {
                  setState(() => isProcessingTab = true);
                }),
                _buildTabButton("Riwayat", !isProcessingTab, () {
                  setState(() => isProcessingTab = false);
                }),
              ],
            ),
          ),

          // KONTEN DINAMIS
          Expanded(
            child: isProcessingTab
                ? _buildRealTimeOrderStatus()
                : RiwayatPesananScreen(
                    tableNumber: widget.tableNumber,
                  ), // ✅ Ubah baris ini
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(String label, bool isActive, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(30),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                    ),
                  ]
                : [],
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isActive ? primaryRed : Colors.grey,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // =============================================
  // REAL-TIME SUPABASE STREAM
  // =============================================
  Widget _buildRealTimeOrderStatus() {
    // ✅ Jika tableNumber kosong, tampilkan pesan khusus
    if (widget.tableNumber.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.table_restaurant, size: 80, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            const Text(
              'Nomor meja belum diketahui.',
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
            const SizedBox(height: 8),
            const Text(
              'Silakan lakukan pemesanan terlebih dahulu.',
              style: TextStyle(color: Colors.grey, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    // ✅ Hanya 2 status yang dianggap aktif (pending & cooking)
    // "selesai" → otomatis pindah ke Riwayat
    // ✅ Tambahkan 'ready' agar saat kasir klik sajikan, pesanan tidak langsung hilang
    const activeStatuses = ['pending', 'cooking', 'ready'];

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _supabase
          .from('orders')
          .stream(primaryKey: ['id'])
          .eq('table_number', widget.tableNumber), // ✅ Filter per meja
      builder: (context, snapshot) {
        // Debug log — hapus setelah masalah selesai
        debugPrint('=== STATUS PESANAN DEBUG ===');
        debugPrint('tableNumber: ${widget.tableNumber}');
        debugPrint('connectionState: ${snapshot.connectionState}');
        debugPrint('hasData: ${snapshot.hasData}');
        debugPrint('dataLength: ${snapshot.data?.length}');
        if (snapshot.data != null && snapshot.data!.isNotEmpty) {
          debugPrint('status order[0]: ${snapshot.data![0]['status']}');
          debugPrint(
            'table_number order[0]: ${snapshot.data![0]['table_number']}',
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Terjadi kesalahan: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return _buildEmptyState();
        }

        final allOrders = List<Map<String, dynamic>>.from(snapshot.data!);
        allOrders.sort(
          (a, b) =>
              b['created_at'].toString().compareTo(a['created_at'].toString()),
        );

        // ✅ Filter hanya pesanan yang statusnya AKTIF
        final activeOrders = allOrders
            .where(
              (o) => activeStatuses.contains(
                (o['status'] ?? 'pending').toString().toLowerCase(),
              ),
            )
            .toList();

        debugPrint('activeOrders count: ${activeOrders.length}');

        if (activeOrders.isEmpty) {
          return _buildEmptyState();
        }

        final latestOrder = activeOrders.first;
        final String status = latestOrder['status'] ?? 'pending';
        final String table = latestOrder['table_number'] ?? '-';
        final int total = latestOrder['total_payment'] ?? 0;
        final dynamic rawItems = latestOrder['items'];

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            children: [
              _buildTrackingCard(status, table),
              const SizedBox(height: 16),
              _buildOrderDetailsCard(rawItems, total),
              const SizedBox(height: 16),
              _buildHelpCard(),
              const SizedBox(height: 30),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text(
            'Belum ada pesanan aktif.',
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ],
      ),
    );
  }

  // =============================================
  // TRACKING CARD
  // =============================================
  Widget _buildTrackingCard(String status, String table) {
    final steps = _getStepsFromStatus(status);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    steps['headerTitle']!,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Meja $table',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Image.asset(
                  'assets/icons/pesananProses.png',
                  width: 16,
                  height: 16,
                  color: Colors.black87,
                  errorBuilder: (c, e, s) => const Icon(
                    Icons.receipt_long,
                    size: 16,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          _buildStepItem(
            icon: Icons.check_circle,
            iconColor: steps['step1Done'] == 'true'
                ? darkGreen
                : Colors.grey.shade400,
            title: 'Menunggu Konfirmasi',
            subtitle: steps['step1Sub']!,
            isLast: false,
            lineColor: steps['step1Done'] == 'true'
                ? darkGreen
                : Colors.grey.shade300,
          ),

          _buildStepItemCustomIcon(
            iconPath: 'assets/icons/proses.png',
            fallbackIcon: Icons.soup_kitchen,
            iconColor: steps['step2Done'] == 'true'
                ? darkGreen
                : Colors.grey.shade400,
            title: 'Sedang Dimasak',
            subtitle: steps['step2Sub']!,
            isLast: false,
            lineColor: steps['step2Done'] == 'true'
                ? darkGreen
                : Colors.grey.shade300,
          ),

          _buildStepItem(
            icon: steps['step3Done'] == 'true'
                ? Icons.check_circle
                : Icons.radio_button_unchecked,
            iconColor: steps['step3Done'] == 'true'
                ? darkGreen
                : Colors.grey.shade400,
            title: 'Selesai',
            subtitle: steps['step3Sub']!,
            isLast: true,
            lineColor: Colors.transparent,
            titleColor: steps['step3Done'] == 'true'
                ? darkGreen
                : Colors.grey.shade600,
          ),
        ],
      ),
    );
  }

  Map<String, String> _getStepsFromStatus(String status) {
    switch (status.toLowerCase()) {
      case 'cooking':
        return {
          'headerTitle': 'Pesanan Sedang Dimasak',
          'step1Done': 'true',
          'step1Sub': 'Pesanan dikonfirmasi',
          'step2Done': 'true',
          'step2Sub': 'Chef sedang menyiapkan hidanganmu',
          'step3Done': 'false',
          'step3Sub': 'Pesanan siap dinikmati',
        };
      case 'ready':
      case 'completed': // ✅ Gunakan term dari backend
        return {
          'headerTitle': 'Pesanan Selesai / Siap',
          'step1Done': 'true',
          'step1Sub': 'Pesanan dikonfirmasi',
          'step2Done': 'true',
          'step2Sub': 'Selesai dimasak',
          'step3Done': 'true',
          'step3Sub': 'Silakan menikmati hidanganmu!',
        };
      default: // pending
        return {
          'headerTitle': 'Pesanan Sedang Diproses',
          'step1Done': 'true',
          'step1Sub': 'Menunggu konfirmasi dapur',
          'step2Done': 'false',
          'step2Sub': 'Chef sedang menyiapkan hidanganmu',
          'step3Done': 'false',
          'step3Sub': 'Pesanan siap dinikmati',
        };
    }
  }

  // =============================================
  // ORDER DETAILS CARD
  // =============================================
  Widget _buildOrderDetailsCard(dynamic rawItems, int total) {
    List<Map<String, dynamic>> itemList = [];

    // ✅ PARSING SUPER KEBAL (Deteksi JSON & Teks Biasa)
    try {
      if (rawItems != null) {
        if (rawItems is String) {
          // JIKA BENTUKNYA JSON
          if (rawItems.trim().startsWith('[') ||
              rawItems.trim().startsWith('{')) {
            final decoded = jsonDecode(rawItems);
            List<dynamic> temp = (decoded is List)
                ? decoded
                : (decoded['items'] ?? []);

            itemList = temp
                .map(
                  (e) => {
                    'name': e['name'] ?? e['nama_menu'] ?? 'Item',
                    'quantity': e['qty'] ?? e['quantity'] ?? 1,
                    'note': e['note'] ?? e['catatan'] ?? '',
                    'price': e['price'] ?? e['harga'] ?? 0,
                  },
                )
                .toList();
          }
          // JIKA BENTUKNYA TEKS BIASA "Nasi Ayam (1), Mie (2)"
          else {
            List<String> rawParts = rawItems.split(',');
            itemList = rawParts.map((part) {
              String name = part.trim();
              int qty = 1;

              // Trik mengekstrak angka di dalam kurung: misal (2)
              RegExp regExp = RegExp(r'\((.*?)\)');
              var match = regExp.firstMatch(name);
              if (match != null) {
                qty = int.tryParse(match.group(1) ?? '1') ?? 1;
                name = name
                    .replaceAll(match.group(0)!, '')
                    .trim(); // Hapus (2) dari nama
              }

              return {
                'name': name,
                'quantity': qty,
                'note': '',
                'price': 0, // Karena format teks tidak punya data harga satuan
              };
            }).toList();
          }
        }
        // JIKA DARI SUPABASE SUDAH OTOMATIS JADI LIST
        else if (rawItems is List) {
          itemList = rawItems
              .map(
                (e) => {
                  'name': e['name'] ?? e['nama_menu'] ?? 'Item',
                  'quantity': e['qty'] ?? e['quantity'] ?? 1,
                  'note': e['note'] ?? e['catatan'] ?? '',
                  'price': e['price'] ?? e['harga'] ?? 0,
                },
              )
              .toList();
        }
      }
    } catch (e) {
      debugPrint("🔴 Error parsing items STATUS: $e");
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Lao-Hao',
            style: TextStyle(
              color: primaryRed,
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 20),
          if (itemList.isEmpty)
            const Text(
              'Detail item tidak tersedia.',
              style: TextStyle(color: Colors.grey),
            )
          else
            ...itemList.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildProductRow(
                  name: item['name'].toString(),
                  qty: int.tryParse(item['quantity'].toString()) ?? 1,
                  note: item['note'].toString(),
                  price: _formatPrice(
                    int.tryParse(
                          item['price'].toString().replaceAll(
                            RegExp(r'[^0-9]'),
                            '',
                          ),
                        ) ??
                        0,
                  ),
                ),
              ),
            ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(color: Color(0xFFF3F4F6), thickness: 1.5),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Pembayaran',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
              ),
              Text(
                'Rp ${_formatPrice(total)}',
                style: TextStyle(
                  color: primaryRed,
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =============================================
  // HELP CARD
  // =============================================
  Widget _buildHelpCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9E6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Image.asset(
            'assets/icons/hubungi.png',
            width: 28,
            height: 28,
            errorBuilder: (c, e, s) => const Icon(Icons.support_agent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ada kendala pesanan?',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                ),
                Text(
                  'HUBUNGI LAYANAN PELANGGAN',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: _launchWhatsApp,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFFDBA2F),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Chat Kami',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =============================================
  // HELPERS
  // =============================================
  Widget _buildStepItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool isLast,
    required Color lineColor,
    Color titleColor = const Color(0xFF165C39),
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Icon(icon, color: iconColor, size: 28),
            if (!isLast) Container(width: 4, height: 35, color: lineColor),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStepItemCustomIcon({
    required String iconPath,
    required IconData fallbackIcon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool isLast,
    required Color lineColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              margin: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: iconColor,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Image.asset(
                  iconPath,
                  width: 14,
                  height: 14,
                  color: Colors.white,
                  errorBuilder: (c, e, s) =>
                      Icon(fallbackIcon, color: Colors.white, size: 14),
                ),
              ),
            ),
            if (!isLast) Container(width: 4, height: 35, color: lineColor),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: iconColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProductRow({
    required String name,
    required int qty,
    required String note,
    required String price,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Center(
            child: Icon(Icons.fastfood, color: Colors.grey),
          ), // Sedikit pemanis icon makanan
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'x$qty${note.isNotEmpty ? ' • $note' : ''}',
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),

        // ✅ LOGIKA PINTAR: Sembunyikan tulisan harga jika isinya 0
        if (price != '0' && price != '0.' && price.isNotEmpty)
          Text(
            'Rp $price',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
          ),
      ],
    );
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }
}
