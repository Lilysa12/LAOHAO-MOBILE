import 'package:flutter/material.dart';
import '../services/api_service.dart';

class SemuaPromoScreen extends StatefulWidget {
  const SemuaPromoScreen({super.key});

  @override
  State<SemuaPromoScreen> createState() => _SemuaPromoScreenState();
}

class _SemuaPromoScreenState extends State<SemuaPromoScreen> {
  List<dynamic> promoList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPromos();
  }

  // FUNGSI BACKEND: Menarik data promo asli dari database
  Future<void> _loadPromos() async {
    try {
      final data = await ApiService.getPromos();
      setState(() {
        promoList = data;
        isLoading = false;
      });
    } catch (e) {
      print('Error loading promos: $e');
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF981A1A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Semua Promo',
          style: TextStyle(color: Color(0xFF981A1A), fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : promoList.isEmpty
              ? const Center(child: Text('Belum ada promo saat ini.', style: TextStyle(color: Colors.grey)))
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: promoList.length,
                  itemBuilder: (context, index) {
                    final promo = promoList[index];
                    // Mapping data database ke UI
                    final String title = promo['title'] ?? 'Promo Spesial';
                    final String subtitle = promo['subtitle'] ?? 'Cek detailnya sekarang!';
                    final String label = promo['label'] ?? 'PROMO';
                    
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF981A1A), // Menggunakan warna default merah
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4)),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(4)),
                            child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(height: 12),
                          Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, height: 1.3)),
                          const SizedBox(height: 8),
                          Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}