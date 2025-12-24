import 'package:flutter/material.dart';
import 'screens/home_screen.dart'; // Menghubungkan ke halaman utama

void main() {
  // Memastikan semua plugin (seperti kamera/file picker) terinisialisasi
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner:
          false, // Menghilangkan tulisan "Debug" di pojok kanan atas
      title: 'R-Scanner & Converter',

      // Mengatur tema aplikasi agar terlihat modern (Material 3)
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        // Mengatur gaya AppBar secara global
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          backgroundColor: Colors.white,
          elevation: 0,
        ),
      ),

      // Halaman yang pertama kali muncul
      home: const HomeScreen(),
    );
  }
}
