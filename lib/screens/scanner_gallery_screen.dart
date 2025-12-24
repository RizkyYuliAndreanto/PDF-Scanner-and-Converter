import 'dart:io';
import 'package:flutter/material.dart';
import '../models/image_item.dart';
import '../services/pdf_service.dart';

/// Screen untuk review semua foto hasil scan sebelum generate PDF
/// Fitur: Reorder, Delete, Add more, Generate PDF
class ScannerGalleryScreen extends StatefulWidget {
  final List<ImageItem> capturedImages;

  const ScannerGalleryScreen({super.key, required this.capturedImages});

  @override
  State<ScannerGalleryScreen> createState() => _ScannerGalleryScreenState();
}

class _ScannerGalleryScreenState extends State<ScannerGalleryScreen> {
  late List<ImageItem> images;
  bool isGenerating = false;

  @override
  void initState() {
    super.initState();
    images = List.from(widget.capturedImages);
  }

  /// Hapus gambar
  void _removeImage(int index) {
    setState(() {
      images.removeAt(index);
    });
    _showFloatingNotification('Foto dihapus');

    // Jika semua gambar dihapus, kembali ke kamera
    if (images.isEmpty) {
      Navigator.pop(context, <ImageItem>[]);
    }
  }

  /// Hapus semua
  void _clearAll() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange),
            SizedBox(width: 10),
            Text('Hapus Semua?'),
          ],
        ),
        content: Text('Hapus ${images.length} foto yang sudah di-scan?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context, <ImageItem>[]);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus Semua'),
          ),
        ],
      ),
    );
  }

  /// Tambah foto lagi (kembali ke kamera)
  void _addMore() {
    Navigator.pop(context, images);
  }

  /// Generate PDF
  Future<void> _generatePdf() async {
    if (images.isEmpty) return;

    setState(() => isGenerating = true);

    try {
      List<File> files = images.map((item) => item.file).toList();

      if (mounted) {
        await PdfService.generatePdfFromImages(files, context: context);

        // Kembali ke home setelah PDF dibuat
        if (mounted) {
          Navigator.popUntil(context, (route) => route.isFirst);
        }
      }
    } catch (e) {
      _showFloatingNotification(
        'Error: ${e.toString()}',
        backgroundColor: Colors.red,
      );
    } finally {
      if (mounted) {
        setState(() => isGenerating = false);
      }
    }
  }

  /// Konfirmasi keluar
  Future<bool> _onWillPop() async {
    final shouldPop = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange),
            SizedBox(width: 10),
            Text('Keluar?'),
          ],
        ),
        content: Text(
          '${images.length} foto belum dibuat PDF. Keluar sekarang?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    return shouldPop ?? false;
  }

  /// Floating notification
  void _showFloatingNotification(String message, {Color? backgroundColor}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor ?? Colors.grey[800],
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.only(bottom: 80, left: 16, right: 16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) async {
        if (didPop) return;
        final shouldPop = await _onWillPop();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop(<ImageItem>[]);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          title: Text(
            'Hasil Scan (${images.length})',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Hapus Semua',
              onPressed: _clearAll,
            ),
          ],
        ),
        body: Column(
          children: [
            // Info Box
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.green[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.green[700]),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Tekan & tahan untuk mengubah urutan halaman',
                      style: TextStyle(color: Colors.green[900], fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),

            // Reorderable List
            Expanded(
              child: ReorderableListView.builder(
                padding: const EdgeInsets.all(10),
                itemCount: images.length,
                onReorder: (oldIndex, newIndex) {
                  setState(() {
                    if (newIndex > oldIndex) {
                      newIndex -= 1;
                    }
                    final item = images.removeAt(oldIndex);
                    images.insert(newIndex, item);
                  });
                },
                itemBuilder: (context, index) {
                  final imageItem = images[index];
                  return Card(
                    key: ValueKey(imageItem.id),
                    margin: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          imageItem.file,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                        ),
                      ),
                      title: Text(
                        'Halaman ${index + 1}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        imageItem.fileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.drag_handle, color: Colors.grey[600]),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.red),
                            onPressed: () => _removeImage(index),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Bottom Buttons
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    // Tombol Tambah Foto
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: isGenerating ? null : _addMore,
                        icon: const Icon(Icons.add_a_photo),
                        label: const Text('Tambah Lagi'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: const BorderSide(color: Colors.blue),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Tombol Buat PDF
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: isGenerating ? null : _generatePdf,
                        icon: isGenerating
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.picture_as_pdf),
                        label: Text(
                          isGenerating
                              ? 'Membuat PDF...'
                              : 'Buat PDF (${images.length})',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          disabledBackgroundColor: Colors.grey[300],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
