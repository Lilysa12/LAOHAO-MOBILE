import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // Import SDK Supabase

class EditProfilScreen extends StatefulWidget {
  const EditProfilScreen({Key? key}) : super(key: key);

  @override
  State<EditProfilScreen> createState() => _EditProfilScreenState();
}

class _EditProfilScreenState extends State<EditProfilScreen> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = false;

  final String membershipStatus = 'Gold Member';

  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    // Inisialisasi controller dengan teks kosong terlebih dahulu
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    
    // Ambil data user aktif dari Supabase Auth
    _loadCurrentUserData();
  }

  // FUNGSI BACKEND UTAMA: Mengambil data profil yang sedang login
  void _loadCurrentUserData() {
    final user = _supabase.auth.currentUser;
    if (user != null) {
      setState(() {
        _nameController.text = user.userMetadata?['full_name'] ?? '';
        _emailController.text = user.email ?? '';
        _phoneController.text = user.phone ?? '';
      });
    }
  }

  // FUNGSI BACKEND UTAMA: Menyimpan perubahan nama ke metadata Supabase Auth
  Future<void> _updateProfile() async {
    final updatedName = _nameController.text.trim();

    if (updatedName.isEmpty) {
      _showSnackBar('Nama lengkap tidak boleh kosong!', isError: true);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Memperbarui user_metadata di server Supabase
      await _supabase.auth.updateUser(
        UserAttributes(
          data: {'full_name': updatedName},
        ),
      );

      _showSnackBar('Profil berhasil diperbarui!', isError: false);
      
      if (mounted) {
        Navigator.pop(context, true); // Kembali ke halaman Akun dan kirim sinyal sukses
      }
    } on AuthException catch (e) {
      _showSnackBar(e.message, isError: true);
    } catch (e) {
      _showSnackBar('Terjadi kesalahan: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String currentName = _nameController.text.isEmpty ? 'User' : _nameController.text;
    final String avatarUrl = 'https://ui-avatars.com/api/?name=${currentName.replaceAll(' ', '+')}&background=981A1A&color=fff';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF981A1A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Ubah Profil',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  // --- Foto Profil & Status ---
                  Center(
                    child: Column(
                      children: [
                        CircleAvatar(radius: 45, backgroundImage: NetworkImage(avatarUrl)),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(20)),
                          child: Text(
                            membershipStatus,
                            style: const TextStyle(color: Color(0xFFD97706), fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  // --- Form Input Fields ---
                  _buildInputField(label: 'NAMA LENGKAP', controller: _nameController),
                  _buildInputField(label: 'EMAIL', controller: _emailController, isReadOnly: true), // Di-lock karena perlu verifikasi khusus jika ganti email
                  _buildInputField(
                    label: 'NOMOR TELEPON', 
                    controller: _phoneController, 
                    isReadOnly: true,
                    prefix: const Padding(
                      padding: EdgeInsets.only(left: 16.0, right: 8.0),
                      child: Text('+62 ', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87)),
                    )
                  ),
                  
                  const SizedBox(height: 20),

                  // --- Tombol Simpan ---
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _updateProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF981A1A),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Text('Simpan Perubahan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    bool isReadOnly = false,
    TextInputType keyboardType = TextInputType.text,
    Widget? prefix,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Color(0xFF981A1A)),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: isReadOnly ? const Color(0xFFF3F4F6) : const Color(0xFFEEEEEE),
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
              controller: controller,
              readOnly: isReadOnly,
              keyboardType: keyboardType,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: isReadOnly ? Colors.black54 : Colors.black87),
              decoration: InputDecoration(
                prefixIcon: prefix,
                prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: prefix == null ? 16 : 0, vertical: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}