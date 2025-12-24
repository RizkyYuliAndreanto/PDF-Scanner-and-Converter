import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';

/// Service untuk menghandle semua operasi PDF
/// Termasuk: Image to PDF, Text to PDF, dan kompresi gambar
class PdfService {
  /// Fungsi utama untuk mengubah list gambar menjadi PDF
  /// Images: List file gambar yang akan dikonversi
  /// compress: Apakah gambar perlu dikompres (default: true)
  static Future<void> generatePdfFromImages(
    List<File> images, {
    bool compress = true,
    BuildContext? context,
  }) async {
    if (images.isEmpty) {
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak ada gambar yang dipilih!')),
        );
      }
      return;
    }

    try {
      final pdf = pw.Document();

      // Menambahkan setiap gambar ke PDF (full page tanpa margin)
      for (var imageFile in images) {
        Uint8List imageBytes = await imageFile.readAsBytes();

        // Kompres gambar jika ukurannya terlalu besar (> 1MB)
        if (compress && imageBytes.length > 1024 * 1024) {
          // Implementasi kompresi sederhana bisa ditambahkan di sini
          // Untuk sekarang, kita pakai ukuran asli
        }

        final image = pw.MemoryImage(imageBytes);

        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            margin: pw.EdgeInsets.zero, // Hilangkan margin
            build: (pw.Context context) {
              return pw.Image(
                image,
                fit: pw.BoxFit.cover,
              ); // Cover agar full page
            },
          ),
        );
      }

      // Menampilkan preview PDF atau langsung simpan/cetak
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: 'R-Scanner_${DateTime.now().millisecondsSinceEpoch}.pdf',
      );

      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('PDF berhasil dibuat! ✓'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
      debugPrint('Error generating PDF: $e');
    }
  }

  /// Fungsi untuk menyimpan PDF ke penyimpanan lokal
  static Future<String?> savePdfToFile(
    List<File> images,
    String fileName,
  ) async {
    try {
      final pdf = pw.Document();

      for (var imageFile in images) {
        final imageBytes = await imageFile.readAsBytes();
        final image = pw.MemoryImage(imageBytes);

        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            margin: pw.EdgeInsets.zero, // Hilangkan margin
            build: (pw.Context context) {
              return pw.Image(
                image,
                fit: pw.BoxFit.cover,
              ); // Cover agar full page
            },
          ),
        );
      }

      // Mendapatkan direktori penyimpanan
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/$fileName.pdf';
      final file = File(filePath);

      // Menyimpan PDF
      await file.writeAsBytes(await pdf.save());

      return filePath;
    } catch (e) {
      debugPrint('Error saving PDF: $e');
      return null;
    }
  }

  /// Fungsi untuk DOCX Text to PDF
  /// Text: String yang akan dikonversi menjadi PDF
  static Future<void> generatePdfFromText(
    String text, {
    BuildContext? context,
  }) async {
    if (text.isEmpty) {
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Teks kosong!')));
      }
      return;
    }

    try {
      final pdf = pw.Document();

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(text, style: const pw.TextStyle(fontSize: 12)),
              ],
            );
          },
        ),
      );

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: 'R-Scanner_DOCX_${DateTime.now().millisecondsSinceEpoch}.pdf',
      );

      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('PDF dari DOCX berhasil dibuat! ✓'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
      debugPrint('Error generating PDF from text: $e');
    }
  }
}
