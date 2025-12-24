import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// Service untuk memproses gambar (filter, crop, enhance)
class ImageProcessorService {
  /// Apply grayscale/black-white filter
  static Future<File> applyBlackWhiteFilter(File imageFile) async {
    try {
      // Read image
      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);

      if (image == null) return imageFile;

      // Convert to grayscale
      img.Image grayscale = img.grayscale(image);

      // Increase contrast untuk hasil lebih tajam (khas dokumen)
      img.Image enhanced = img.adjustColor(
        grayscale,
        contrast: 1.4,
        brightness: 1.15,
      );

      // Save to temp file
      final tempDir = Directory.systemTemp;
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final tempFile = File('${tempDir.path}/bw_$timestamp.jpg');
      await tempFile.writeAsBytes(img.encodeJpg(enhanced, quality: 90));

      return tempFile;
    } catch (e) {
      debugPrint('Error applying B&W filter: $e');
      return imageFile;
    }
  }

  /// Crop image berdasarkan rectangle points
  /// [x, y, width, height] dalam persentase (0.0 - 1.0)
  static Future<File> cropImage(
    File imageFile,
    double x,
    double y,
    double width,
    double height,
  ) async {
    try {
      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);

      if (image == null) return imageFile;

      // Convert persentase ke pixel
      final cropX = (x * image.width).round();
      final cropY = (y * image.height).round();
      final cropWidth = (width * image.width).round();
      final cropHeight = (height * image.height).round();

      // Crop image
      img.Image cropped = img.copyCrop(
        image,
        x: cropX,
        y: cropY,
        width: cropWidth,
        height: cropHeight,
      );

      // Save
      final tempDir = Directory.systemTemp;
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final tempFile = File('${tempDir.path}/cropped_$timestamp.jpg');
      await tempFile.writeAsBytes(img.encodeJpg(cropped, quality: 92));

      return tempFile;
    } catch (e) {
      debugPrint('Error cropping image: $e');
      return imageFile;
    }
  }

  /// Auto detect document edges (simple version)
  /// Returns suggested crop rectangle [x, y, width, height]
  static Future<Map<String, double>> detectDocumentEdges(File imageFile) async {
    try {
      // Untuk sekarang, return default crop (10% padding dari setiap sisi)
      // Implementasi edge detection yang lebih advanced bisa ditambahkan nanti
      return {'x': 0.05, 'y': 0.05, 'width': 0.90, 'height': 0.90};
    } catch (e) {
      debugPrint('Error detecting edges: $e');
      return {'x': 0.0, 'y': 0.0, 'width': 1.0, 'height': 1.0};
    }
  }

  /// Enhance document image (sharpen, contrast)
  static Future<File> enhanceDocument(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);

      if (image == null) return imageFile;

      // Sharpen
      img.Image sharpened = img.adjustColor(
        image,
        contrast: 1.2,
        saturation: 0.8,
      );

      // Save
      final tempDir = Directory.systemTemp;
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final tempFile = File('${tempDir.path}/enhanced_$timestamp.jpg');
      await tempFile.writeAsBytes(img.encodeJpg(sharpened, quality: 92));

      return tempFile;
    } catch (e) {
      debugPrint('Error enhancing image: $e');
      return imageFile;
    }
  }

  /// Get image dimensions
  static Future<Map<String, int>?> getImageDimensions(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);

      if (image == null) return null;

      return {'width': image.width, 'height': image.height};
    } catch (e) {
      debugPrint('Error getting dimensions: $e');
      return null;
    }
  }
}
