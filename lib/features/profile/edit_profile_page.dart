import 'dart:io'; // Impor untuk File
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart'; // Impor Image Picker

class EditProfilePage extends StatefulWidget {
  // Menerima data profil saat ini
  final Map<String, dynamic> currentUserData;

  const EditProfilePage({super.key, required this.currentUserData});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  // Variabel untuk menyimpan file gambar yang dipilih
  File? _selectedImage;

  // Controller untuk setiap field teks
  late TextEditingController _namaController;
  late TextEditingController _emailController;
  late TextEditingController _teleponController;
  late TextEditingController _departemenController;
  late TextEditingController _jabatanController;

  @override
  void initState() {
    super.initState();
    // Inisialisasi controller dengan data saat ini
    _selectedImage = widget.currentUserData['image'] as File?;
    _namaController = TextEditingController(text: widget.currentUserData['nama']);
    _emailController = TextEditingController(text: widget.currentUserData['email']);
    _teleponController = TextEditingController(text: widget.currentUserData['telepon']);
    _departemenController = TextEditingController(text: widget.currentUserData['departemen']);
    _jabatanController = TextEditingController(text: widget.currentUserData['jabatan']);
  }

  @override
  void dispose() {
    // Selalu dispose controller Anda
    _namaController.dispose();
    _emailController.dispose();
    _teleponController.dispose();
    _departemenController.dispose();
    _jabatanController.dispose();
    super.dispose();
  }

  // Fungsi untuk memilih gambar
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  // Fungsi untuk menyimpan perubahan
  void _saveChanges() {
    // Buat Map berisi data yang sudah diedit
    final updatedData = {
      'image': _selectedImage,
      'nama': _namaController.text,
      'email': _emailController.text,
      'telepon': _teleponController.text,
      'departemen': _departemenController.text,
      'jabatan': _jabatanController.text,
    };

    // Kirim data kembali ke ProfilePage
    Navigator.pop(context, updatedData);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Edit Profil', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildProfilePicCard(),
          const SizedBox(height: 20),
          _buildFormCard(),
          const SizedBox(height: 20),
          _buildActionButtons(context),
        ],
      ),
    );
  }

  // Widget 1: Kartu Ubah Profil
  Widget _buildProfilePicCard() {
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
            GestureDetector(
              onTap: _pickImage, // Panggil fungsi pemilih gambar
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Color(0xFFE0E0E0),
                    backgroundImage: _selectedImage != null
                        ? FileImage(_selectedImage!)
                        : null,
                    child: _selectedImage == null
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
            ),
            const SizedBox(height: 12),
            const Text(
              'Ubah Profil',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  // Widget 2: Kartu Form Input
  Widget _buildFormCard() {
    return Card(
      elevation: 2.0,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gunakan controller, bukan initialValue
            _buildTextField(label: 'Nama Lengkap', controller: _namaController),
            const SizedBox(height: 16),
            _buildTextField(label: 'Email', controller: _emailController),
            const SizedBox(height: 16),
            _buildTextField(label: 'Nomer Telepon', controller: _teleponController),
            const SizedBox(height: 16),
            _buildTextField(label: 'Depertemen', controller: _departemenController),
            const SizedBox(height: 16),
            _buildTextField(label: 'Jabatan', controller: _jabatanController),
          ],
        ),
      ),
    );
  }

  // Helper untuk membuat TextField (dimodifikasi untuk controller)
  Widget _buildTextField({required String label, required TextEditingController controller}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black54),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller, // Gunakan controller
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            filled: true,
            fillColor: Colors.white,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
          ),
        ),
      ],
    );
  }

  // Widget 3: Tombol Aksi (Batal & Simpan)
  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 48,
            child: OutlinedButton(
              onPressed: () {
                Navigator.pop(context); // Batal, kirim kembali 'null'
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.grey[700],
                side: BorderSide(color: Colors.grey.shade300),
                backgroundColor: Colors.grey[200],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
              ),
              child: const Text('Batal', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: _saveChanges, // Panggil fungsi simpan
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
                elevation: 2,
              ),
              child: const Text('Simpan', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ),
      ],
    );
  }
}