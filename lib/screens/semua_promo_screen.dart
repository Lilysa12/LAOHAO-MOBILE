import 'package:flutter/material.dart';

class SemuaPromoScreen extends StatelessWidget {
  const SemuaPromoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> promoList = [
      {
        'label': 'VOUCHER SAYA',
        'title': 'Diskon 50%\nMinuman Favorit',
        'subtitle': 'Berlaku s.d. 30 Nov 2024',
        'color': const Color(0xFF355E4E),
        'isLightText': true,
      },
      {
        'label': 'PAKET HEMAT',
        'title': 'Lunch Kenyang\nNasi Lemak',
        'subtitle': 'Rp 35.000',
        'color': const Color(0xFFFFC107),
        'isLightText': false,
      },
      {
        'label': 'PROMO SPESIAL',
        'title': 'Beli 1\nGratis 1',
        'subtitle': 'Khusus Kopi Susu',
        'color': const Color(0xFFE8505B),
        'isLightText': true,
      },
    ];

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
          'Pilihan Terbaik',
          style: TextStyle(
            color: Color(0xFF981A1A),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: false,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        itemCount: promoList.length,
        itemBuilder: (context, index) {
          final promo = promoList[index];
          final bool isLight = promo['isLightText'];

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16), // Padding dikecilkan jadi 16
            height: 140, // Tinggi disamakan dengan card di Home (140)
            decoration: BoxDecoration(
              color: promo['color'],
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    promo['label'],
                    style: TextStyle(
                      color: isLight ? Colors.white : Colors.black87,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                
                const Spacer(),
                
                Text(
                  promo['title'],
                  style: TextStyle(
                    color: isLight ? Colors.white : Colors.black87,
                    fontSize: 16, // Font size dikecilkan jadi 16
                    fontWeight: FontWeight.bold,
                    height: 1.3,
                  ),
                ),
                
                const SizedBox(height: 8),
                
                Text(
                  promo['subtitle'],
                  style: TextStyle(
                    color: isLight ? Colors.white70 : Colors.black54,
                    fontSize: 12, // Font size subtitle dikecilkan jadi 12
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}