import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/pdf_service.dart';
import '../models/image_item.dart';

/// Screen untuk memilih gambar dari galeri dan mengkonversinya ke PDF
/// Fitur: Pilih multiple images, Drag-drop untuk reorder, Preview, dan Generate PDF
class ImageGalleryScreen extends StatefulWidget {
  const ImageGalleryScreen({super.key});

  @override
  State<ImageGalleryScreen> createState() => _ImageGalleryScreenState();
}

class _ImageGalleryScreenState extends State<ImageGalleryScreen> {
  List<ImageItem> selectedImages = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  /// Memeriksa dan meminta permission untuk akses storage
  Future<void> _checkPermissions() async {
    final status = await Permission.storage.status;
    if (!status.isGranted) {
      await Permission.storage.request();
    }
  }

  /// Menampilkan notifikasi floating di atas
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

  /// Konfirmasi sebelum keluar jika ada gambar terpilih
  Future<bool> _onWillPop() async {
    if (selectedImages.isEmpty) {
      return true; // Langsung keluar jika tidak ada gambar
    }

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
          'Jika Anda keluar, ${selectedImages.length} gambar yang sudah dipilih akan hilang dan Anda harus memilih ulang.',
          style: const TextStyle(fontSize: 14),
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

  /// Memilih gambar dari galeri
  Future<void> pickImages() async {
    try {
      setState(() => isLoading = true);

      FilePickerResult? result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.image,
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          // Konversi hasil picker ke ImageItem model
          for (var file in result.files) {
            if (file.path != null) {
              selectedImages.add(
                ImageItem(
                  id:
                      DateTime.now().millisecondsSinceEpoch.toString() +
                      file.name,
                  file: File(file.path!),
                ),
              );
            }
          }
        });

        _showFloatingNotification(
          '${result.files.length} gambar ditambahkan ✓',
          backgroundColor: Colors.green,
        );
      }
    } catch (e) {
      _showFloatingNotification(
        'Error: ${e.toString()}',
        backgroundColor: Colors.red,
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  /// Menghapus gambar dari list
  void removeImage(int index) {
    setState(() {
      selectedImages.removeAt(index);
    });
    _showFloatingNotification('Gambar dihapus');
  }

  /// Menghapus semua gambar
  void clearAllImages() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Semua?'),
        content: const Text('Apakah Anda yakin ingin menghapus semua gambar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              setState(() => selectedImages.clear());
              Navigator.pop(context);
              _showFloatingNotification('Semua gambar dihapus');
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  /// Generate PDF dari gambar yang dipilih
  Future<void> generatePdf() async {
    if (selectedImages.isEmpty) {
      _showFloatingNotification(
        'Pilih gambar terlebih dahulu!',
        backgroundColor: Colors.orange,
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      // Konversi ImageItem ke File
      List<File> imageFiles = selectedImages.map((item) => item.file).toList();

      if (mounted) {
        await PdfService.generatePdfFromImages(imageFiles, context: context);
      }
    } catch (e) {
      _showFloatingNotification(
        'Error: ${e.toString()}',
        backgroundColor: Colors.red,
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: selectedImages.isEmpty,
      onPopInvokedWithResult: (bool didPop, dynamic result) async {
        if (didPop) return;
        final shouldPop = await _onWillPop();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          title: const Text(
            'Pilih Gambar',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          actions: [
            if (selectedImages.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Hapus Semua',
                onPressed: clearAllImages,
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
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue[700]),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      selectedImages.isEmpty
                          ? 'Pilih gambar dari galeri untuk membuat PDF'
                          : '${selectedImages.length} gambar terpilih. Tekan & tahan untuk mengubah urutan.',
                      style: TextStyle(color: Colors.blue[900], fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),

            // Grid gambar dengan drag-drop
            Expanded(
              child: selectedImages.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.photo_library_outlined,
                            size: 80,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Belum ada gambar terpilih',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    )
                  : ReorderableListView.builder(
                      padding: const EdgeInsets.all(10),
                      itemCount: selectedImages.length,
                      onReorder: (oldIndex, newIndex) {
                        setState(() {
                          if (newIndex > oldIndex) {
                            newIndex -= 1;
                          }
                          final item = selectedImages.removeAt(oldIndex);
                          selectedImages.insert(newIndex, item);
                        });
                      },
                      itemBuilder: (context, index) {
                        final imageItem = selectedImages[index];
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
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              imageItem.fileName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.drag_handle,
                                  color: Colors.grey[600],
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  icon: const Icon(
                                    Icons.close,
                                    color: Colors.red,
                                  ),
                                  onPressed: () => removeImage(index),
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
                    // Tombol Tambah Gambar
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: isLoading ? null : pickImages,
                        icon: const Icon(Icons.add_photo_alternate),
                        label: const Text('Tambah Gambar'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: const BorderSide(color: Colors.blue),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Tombol Buat PDF
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: (selectedImages.isEmpty || isLoading)
                            ? null
                            : generatePdf,
                        icon: isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.picture_as_pdf),
                        label: Text(isLoading ? 'Memproses...' : 'Buat PDF'),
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
