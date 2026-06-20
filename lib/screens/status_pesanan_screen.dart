import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StatusPesananScreen extends StatefulWidget {
  const StatusPesananScreen({super.key});

  @override
  State<StatusPesananScreen> createState() => _StatusPesananScreenState();
}

class _StatusPesananScreenState extends State<StatusPesananScreen> {
  final Color primaryRed = const Color(0xFF750300);
  final Color darkGreen = const Color(0xFF165C39);

  // Instance Supabase
  final _supabase = Supabase.instance.client;
  String _userContact = "";

  @override
  void initState() {
    super.initState();
    _getUserContact();
  }

  // Mengambil data user yang sedang aktif
  void _getUserContact() {
    final user = _supabase.auth.currentUser;
    if (user != null) {
      setState(() {
        _userContact = user.phone ?? user.email ?? "";
      });
    }
  }

  Future<void> _launchWhatsApp() async {
    final Uri whatsappUrl = Uri.parse(
      'https://api.whatsapp.com/send/?phone=6282244503221&text=Halo+Admin+Lao-Hao+saya+mengalami+kendala+pesanan+dan+butuh+bantuan',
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
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: const Text(
          'Status Pesanan',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
      body: _buildRealTimeOrderStatus(),
    );
  }

  // FUNGSI BACKEND UTAMA: StreamBuilder untuk Real-time UI
  Widget _buildRealTimeOrderStatus() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      // Memantau tabel 'orders' khusus untuk kontak user ini secara live!
      stream: _supabase.from('orders').stream(primaryKey: ['id']),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Terjadi kesalahan: ${snapshot.error}'));
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return _buildEmptyState();
        }

        // Urutkan data agar pesanan terbaru ada di paling atas
        final orders = List<Map<String, dynamic>>.from(snapshot.data!);
        orders.sort((a, b) => b['created_at'].compareTo(a['created_at']));

        final latestOrder = orders.first;
        final String status = latestOrder['status'] ?? 'pending';
        final String items = latestOrder['items'] ?? '';
        final String table = latestOrder['table_number'] ?? '-';
        final int total = latestOrder['total_payment'] ?? 0;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatusCard(status, table),
              const SizedBox(height: 20),
              _buildOrderDetails(items, total),
              const SizedBox(height: 30),
              _buildHelpButton(),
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

  // Tampilan Kartu Status yang berubah warna sesuai status database
  Widget _buildStatusCard(String status, String table) {
    Color statusColor;
    String statusText;
    IconData statusIcon;

    // Logika pengubahan UI berdasarkan data 'status' dari Supabase
    switch (status.toLowerCase()) {
      case 'cooking':
        statusColor = Colors.orange;
        statusText = 'Sedang Dimasak';
        statusIcon = Icons.soup_kitchen;
        break;
      case 'ready':
        statusColor = darkGreen;
        statusText = 'Siap Disajikan';
        statusIcon = Icons.room_service;
        break;
      case 'completed':
        statusColor = Colors.blue;
        statusText = 'Pesanan Selesai';
        statusIcon = Icons.check_circle;
        break;
      case 'cancelled':
        statusColor = Colors.red;
        statusText = 'Dibatalkan';
        statusIcon = Icons.cancel;
        break;
      default: // pending
        statusColor = primaryRed;
        statusText = 'Menunggu Konfirmasi';
        statusIcon = Icons.access_time_filled;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: statusColor.withOpacity(0.1),
            radius: 30,
            child: Icon(statusIcon, color: statusColor, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Meja $table',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderDetails(String items, int total) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Detail Pesanan',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const Divider(height: 24),
          Text(
            items,
            style: const TextStyle(height: 1.5, color: Colors.black87),
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Pembayaran',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
              Text(
                'Rp ${_formatPrice(total)}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: primaryRed,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHelpButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton.icon(
        onPressed: _launchWhatsApp,
        icon: const Icon(Icons.help_outline, color: Colors.black54),
        label: const Text(
          'Butuh Bantuan?',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: Colors.grey.shade300),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }
}
