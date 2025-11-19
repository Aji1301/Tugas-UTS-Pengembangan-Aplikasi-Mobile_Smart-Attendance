import 'dart:io'; // <-- Impor untuk File
import 'package:flutter/material.dart';

// Ganti 'presensi_1' dengan nama proyek Anda
import 'package:presensi_1/features/profile/edit_profile_page.dart';
import 'package:presensi_1/features/profile/change_password_page.dart';

// DIUBAH MENJADI STATEFULWIDGET
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // --- STATE UNTUK MENYIMPAN DATA PROFIL ---
  File? _imageFile;
  String _nama = 'Agus Ganteng';
  // String _username = '@agus.ganteng';
  String _email = 'Agus11@gmail.com';
  String _telepon = '085234242443445';
  String _departemen = 'IT'; // Data baru untuk edit profil
  String _jabatan = 'Software Developer'; // Data baru

  // Fungsi untuk navigasi DAN menerima data kembali
  Future<void> _navigateToEditProfile(BuildContext context) async {
    // Siapkan data saat ini untuk dikirim ke halaman edit
    final currentData = {
      'image': _imageFile,
      'nama': _nama,
      'email': _email,
      'telepon': _telepon,
      'departemen': _departemen,
      'jabatan': _jabatan,
    };

    // Navigasi dan 'await' (tunggu) hasilnya
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfilePage(currentUserData: currentData),
      ),
    );

    // Jika 'result' (data baru) ada, perbarui state
    if (result != null && result is Map<String, dynamic>) {
      setState(() {
        _imageFile = result['image'] as File?;
        _nama = result['nama'] as String;
        _email = result['email'] as String;
        _telepon = result['telepon'] as String;
        _departemen = result['departemen'] as String;
        _jabatan = result['jabatan'] as String;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Profile', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 1,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildProfileHeader(), // Menggunakan data state
          const SizedBox(height: 20),
          _buildContactInfoCard(), // Menggunakan data state
          const SizedBox(height: 20),
          _buildSettingsCard(context),
        ],
      ),
    );
  }

  // Widget 1: Kartu Header Profile
  Widget _buildProfileHeader() {
    return Card(
      elevation: 2.0,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Color(0xFFE0E0E0),
                  // MENGGUNAKAN DATA STATE
                  backgroundImage: _imageFile != null ? FileImage(_imageFile!) : null,
                  child: _imageFile == null
                      ? Icon(Icons.person, size: 60, color: Colors.white)
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(Icons.edit, color: Colors.white, size: 16),
                  ),
                )
              ],
            ),
            const SizedBox(height: 12),
            Text(
              _nama, // MENGGUNAKAN DATA STATE
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            // Text(
            //   _username, // Anda juga bisa mengupdate ini
            //   style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            // ),
          ],
        ),
      ),
    );
  }

  // Widget 2: Kartu Informasi Kontak
  Widget _buildContactInfoCard() {
    return Card(
      elevation: 2.0,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Informasi Kontak',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildContactInfoItem(
              icon: Icons.email,
              title: 'Email',
              subtitle: _email, // MENGGUNAKAN DATA STATE
              color: Colors.blue,
            ),
            const SizedBox(height: 12),
            _buildContactInfoItem(
              icon: Icons.phone,
              title: 'Telepon',
              subtitle: _telepon, // MENGGUNAKAN DATA STATE
              color: Colors.green,
            ),
          ],
        ),
      ),
    );
  }

  // Helper untuk item info
  Widget _buildContactInfoItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Row(
      children: [
        CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.normal),
            ),
          ],
        )
      ],
    );
  }

  // Widget 3: Kartu Pengaturan
  Widget _buildSettingsCard(BuildContext context) {
    return Card(
      elevation: 2.0,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                'Pengaturan',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            _buildSettingsItem(
              title: 'Edit profil',
              onTap: () {
                // PANGGIL FUNGSI NAVIGASI BARU
                _navigateToEditProfile(context);
              },
            ),
            Divider(height: 1, indent: 16, endIndent: 16, color: Colors.grey[200]),
            _buildSettingsItem(
              title: 'Ubah Password',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ChangePasswordPage()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // Helper untuk item pengaturan
  Widget _buildSettingsItem({required String title, VoidCallback? onTap}) {
    return ListTile(
      title: Text(title, style: const TextStyle(fontSize: 16)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      onTap: onTap,
    );
  }
}