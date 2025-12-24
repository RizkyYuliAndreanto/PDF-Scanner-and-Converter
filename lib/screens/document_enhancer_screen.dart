import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

/// Screen untuk auto-enhance dokumen dengan contrast dan sharpness
/// Menggunakan image package untuk enhancement sederhana
class DocumentEnhancerScreen extends StatefulWidget {
  final File imageFile;

  const DocumentEnhancerScreen({super.key, required this.imageFile});

  @override
  State<DocumentEnhancerScreen> createState() =>
      _DocumentEnhancerScreenState();
}

class _DocumentEnhancerScreenState extends State<DocumentEnhancerScreen> {
  bool isProcessing = false;
  File? processedImage;
  bool autoDetectFailed = false;

  @override
  void initState() {
    super.initState();
    _processImage();
  }

  /// Process image dengan simple edge detection
  Future<void> _processImage() async {
    setState(() => isProcessing = true);

    try {
      // Load image
      final bytes = await widget.imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);

      if (image == null) {
        throw Exception('Cannot decode image');
      }

      // Apply edge enhancement untuk make dokumen lebih jelas
      // 1. Convert to grayscale
      image = img.grayscale(image);

      // 2. Apply contrast
      image = img.adjustColor(image, contrast: 1.5, brightness: 1.1);

      // 3. Apply sharpen untuk edge yang lebih jelas
      image = img.convolution(image, [
        -1, -1, -1,
        -1,  9, -1,
        -1, -1, -1
      ]);

      // Save processed image
      final tempDir = await getTemporaryDirectory();
      final fileName = path.basename(widget.imageFile.path);
      final outputPath = path.join(
        tempDir.path,
        'processed_$fileName',
      );

      final output = File(outputPath);
      await output.writeAsBytes(img.encodeJpg(image, quality: 95));

      if (mounted) {
        setState(() {
          processedImage = output;
          isProcessing = false;
        });
      }
    } catch (e) {
      debugPrint('Edge detection error: $e');
      if (mounted) {
        setState(() {
          autoDetectFailed = true;
          isProcessing = false;
        });
      }
    }
  }

  /// Save processed image
  void _saveAndReturn() {
    if (processedImage != null) {
      Navigator.pop(context, processedImage!);
    } else {
      Navigator.pop(context, widget.imageFile);
    }
  }

  /// Use original
  void _useOriginal() {
    Navigator.pop(context, widget.imageFile);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Document Enhancement'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isProcessing
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.white),
                  SizedBox(height: 20),
                  Text(
                    'Enhancing document...',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  SizedBox(height: 10),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      'Auto-enhancing contrast and sharpness',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ),
                ],
              ),
            )
          : autoDetectFailed
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.orange,
                        size: 64,
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Auto-enhancement failed',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 40),
                        child: Text(
                          'Using original image instead',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                      ),
                      const SizedBox(height: 30),
                      ElevatedButton(
                        onPressed: _useOriginal,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 40,
                            vertical: 16,
                          ),
                        ),
                        child: const Text('Continue'),
                      ),
                    ],
                  ),
                )
              : processedImage != null
                  ? Column(
                      children: [
                        // Preview hasil
                        Expanded(
                          child: Container(
                            color: Colors.black,
                            child: Center(
                              child: Image.file(
                                processedImage!,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),

                        // Info box
                        Container(
                          padding: const EdgeInsets.all(16),
                          color: Colors.green[900],
                          child: const Row(
                            children: [
                              Icon(Icons.check_circle, color: Colors.white),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Document enhanced with better contrast and sharpness!',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Bottom buttons
                        Container(
                          padding: const EdgeInsets.all(16.0),
                          decoration: BoxDecoration(
                            color: Colors.grey[900],
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 10,
                                offset: const Offset(0, -5),
                              ),
                            ],
                          ),
                          child: SafeArea(
                            child: Row(
                              children: [
                                // Use Original
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: _useOriginal,
                                    icon: const Icon(Icons.undo),
                                    label: const Text('Use Original'),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 16),
                                      side:
                                          const BorderSide(color: Colors.white),
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // Save Enhanced
                                Expanded(
                                  flex: 2,
                                  child: ElevatedButton.icon(
                                    onPressed: _saveAndReturn,
                                    icon: const Icon(Icons.check),
                                    label: const Text('Use Enhanced'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 16),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    )
                  : const Center(
                      child: Text(
                        'Processing...',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
    );
  }
}
