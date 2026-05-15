import 'package:flutter/material.dart';
import 'screens/main_screen.dart'; // Kita ubah import-nya ke main_screen.dart (Wadah Induk)

void main() {
  runApp(const LaoHaoApp());
}

class LaoHaoApp extends StatelessWidget {
  const LaoHaoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lao Hao App',
      theme: ThemeData(
        // Menggunakan warna merah khas Laoban sebagai warna dasar aplikasi
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFA31D1D)), 
        useMaterial3: true,
      ),
      // Menghilangkan pita "DEBUG" di pojok kanan atas aplikasi
      debugShowCheckedModeBanner: false, 
      
      // Mengarahkan halaman pertama yang dibuka langsung ke MainScreen
      home: const MainScreen(), 
    );
  }
}