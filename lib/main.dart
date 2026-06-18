import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/login_screen.dart';
import 'screens/main_screen.dart';

void main() async {
  // Wajib dipanggil sebelum menggunakan ke layanan async (seperti Supabase) di main()
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Supabase secara global
  await Supabase.initialize(
    url: 'https://jxeaplzfgydytostlvmi.supabase.co',
    anonKey: 'sb_publishable_PPdS9m0kJl8rKerxbRDMLA_Nh9JaOCY', 
  );

  runApp(const LaoHaoApp());
}

class LaoHaoApp extends StatelessWidget {
  const LaoHaoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lao Hao App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFA31D1D)),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,

      // Mengatur halaman awal ke '/'
      initialRoute: '/',

      // Daftar route navigasi aplikasi
      routes: {
        '/': (context) => const LoginScreen(),
        '/login': (context) => const LoginScreen(),
        '/main': (context) => const MainScreen(),
      },

      // Penanganan error navigasi jika route tidak ditemukan
      onUnknownRoute: (settings) {
        return MaterialPageRoute(builder: (context) => const LoginScreen());
      },
    );
  }
}
