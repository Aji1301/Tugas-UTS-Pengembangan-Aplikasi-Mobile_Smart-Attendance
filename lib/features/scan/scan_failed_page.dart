import 'package:flutter/material.dart';
// Impor enum AbsenType dari file scan_page.dart
import 'scan_page.dart'; // Ganti 'presensi_1'

class ScanFailedPage extends StatelessWidget {
  final AbsenType absenType;
  final Function(int) onMenuTap;

  const ScanFailedPage({
    super.key,
    required this.absenType,
    required this.onMenuTap,
  });

  @override
  Widget build(BuildContext context) {
    // Tentukan pesan dinamis berdasarkan tipe absen
    final String statusMessage =
        absenType == AbsenType.masuk ? 'masuk gagal' : 'keluar gagal';
    
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Scan', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 1,
        centerTitle: true,
        // Tombol kembali akan muncul otomatis
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20.0),
        children: [
          _buildTopCard(statusMessage),
          const SizedBox(height: 20),
          _buildInfoCard(),
          const SizedBox(height: 32),
          _buildActionButtons(context),
        ],
      ),
    );
  }

  // Widget 1: Kartu Atas (Placeholder & Status Gagal)
  Widget _buildTopCard(String statusMessage) {
    return Card(
      elevation: 2.0,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Placeholder Kamera
            Container(
              height: 250, // Sesuaikan tinggi
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.grey.shade800, width: 2),
              ),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.camera_alt_outlined, color: Colors.white, size: 70),
                    SizedBox(height: 16),
                    Text('Posisikan Wajah Anda',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text('Pastikan wajah terlihat jelas',
                        style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Status Gagal
            const Icon(Icons.cancel, color: Colors.red, size: 60),
            const SizedBox(height: 8),
            const Text(
              'Gagal!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              statusMessage,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  // Widget 2: Kartu Info (Waktu & Status)
  Widget _buildInfoCard() {
    return Card(
      elevation: 2.0,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Waktu', style: TextStyle(fontSize: 16, color: Colors.grey[700])),
                Text('--:--', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            Divider(color: Colors.grey[200]),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Status', style: TextStyle(fontSize: 16, color: Colors.grey[700])),
                Container(
                  width: 30,
                  height: 10,
                  decoration: BoxDecoration(
                    color: Colors.red[100],
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Widget 3: Tombol Aksi
  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        // Tombol "Scan Lagi"
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.refresh, color: Colors.white),
            label: const Text(
              'Scan Lagi',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            onPressed: () {
              // Tutup halaman ini dan kembali ke halaman Scan
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Tombol "Kembali ke beranda"
        SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton.icon(
            icon: Icon(Icons.home_outlined, color: Colors.grey[700]),
            label: Text(
              'Kembali ke beranda',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey[700]),
            ),
            onPressed: () {
              // 1. Tutup halaman ini
              Navigator.pop(context);
              // 2. Panggil fungsi untuk pindah ke tab Home (index 0)
              onMenuTap(0);
            },
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.grey[100],
              side: BorderSide(color: Colors.grey.shade300),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0),
              ),
            ),
          ),
        ),
      ],
    );
  }
}