import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // Tambahkan import Supabase
import 'lupa_password_screen.dart';
import 'daftar_screen.dart';
import 'main_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isPasswordHidden = true;
  
  // Inisialisasi Supabase Client
  final supabase = Supabase.instance.client;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // FUNGSI BACKEND UTAMA: Menangani proses login ke Supabase
  Future<void> _handleLogin() async {
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showMessage('Email dan Password tidak boleh kosong!');
      return;
    }

    // Menampilkan indikator loading (opsional tapi disarankan)
    _showMessage('Sedang memproses login...', isError: false);

    try {
      // Perintah Supabase untuk Login
      final AuthResponse res = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      // Jika session berhasil dibuat (login sukses), pindah ke MainScreen
      if (res.session != null && mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainScreen()),
        );
      }
    } on AuthException catch (e) {
      // Menangkap error khusus dari Supabase (misal: password salah)
      _showMessage(e.message);
    } catch (e) {
      // Menangkap error umum lainnya
      _showMessage('Terjadi kesalahan: $e');
    }
  }

  // Modifikasi sedikit untuk membedakan pesan error (merah) dan info (hijau/default)
  void _showMessage(String message, {bool isError = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message), 
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Image.asset('assets/icons/logo_laoban.png', height: 80,
                    errorBuilder: (context, error, stackTrace) =>
                        Container(height: 80, width: 150, color: Colors.red[100], child: const Center(child: Text('LOGO')))),
              ),
              const SizedBox(height: 50),
              const Text('Email', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              const SizedBox(height: 8),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress, // Membantu memunculkan keyboard khusus email
                decoration: _inputDecoration('Masukkan email anda', Icons.person_outline),
              ),
              const SizedBox(height: 20),
              const Text('Password', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              const SizedBox(height: 8),
              TextField(
                controller: _passwordController,
                obscureText: _isPasswordHidden,
                decoration: _inputDecoration('••••••••', Icons.gpp_maybe_outlined).copyWith(
                  suffixIcon: IconButton(
                    icon: Icon(_isPasswordHidden ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.grey),
                    onPressed: () => setState(() => _isPasswordHidden = !_isPasswordHidden),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const LupaPasswordScreen())),
                  child: const Text('Lupa Password?', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFA31D1D), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  onPressed: _handleLogin, // Memanggil fungsi login baru
                  child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text('Login', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward, color: Colors.white, size: 20),
                  ]),
                ),
              ),
              const SizedBox(height: 30),
              Row(children: [
                Expanded(child: Divider(color: Colors.grey[300], thickness: 1)),
                const Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Text('ATAU LOGIN DENGAN', style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold))),
                Expanded(child: Divider(color: Colors.grey[300], thickness: 1)),
              ]),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(side: BorderSide(color: Colors.grey[300]!), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  onPressed: () => _showMessage('Login Google sedang dikembangkan.', isError: false),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Image.asset('assets/icons/google.png', height: 22),
                    const SizedBox(width: 8),
                    const Text('Google', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                  ]),
                ),
              ),
              const SizedBox(height: 40),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Text('Belum punya akun?', style: TextStyle(color: Colors.black54)),
                TextButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const DaftarScreen())),
                  child: const Text('Daftar sekarang', style: TextStyle(color: Color(0xFFA31D1D), fontWeight: FontWeight.bold)),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
      prefixIcon: Icon(icon, color: Colors.grey),
      filled: true,
      fillColor: const Color(0xFFF3F3F3),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
    );
  }
}