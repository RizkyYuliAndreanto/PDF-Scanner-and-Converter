import 'dart:io';
import 'package:flutter/material.dart';
import 'package:edge_detection/edge_detection.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

/// Screen untuk auto-detect edge dokumen dan perspective correction
/// Menggunakan edge_detection package (OpenCV-based)
class DocumentEdgeDetectionScreen extends StatefulWidget {
  final File imageFile;

  const DocumentEdgeDetectionScreen({super.key, required this.imageFile});

  @override
  State<DocumentEdgeDetectionScreen> createState() =>
      _DocumentEdgeDetectionScreenState();
}

class _DocumentEdgeDetectionScreenState
    extends State<DocumentEdgeDetectionScreen> {
  bool isProcessing = false;
  String? processedImagePath;

  @override
  void initState() {
    super.initState();
    _processImage();
  }

  /// Process image dengan edge detection
  Future<void> _processImage() async {
    setState(() => isProcessing = true);

    try {
      // Copy image ke temporary directory
      final tempDir = await getTemporaryDirectory();
      final fileName = path.basename(widget.imageFile.path);
      final tempPath = path.join(tempDir.path, 'edge_detect_$fileName');
      await widget.imageFile.copy(tempPath);

      // Detect edges dan apply perspective correction
      final result = await EdgeDetection.detectEdge(
        tempPath,
        canUseGallery: false,
        androidScanTitle: 'Scanning Document',
        androidCropTitle: 'Crop Document',
        androidCropBlackWhiteTitle: 'Black & White',
        androidCropReset: 'Reset',
      );

      if (mounted) {
        setState(() {
          processedImagePath = result ? tempPath : null;
        });
      }
    } catch (e) {
      debugPrint('Edge detection error: $e');
      if (mounted) {
        _showFloatingNotification(
          'Auto-detect gagal, menggunakan manual crop',
          backgroundColor: Colors.orange,
        );
        // Fallback ke original image
        Navigator.pop(context, widget.imageFile);
      }
    } finally {
      if (mounted) {
        setState(() => isProcessing = false);
      }
    }
  }

  /// Save processed image
  void _saveAndReturn() {
    if (processedImagePath != null) {
      Navigator.pop(context, File(processedImagePath!));
    } else {
      Navigator.pop(context, widget.imageFile);
    }
  }

  /// Retake dengan original
  void _useOriginal() {
    Navigator.pop(context, widget.imageFile);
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
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Document Detection'),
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
                    'Detecting document edges...',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  SizedBox(height: 10),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      'Auto-detecting corners and correcting perspective',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ),
                ],
              ),
            )
          : processedImagePath != null
          ? Column(
              children: [
                // Preview hasil
                Expanded(
                  child: Container(
                    color: Colors.black,
                    child: Center(
                      child: Image.file(
                        File(processedImagePath!),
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
                          'Document detected and perspective corrected!',
                          style: TextStyle(color: Colors.white, fontSize: 14),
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
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              side: const BorderSide(color: Colors.white),
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Save
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            onPressed: _saveAndReturn,
                            icon: const Icon(Icons.check),
                            label: const Text('Use This'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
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
