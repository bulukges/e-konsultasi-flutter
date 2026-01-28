import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // <--- 1. TAMBAHAN WAJIB (Jangan dihapus)
import 'views/login_view.dart';

void main() async {
  // Pastikan binding Flutter sudah siap
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Firebase
  try {
    // <--- 2. PERBAIKAN UTAMA DISINI (Menambahkan options)
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint("Gagal inisialisasi Firebase: $e");
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sistem Konsultasi Dosen Wali',
      debugShowCheckedModeBanner: false,

      // Pengaturan Tema Global
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorSchemeSeed: Colors.indigo,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),

      // Halaman pertama (Landing Page)
      home: const LoginScreen(),
    );
  }
}
