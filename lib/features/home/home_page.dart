import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  // Field untuk menerima fungsi callback pengganti tab
  final Function(int) onMenuTap;

  // Constructor untuk menerimanya
  const HomePage({super.key, required this.onMenuTap});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.grey[100], 
        body: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // 1. Kartu Header
            _buildHeaderCard(),
            const SizedBox(height: 20),

            // 2. FITUR BARU: Kartu Jadwal
            _buildSectionTitle('Jadwal Hari Ini'),
            const SizedBox(height: 5),
            _buildScheduleCard(), // Kartu jadwal baru
            const SizedBox(height: 10),

            // 3. Kartu Kehadiran
            _buildSectionTitle('Kehadiran Hari Ini'),
            const SizedBox(height: 5),
            _buildAttendanceCard(),
            const SizedBox(height: 10),

            // 4. Kartu Menu Utama
            _buildSectionTitle('Menu Utama'),
            const SizedBox(height: 5),
            _buildMenuGrid(onMenuTap), // Menggunakan callback
            const SizedBox(height: 10),

            // 5. Kartu Aktivitas Terbaru
            _buildSectionTitle('Aktivitas Terbaru'),
            const SizedBox(height: 10),
            _buildActivityList(),
          ],
        ),
      ),
    );
  }

  // --- SEMUA HELPER WIDGET ADA DI BAWAH INI ---

 // Widget untuk Kartu Header Biru
  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Colors.blue,
        borderRadius: BorderRadius.circular(20.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start, // <-- Tambahkan ini agar rapi
            children: [
              // PERUBAHAN: Hapus 'const' dari Column ini
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Selamat Datang!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Agus Ganteng', // Ganti dengan nama user
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16, // Sedikit diperbesar
                    ),
                  ),

                  // --- TAMBAHAN BARU: NAMA PERUSAHAAN ---
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2), // Latar belakang transparan
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'PT. Mencari Cinta Sejati', // <-- GANTI NAMA PERUSAHAAN DI SINI
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  // --- BATAS TAMBAHAN ---
                  
                ],
              ),
              // Ikon Profile
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person, color: Colors.white, size: 28),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Jam dan Tanggal
          const Text(
            '21.00', // Ganti dengan data jam
            style: TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Senin, 31 Februari 2025', // Ganti dengan data tanggal
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
  // Widget untuk Judul per Bagian
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  // WIDGET BARU: Kartu Jadwal
  Widget _buildScheduleCard() {
    return Card(
      elevation: 2.0,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // Menggunakan kembali widget helper _buildAttendanceItem
            _buildAttendanceItem(Icons.access_time_filled, 'Jam Masuk', '08.00', Colors.blue),
            
            Container(
              height: 60,
              width: 1,
              color: Colors.grey[200],
            ),
            
            // Menggunakan kembali widget helper _buildAttendanceItem
            _buildAttendanceItem(Icons.access_time, 'Jam Keluar', '17.00', Colors.red),
          ],
        ),
      ),
    );
  }


  // Widget untuk Kartu Kehadiran
  Widget _buildAttendanceCard() {
    return Card(
      elevation: 2.0,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildAttendanceItem(Icons.arrow_forward, 'Masuk', '--:--', Colors.green),
                Container(
                  height: 60,
                  width: 1,
                  color: Colors.grey[200],
                ),
                _buildAttendanceItem(Icons.arrow_back, 'Keluar', '--:--', Colors.red),
              ],
            ),
            const SizedBox(height: 10),
            Divider(color: Colors.grey[200]),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Status',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                // Chip Status "Hadir"
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Hadir',
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  // Item helper (Digunakan oleh Kartu Jadwal & Kartu Kehadiran)
  Widget _buildAttendanceItem(IconData icon, String title, String time, Color color) {
    return Column(
      children: [
        CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        const SizedBox(height: 8),
        Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
        const SizedBox(height: 4),
        Text(time, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ],
    );
  }

// Widget untuk Grid Menu Utama (Terhubung)
  Widget _buildMenuGrid(Function(int) onMenuTap) {
    // TAMBAHAN BARU: Bungkus dengan Padding
    return Padding(
      // Kita beri padding di kiri dan kanan grid
      padding: const EdgeInsets.symmetric(horizontal: 8.0), 
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        // Kita hapus childAspectRatio agar tinggi kartu menyesuaikan konten
        children: [
          _buildMenuCard(
            icon: Icons.face_retouching_natural,
            title: 'Scan Wajah',
            subtitle: 'Absen masuk/keluar',
            color: Colors.blue,
            onTap: () => onMenuTap(1), // Scan adalah index 1
          ),
          _buildMenuCard(
            icon: Icons.history,
            title: 'Riwayat',
            subtitle: 'Lihat kehadiran',
            color: Colors.green,
            onTap: () => onMenuTap(2), // Riwayat adalah index 2
          ),
          _buildMenuCard(
            icon: Icons.article_outlined,
            title: 'Laporan',
            subtitle: 'Unduh laporan',
            color: Colors.purple,
            onTap: () {
              // TODO: Belum ada halaman Laporan
            },
          ),
          _buildMenuCard(
            icon: Icons.settings_outlined,
            title: 'Pengaturan',
            subtitle: 'Kelola akun',
            color: Colors.orange,
            onTap: () => onMenuTap(3), // Profile/Pengaturan adalah index 3
          ),
        ],
      ),
    );
  }

// Item helper untuk kartu di Grid Menu
  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap, // Menerima onTap
  }) {
    return Card(
      elevation: 2.0,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      child: InkWell(
        onTap: onTap, // Menggunakan onTap
        borderRadius: BorderRadius.circular(15.0),
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          
          // --- PERUBAHAN DIMULAI DI SINI ---
          // 1. Bungkus Column dengan SizedBox agar lebar penuh
          child: SizedBox(
            width: double.infinity, 
            child: Column(
              // 2. Ubah alignment horizontal ke 'center'
              crossAxisAlignment: CrossAxisAlignment.center, 
              // 3. Pastikan alignment vertikal tetap 'center'
              mainAxisAlignment: MainAxisAlignment.center, 
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: color.withOpacity(0.1),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(height: 8), 
                Text(
                  title, 
                  style: const TextStyle(
                    fontWeight: FontWeight.bold, 
                    fontSize: 15 
                  ),
                  textAlign: TextAlign.center, // 4. Pastikan teks juga center
                ),
                const SizedBox(height: 2), 
                Text(
                  subtitle, 
                  style: TextStyle(
                    color: Colors.grey[600], 
                    fontSize: 11 
                  ),
                  textAlign: TextAlign.center, // 4. Pastikan teks juga center
                ),
              ],
            ),
          ),
          // --- PERUBAHAN SELESAI ---
        ),
      ),
    );
  }

  // Widget untuk Kartu Aktivitas Terbaru
  Widget _buildActivityList() {
    return Card(
      elevation: 2.0,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Column(
          children: [
            _buildActivityTile(
              icon: Icons.login,
              title: 'Absen Masuk',
              subtitle: 'Hari ini',
              time: '07.00',
              color: Colors.green,
            ),
            Divider(height: 1, indent: 16, endIndent: 16, color: Colors.grey[200]),
            _buildActivityTile(
              icon: Icons.logout,
              title: 'Absen Keluar',
              subtitle: 'Kemarin',
              time: '15.10',
              color: Colors.red,
            ),
            Divider(height: 1, indent: 16, endIndent: 16, color: Colors.grey[200]),
            _buildActivityTile(
              icon: Icons.login,
              title: 'Absen Masuk',
              subtitle: 'Kemarin',
              time: '07.15',
              color: Colors.green,
            ),
          ],
        ),
      ),
    );
  }

  // Item helper untuk daftar aktivitas (ListTile)
  Widget _buildActivityTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required String time,
    required Color color,
  }) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withOpacity(0.1),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
      trailing: Text(
        time,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
    );
  }
}