import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/main_screen.dart'; 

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
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFA31D1D)),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      
      // Mengatur halaman awal ke '/'
      initialRoute: '/', 
      
      // Mendefinisikan route agar aplikasi bisa berpindah halaman dengan aman
      routes: {
        '/': (context) => const LoginScreen(),
        '/login': (context) => const LoginScreen(),
        '/main': (context) => const MainScreen(),
      },
      
      // Penanganan error navigasi agar tidak muncul layar merah fatal
      onUnknownRoute: (settings) {
        return MaterialPageRoute(builder: (context) => const LoginScreen());
      },
    );
  }
}