import 'package:flutter/material.dart';
// PERUBAHAN: Path impor telah diperbarui
import 'package:presensi_1/features/auth/login_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Roboto',
      ),
      // Kita mulai dengan LoginPage sebagai halaman utama
      home: LoginPage(),
      // Menyembunyikan banner "DEBUG"
      debugShowCheckedModeBanner: false,
    );
  }
}