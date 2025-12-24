import 'dart:io';

/// Model untuk menyimpan data gambar yang dipilih user
/// Digunakan untuk menyimpan path file dan status gambar
class ImageItem {
  final String id;
  final File file;
  bool isSelected;

  ImageItem({required this.id, required this.file, this.isSelected = false});

  /// Mengambil nama file dari path
  String get fileName => file.path.split('/').last;

  /// Mengambil ukuran file dalam KB
  Future<double> getFileSize() async {
    int bytes = await file.length();
    return bytes / 1024; // Convert ke KB
  }
}
