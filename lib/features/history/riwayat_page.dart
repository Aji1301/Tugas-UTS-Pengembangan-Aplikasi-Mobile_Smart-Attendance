import 'dart:io'; // <-- Impor untuk File
import 'package:flutter/material.dart';
import 'package:csv/csv.dart'; // <-- Impor CSV
import 'package:path_provider/path_provider.dart'; // <-- Impor Path
import 'package:open_file/open_file.dart'; // <-- Impor OpenFile

// DATA MODEL (Class untuk menyimpan data riwayat)
class HistoryEntry {
  final String date;
  final String day;
  final String status;
  final Color statusColor;
  final String clockIn;
  final String clockOut;
  final String duration;
  final DateTime dateTime; // Kunci untuk filtering

  HistoryEntry({
    required this.date,
    required this.day,
    required this.status,
    required this.statusColor,
    required this.clockIn,
    required this.clockOut,
    required this.duration,
    required this.dateTime,
  });
}

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {

  // "DATABASE" (Daftar semua riwayat)
  final List<HistoryEntry> _allHistoryEntries = [
    HistoryEntry(
      date: '10 Januari', day: 'Jumat', status: 'Hadir', statusColor: Colors.green,
      clockIn: '07.55', clockOut: '17.02', duration: '8j 7m',
      dateTime: DateTime(2025, 1, 10),
    ),
    HistoryEntry(
      date: '11 Januari', day: 'Sabtu', status: 'Tidak Hadir', statusColor: Colors.red,
      clockIn: '--:--', clockOut: '--:--', duration: '0j 0m',
      dateTime: DateTime(2025, 1, 11),
    ),
    HistoryEntry(
      date: '2 Oktober', day: 'Kamis', status: 'Hadir', statusColor: Colors.green,
      clockIn: '08.15', clockOut: '17.30', duration: '8j 15m',
      dateTime: DateTime(2025, 10, 2),
    ),
    HistoryEntry(
      date: '1 Oktober', day: 'Minggu', status: 'Tidak Hadir', statusColor: Colors.red,
      clockIn: '--:--', clockOut: '--:--', duration: '0j 0m',
      dateTime: DateTime(2025, 10, 1),
    ),
    HistoryEntry(
      date: '15 November', day: 'Sabtu', status: 'Terlambat', statusColor: Colors.orange,
      clockIn: '08.30', clockOut: '17.00', duration: '7j 30m',
      dateTime: DateTime(2025, 11, 15),
    ),
  ];

  // STATE MANAGEMENT
  final List<String> _dropdownMonths = [
    'Januari 2025', 'Februari 2025', 'Maret 2025', 'April 2025', 'Mei 2025', 'Juni 2025',
    'Juli 2025', 'Agustus 2025', 'September 2025', 'Oktober 2025', 'November 2025', 'Desember 2025'
  ];
  final Map<String, int> _monthMap = {
    'Januari': 1, 'Februari': 2, 'Maret': 3, 'April': 4, 'Mei': 5, 'Juni': 6,
    'Juli': 7, 'Agustus': 8, 'September': 9, 'Oktober': 10, 'November': 11, 'Desember': 12
  };
  
  late String _selectedMonth;
  List<HistoryEntry> _filteredHistoryList = [];

  
  @override
  void initState() {
    super.initState();
    _selectedMonth = _dropdownMonths.first; 
    _filterHistory(); 
  }

  void _filterHistory() {
    final parts = _selectedMonth.split(' ');
    final monthName = parts[0];
    final year = int.parse(parts[1]);
    final month = _monthMap[monthName]!;

    final filtered = _allHistoryEntries.where((entry) {
      return entry.dateTime.month == month && entry.dateTime.year == year;
    }).toList();

    setState(() {
      _filteredHistoryList = filtered;
    });
  }

  // --- FUNGSI BARU UNTUK DOWNLOAD ---
  Future<void> _downloadRecap() async {
    // 1. Tampilkan pesan loading
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Membuat rekap...')),
    );

    // 2. Siapkan data untuk CSV
    // (Kita gunakan _filteredHistoryList agar hanya data yang tampil yang diunduh)
    List<List<dynamic>> rows = [];
    
    // Header
    rows.add(['Tanggal', 'Hari', 'Status', 'Jam Masuk', 'Jam Keluar', 'Durasi']);
    
    // Data
    for (var entry in _filteredHistoryList) {
      rows.add([
        entry.date,
        entry.day,
        entry.status,
        entry.clockIn,
        entry.clockOut,
        entry.duration,
      ]);
    }

    // 3. Konversi data ke format string CSV
    String csvData = const ListToCsvConverter().convert(rows);

    try {
      // 4. Dapatkan folder temporary di HP
      final Directory dir = await getTemporaryDirectory();
      final String path = '${dir.path}/rekap_kehadiran_$_selectedMonth.csv';

      // 5. Tulis file
      final File file = File(path);
      await file.writeAsString(csvData);

      // 6. Buka file menggunakan package open_file_plus
      final result = await OpenFile.open(path);

      if (result.type != ResultType.done) {
        // Handle jika tidak ada aplikasi untuk membuka CSV
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Tidak ada aplikasi untuk membuka file CSV.')),
        );
      }

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membuat file: $e')),
      );
    }
  }
  // --- BATAS FUNGSI BARU ---


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Riwayat Kehadiran', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 1,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.download_outlined, color: Colors.black),
            // PERUBAHAN: Hubungkan tombol ke fungsi download
            onPressed: _downloadRecap, 
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildMonthSelector(),
          const SizedBox(height: 20),
          _buildSummaryGrid(),
          const SizedBox(height: 20),
          _buildHistoryList(),
        ],
      ),
    );
  }

  // ... (Semua widget helper Anda yang lain tetap sama) ...
  // ... (_buildMonthSelector, _buildSummaryGrid, _buildSummaryCard) ...
  // ... (_buildHistoryList, _buildHistoryCard, _buildTimeDetail) ...

  // WIDGET DROPDOWN BULAN
  Widget _buildMonthSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pilih Bulan',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10.0),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: _selectedMonth,
              icon: const Icon(Icons.keyboard_arrow_down),
              items: _dropdownMonths.map((String value) { 
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedMonth = newValue!;
                  _filterHistory(); 
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  // WIDGET GRID RINGKASAN
  Widget _buildSummaryGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 2.3,
      children: [
        _buildSummaryCard('1', 'Hadir', Icons.check_circle_outline, Colors.green),
        _buildSummaryCard('1', 'Terlambat', Icons.error_outline, Colors.orange),
        _buildSummaryCard('1', 'Tidak Hadir', Icons.cancel_outlined, Colors.red),
        _buildSummaryCard('1', 'Total', Icons.calendar_today_outlined, Colors.blue),
      ],
    );
  }

  Widget _buildSummaryCard(String count, String title, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                count,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              Text(
                title,
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // WIDGET DAFTAR RIWAYAT
  Widget _buildHistoryList() {
    if (_filteredHistoryList.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 32.0),
          child: Text(
            'Tidak ada riwayat untuk bulan ini.',
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ),
      );
    }

    return Column(
      children: _filteredHistoryList.map((entry) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: _buildHistoryCard(
            date: entry.date,
            day: entry.day,
            status: entry.status,
            statusColor: entry.statusColor,
            clockIn: entry.clockIn,
            clockOut: entry.clockOut,
            duration: entry.duration,
          ),
        );
      }).toList(),
    );
  }

  // WIDGET KARTU RIWAYAT
  Widget _buildHistoryCard({
    required String date,
    required String day,
    required String status,
    required Color statusColor,
    required String clockIn,
    required String clockOut,
    required String duration,
  }) {
    bool isNotPresent = status == 'Tidak Hadir';

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    date,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    day,
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Divider(color: Colors.grey[200]),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildTimeDetail(
                title: 'Masuk',
                time: clockIn,
                icon: Icons.access_time_filled,
                color: Colors.blue,
                isBold: !isNotPresent,
              ),
              _buildTimeDetail(
                title: 'Keluar',
                time: clockOut,
                icon: Icons.access_time,
                color: Colors.red,
                isBold: !isNotPresent,
              ),
              _buildTimeDetail(
                title: 'Durasi',
                time: duration,
                icon: Icons.help_outline,
                color: Colors.green,
                isBold: !isNotPresent,
              ),
            ],
          )
        ],
      ),
    );
  }

  // WIDGET DETAIL WAKTU
  Widget _buildTimeDetail({
    required String title,
    required String time,
    required IconData icon,
    required Color color,
    required bool isBold,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 4),
            Text(
              title,
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          time,
          style: TextStyle(
            fontSize: 16,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: isBold ? Colors.black : Colors.grey[600],
          ),
        ),
      ],
    );
  }
}