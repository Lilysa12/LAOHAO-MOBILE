import 'package:flutter/material.dart';

class EditProfilScreen extends StatelessWidget {
  const EditProfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFA31D1D)),
          onPressed: () => Navigator.pop(context), 
        ),
        title: const Text(
          'EDIT PROFIL',
          style: TextStyle(color: Color(0xFFA31D1D), fontWeight: FontWeight.bold, fontSize: 16),
        ),
        centerTitle: true,
      ),
      body: const Center(
        child: Text('Halaman Edit Profil sedang dibangun...'),
      ),
    );
  }
}