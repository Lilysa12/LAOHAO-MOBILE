import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'riwayat_pesanan_screen.dart';

class StatusPesananScreen extends StatefulWidget {
  const StatusPesananScreen({super.key});

  @override
  State<StatusPesananScreen> createState() => _StatusPesananScreenState();
}

class _StatusPesananScreenState extends State<StatusPesananScreen> {
  final Color primaryRed = const Color(0xFF750300);
  final Color darkGreen = const Color(0xFF165C39);

  bool isProcessingTab = true;

  Future<void> _launchWhatsApp() async {
    final Uri whatsappUrl = Uri.parse(
      'https://api.whatsapp.com/send/?phone=6282244503221&text=Halo+Admin+Lao-Hao+saya+mengalami+kendala+pesanan+dan+butuh+bantuan&type=phone_number&app_absent=0',
    );

    if (await canLaunchUrl(whatsappUrl)) {
      await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Gagal membuka WhatsApp. Pastikan aplikasi WhatsApp terinstal.',
            ),
          ),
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
        // ✅ REVISI: Cek otomatis apakah user bisa kembali. Jika ya, munculkan tombol Back.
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
          // ==========================================
          // 1. TAB CUSTOM (Sedang Diproses / Riwayat)
          // ==========================================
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

          // ==========================================
          // 2. KONTEN DINAMIS
          // ==========================================
          Expanded(
            child: isProcessingTab
                ? _buildProcessingContent()
                : const RiwayatPesananScreen(),
          ),
        ],
      ),
    );
  }

  // Tombol Tab reusable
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

  // Konten untuk Tab "Sedang Diproses"
  Widget _buildProcessingContent() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        children: [
          _buildTrackingCard(),
          const SizedBox(height: 16),
          _buildOrderDetailsCard(),
          const SizedBox(height: 16),
          _buildHelpCard(),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  // WIDGET KARTU PELACAKAN (TRACKING)
  Widget _buildTrackingCard() {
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
                  const Text(
                    'Pesanan Sedang Diproses',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Estimasi kedatangan: 12:45 WIB',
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
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.close, size: 16, color: Colors.black87),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildStepItem(
            icon: Icons.check_circle,
            iconColor: darkGreen,
            title: 'Menunggu Pembayaran',
            subtitle: 'Diterima jam 12:10 WIB',
            isLast: false,
            lineColor: darkGreen,
          ),
          _buildStepItemCustomIcon(
            iconPath: 'assets/icons/proses.png',
            fallbackIcon: Icons.hourglass_top,
            iconColor: darkGreen,
            title: 'Sedang Diproses',
            subtitle: 'Chef sedang menyiapkan hidanganmu',
            isLast: false,
            lineColor: Colors.grey.shade300,
          ),
          _buildStepItem(
            icon: Icons.radio_button_unchecked,
            iconColor: Colors.grey.shade500,
            title: 'Selesai',
            subtitle: 'Pesanan siap dinikmati',
            isLast: true,
            lineColor: Colors.transparent,
            titleColor: Colors.grey.shade700,
          ),
        ],
      ),
    );
  }

  // WIDGET KARTU RINCIAN PESANAN
  Widget _buildOrderDetailsCard() {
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
              Text(
                'Lao-Hao',
                style: TextStyle(
                  color: primaryRed,
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'ORDER ID',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '#LH-992810',
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildProductRow(
            name: 'Special Laksa Singapore',
            qty: 1,
            note: 'Extra Sambal',
            price: 'Rp 48.000',
          ),
          const SizedBox(height: 16),
          _buildProductRow(
            name: 'Teh Tarik Hangat',
            qty: 2,
            note: 'Less Sugar',
            price: 'Rp 36.000',
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(color: Color(0xFFF3F4F6), thickness: 1.5),
          ),
          _buildPriceRow('Subtotal', 'Rp 84.000'),
          const SizedBox(height: 8),
          _buildPriceRow('Pajak (10%)', 'Rp 8.400'),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Pembayaran',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
              ),
              Text(
                'Rp 92.400',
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

  // WIDGET KARTU PUSAT BANTUAN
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
            errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.support_agent),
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

  // FUNGSI PEMBANTU (HELPERS)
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
          child: const Center(child: Icon(Icons.image, color: Colors.grey)),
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
                'x$qty • $note',
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
        ),
        Text(
          price,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildPriceRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        Text(value, style: const TextStyle(color: Colors.grey, fontSize: 13)),
      ],
    );
  }
}
