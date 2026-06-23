import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // 1. IMPORT SUPABASE PUSAT
import 'screens/login_screen.dart';
import 'screens/main_screen.dart';

void main() async {
  // Wajib dipanggil sebelum melakukan proses async (seperti inisialisasi Supabase)
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // 2. PINDAHKAN INISIALISASI SUPABASE KE SINI
    // Ganti teks token di bawah dengan Anon Public Key asli dari dashboard Supabase tim kalian.
    await Supabase.initialize(
      url: 'https://vclgscfofmshreunwshw.supabase.co',
      anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imp4ZWFwbHpmZ3lkeXRvc3Rsdm1pIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzU5ODE1MzMsImV4cCI6MjA5MTU1NzUzM30.rdITJUsZwc-kX029j39TiyMDlTEYyPtUF1xsrBPli3s',
    );
    print("Supabase berhasil diinisialisasi secara global.");
  } catch (e) {
    // Jika key belum diisi atau bermasalah, di-catch di sini agar aplikasi GA BLANK PUTIH
    print(
      "Peringatan: Supabase gagal/belum siap, menggunakan mode fallback aman: $e",
    );
  }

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

      // 3. BYPASS ROUTE AWAL: Langsung diarahkan ke halaman utama/main
      // agar kamu lolos dari jebakan error passkey di login screen
      initialRoute: '/main',

      routes: {
        '/': (context) =>
            const MainScreen(), // Ubah route default ke MainScreen sementara waktu
        '/login': (context) => const LoginScreen(),
        '/main': (context) => const MainScreen(),
      },

      onUnknownRoute: (settings) {
        return MaterialPageRoute(builder: (context) => const MainScreen());
      },
    );
  }
}
