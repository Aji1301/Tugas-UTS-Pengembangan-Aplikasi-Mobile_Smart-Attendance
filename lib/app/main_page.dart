import 'package:flutter/material.dart';
import 'package:presensi_1/features/home/home_page.dart'; // Ganti 'presensi_1'
import 'package:presensi_1/features/scan/scan_page.dart'; // Ganti 'presensi_1'
import 'package:presensi_1/features/history/riwayat_page.dart'; // Ganti 'presensi_1'
import 'package:presensi_1/features/profile/profile_page.dart'; // Ganti 'presensi_1'

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;

  // --- PERUBAHAN DIMULAI DI SINI ---

  // 1. Buat list-nya menjadi non-static
  late List<Widget> _widgetOptions; 

@override
  void initState() {
    super.initState();
    _widgetOptions = <Widget>[
      HomePage(onMenuTap: _onItemTapped), 
      ScanPage(onMenuTap: _onItemTapped), // <-- INI YANG BARU
      const RiwayatPage(),
      const ProfilePage(),
    ];
  }
  // --- PERUBAHAN SELESAI ---

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 4. Gunakan list yang sudah diinisialisasi
      body: _widgetOptions.elementAt(_selectedIndex),
      
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.qr_code_scanner_outlined),
            activeIcon: Icon(Icons.qr_code_scanner),
            label: 'Scan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history),
            label: 'Riwayat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        currentIndex: _selectedIndex,
        unselectedItemColor: Colors.grey, 
        selectedItemColor: Colors.blue, 
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed, 
        onTap: _onItemTapped,
        backgroundColor: Colors.white,
        elevation: 5.0,
      ),
    );
  }
}