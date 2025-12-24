import 'package:flutter/material.dart';
import 'package:r_scanner/widgets/menu_card.dart';
import 'image_gallery_screen.dart';
import 'camera_scanner_screen.dart';
import '../services/pdf_service.dart';
import '../models/image_item.dart';
import 'dart:io';

/// Screen utama aplikasi R-Scanner
/// Menampilkan 3 menu utama: Image to PDF, Smart Scanner, DOCX to PDF
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'R-Scanner & Converter',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              const Text(
                "Pilih Layanan",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Konversi gambar atau dokumen menjadi PDF dengan mudah",
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              const SizedBox(height: 24),

              // Grid Menu Cards
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  childAspectRatio: 1.0,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    // Menu 1: Image to PDF (Prioritas 1 - AKTIF)
                    MenuCard(
                      title: "Image to PDF",
                      icon: Icons.photo_library_rounded,
                      color: Colors.blue,
                      badge: "P1",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ImageGalleryScreen(),
                          ),
                        );
                      },
                    ),

                    // Menu 2: Smart Scanner (Prioritas 2 - AKTIF)
                    MenuCard(
                      title: "Smart Scanner",
                      icon: Icons.document_scanner_rounded,
                      color: Colors.green,
                      badge: "P2",
                      onTap: () async {
                        // Navigate ke camera scanner
                        final result = await Navigator.push<List<ImageItem>>(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CameraScannerScreen(),
                          ),
                        );

                        // Jika ada hasil (list gambar), generate PDF
                        if (result != null &&
                            result.isNotEmpty &&
                            context.mounted) {
                          List<File> files = result
                              .map((item) => item.file)
                              .toList();
                          await PdfService.generatePdfFromImages(
                            files,
                            context: context,
                          );
                        }
                      },
                    ),

                    // Menu 3: DOCX to PDF (Prioritas 3 - Coming Soon)
                    MenuCard(
                      title: "DOCX to PDF",
                      icon: Icons.file_present_rounded,
                      color: Colors.orange,
                      badge: "P3",
                      onTap: () {
                        _showComingSoonDialog(
                          context,
                          "DOCX to PDF",
                          "Konversi dokumen Word menjadi PDF",
                        );
                      },
                    ),

                    // Menu 4: Settings / Info
                    MenuCard(
                      title: "Tentang",
                      icon: Icons.info_outline_rounded,
                      color: Colors.purple,
                      onTap: () {
                        _showAboutDialog(context);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Menampilkan dialog "Coming Soon" untuk fitur yang belum aktif
  void _showComingSoonDialog(
    BuildContext context,
    String featureName,
    String description,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.construction, color: Colors.orange),
            const SizedBox(width: 10),
            Text(featureName),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(description),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue[700], size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Fitur ini sedang dalam pengembangan",
                      style: TextStyle(fontSize: 12, color: Colors.blue[900]),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Menampilkan dialog About aplikasi
  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.document_scanner, color: Colors.blue),
            SizedBox(width: 10),
            Text('R-Scanner & Converter'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Versi 1.0.0',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'Aplikasi untuk mengkonversi gambar dan dokumen menjadi PDF secara offline.',
            ),
            const SizedBox(height: 16),
            const Text('Fitur:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            _buildFeatureItem('✓ Image to PDF (Multiple images)'),
            _buildFeatureItem('○ Smart Scanner dengan filter'),
            _buildFeatureItem('○ DOCX to PDF converter'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.security, color: Colors.green[700], size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '100% Client-Side Processing\nSemua proses terjadi di perangkat Anda',
                      style: TextStyle(fontSize: 11, color: Colors.green[900]),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  /// Helper widget untuk menampilkan item fitur
  Widget _buildFeatureItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 4),
      child: Text(text, style: const TextStyle(fontSize: 13)),
    );
  }
}
