import 'dart:io';
import 'package:flutter/material.dart';
import '../services/image_processor_service.dart';

/// Screen untuk preview dan edit foto yang baru diambil
/// Fitur: Original/B&W filter, Crop adjustment, Save/Retake
class ImagePreviewScreen extends StatefulWidget {
  final File imageFile;

  const ImagePreviewScreen({super.key, required this.imageFile});

  @override
  State<ImagePreviewScreen> createState() => _ImagePreviewScreenState();
}

class _ImagePreviewScreenState extends State<ImagePreviewScreen> {
  late File currentImage;
  File? originalImage;
  bool isBlackWhite = false;
  bool isProcessing = false;
  bool showCropTool = false;

  // Crop rectangle (dalam persentase 0.0 - 1.0)
  double cropX = 0.05;
  double cropY = 0.05;
  double cropWidth = 0.90;
  double cropHeight = 0.90;

  @override
  void initState() {
    super.initState();
    currentImage = widget.imageFile;
    originalImage = widget.imageFile;
  }

  /// Toggle filter B&W
  Future<void> _toggleBlackWhite() async {
    setState(() => isProcessing = true);

    try {
      if (isBlackWhite) {
        // Kembali ke original
        currentImage = originalImage!;
      } else {
        // Apply B&W filter
        final filtered = await ImageProcessorService.applyBlackWhiteFilter(
          originalImage!,
        );
        currentImage = filtered;
      }

      setState(() {
        isBlackWhite = !isBlackWhite;
      });
    } catch (e) {
      _showFloatingNotification(
        'Error: ${e.toString()}',
        backgroundColor: Colors.red,
      );
    } finally {
      setState(() => isProcessing = false);
    }
  }

  /// Apply crop
  Future<void> _applyCrop() async {
    setState(() => isProcessing = true);

    try {
      final cropped = await ImageProcessorService.cropImage(
        currentImage,
        cropX,
        cropY,
        cropWidth,
        cropHeight,
      );

      setState(() {
        currentImage = cropped;
        originalImage = cropped;
        showCropTool = false;
        // Reset crop ke default setelah apply
        cropX = 0.05;
        cropY = 0.05;
        cropWidth = 0.90;
        cropHeight = 0.90;
      });

      _showFloatingNotification(
        'Crop berhasil diterapkan',
        backgroundColor: Colors.green,
      );
    } catch (e) {
      _showFloatingNotification(
        'Error crop: ${e.toString()}',
        backgroundColor: Colors.red,
      );
    } finally {
      setState(() => isProcessing = false);
    }
  }

  /// Save dan return image
  void _saveImage() {
    Navigator.pop(context, currentImage);
  }

  /// Retake (kembali tanpa save)
  void _retake() {
    Navigator.pop(context, null);
  }

  /// Floating notification
  void _showFloatingNotification(String message, {Color? backgroundColor}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor ?? Colors.grey[800],
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.only(bottom: 100, left: 16, right: 16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Preview & Edit'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        leading: IconButton(icon: const Icon(Icons.close), onPressed: _retake),
      ),
      body: Column(
        children: [
          // Image Preview dengan Crop Overlay
          Expanded(
            child: Stack(
              children: [
                // Image
                Center(
                  child: InteractiveViewer(
                    panEnabled: !showCropTool,
                    scaleEnabled: !showCropTool,
                    minScale: 0.5,
                    maxScale: 3.0,
                    child: Image.file(currentImage, fit: BoxFit.contain),
                  ),
                ),

                // Crop Tool Overlay
                if (showCropTool)
                  Positioned.fill(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final imageWidth = constraints.maxWidth;
                        final imageHeight = constraints.maxHeight;

                        return Stack(
                          children: [
                            // Dark overlay
                            Container(color: Colors.black.withOpacity(0.5)),

                            // Crop Rectangle
                            Positioned(
                              left: cropX * imageWidth,
                              top: cropY * imageHeight,
                              child: GestureDetector(
                                onPanUpdate: (details) {
                                  setState(() {
                                    cropX += details.delta.dx / imageWidth;
                                    cropY += details.delta.dy / imageHeight;
                                    cropX = cropX.clamp(0.0, 1.0 - cropWidth);
                                    cropY = cropY.clamp(0.0, 1.0 - cropHeight);
                                  });
                                },
                                child: Container(
                                  width: cropWidth * imageWidth,
                                  height: cropHeight * imageHeight,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Colors.blue,
                                      width: 3,
                                    ),
                                  ),
                                  child: Stack(
                                    children: [
                                      // Corner handles
                                      _buildCornerHandle(
                                        Alignment.topLeft,
                                        imageWidth,
                                        imageHeight,
                                      ),
                                      _buildCornerHandle(
                                        Alignment.topRight,
                                        imageWidth,
                                        imageHeight,
                                      ),
                                      _buildCornerHandle(
                                        Alignment.bottomLeft,
                                        imageWidth,
                                        imageHeight,
                                      ),
                                      _buildCornerHandle(
                                        Alignment.bottomRight,
                                        imageWidth,
                                        imageHeight,
                                      ),

                                      // Grid lines
                                      _buildGridLines(),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),

                // Processing Overlay
                if (isProcessing)
                  Container(
                    color: Colors.black.withOpacity(0.7),
                    child: const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(color: Colors.white),
                          SizedBox(height: 16),
                          Text(
                            'Memproses...',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Bottom Controls
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.black,
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Filter & Edit Tools
                  if (!showCropTool)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // B&W Filter
                        _buildToolButton(
                          icon: Icons.filter_b_and_w,
                          label: isBlackWhite ? 'Original' : 'Hitam Putih',
                          onPressed: isProcessing ? null : _toggleBlackWhite,
                          isActive: isBlackWhite,
                        ),

                        // Crop Tool
                        _buildToolButton(
                          icon: Icons.crop,
                          label: 'Crop',
                          onPressed: isProcessing
                              ? null
                              : () {
                                  setState(() => showCropTool = true);
                                },
                        ),
                      ],
                    ),

                  // Crop Controls
                  if (showCropTool)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        TextButton.icon(
                          onPressed: () {
                            setState(() => showCropTool = false);
                          },
                          icon: const Icon(Icons.close, color: Colors.white),
                          label: const Text(
                            'Batal',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: isProcessing ? null : _applyCrop,
                          icon: const Icon(Icons.check),
                          label: const Text('Terapkan Crop'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                          ),
                        ),
                      ],
                    ),

                  const SizedBox(height: 16),

                  // Main Action Buttons
                  if (!showCropTool)
                    Row(
                      children: [
                        // Retake
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: isProcessing ? null : _retake,
                            icon: const Icon(Icons.camera_alt),
                            label: const Text('Foto Ulang'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Save & Continue
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: isProcessing ? null : _saveImage,
                            icon: const Icon(Icons.check_circle),
                            label: const Text('Simpan & Lanjut'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build tool button
  Widget _buildToolButton({
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
    bool isActive = false,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(
            color: isActive ? Colors.blue : Colors.grey[800],
            shape: BoxShape.circle,
          ),
          child: IconButton(
            onPressed: onPressed,
            icon: Icon(icon, color: Colors.white),
            iconSize: 28,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.blue : Colors.white,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  /// Build corner handle for crop tool
  Widget _buildCornerHandle(
    Alignment alignment,
    double imageWidth,
    double imageHeight,
  ) {
    return Align(
      alignment: alignment,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            if (alignment == Alignment.topLeft) {
              cropX += details.delta.dx / imageWidth;
              cropY += details.delta.dy / imageHeight;
              cropWidth -= details.delta.dx / imageWidth;
              cropHeight -= details.delta.dy / imageHeight;
            } else if (alignment == Alignment.topRight) {
              cropY += details.delta.dy / imageHeight;
              cropWidth += details.delta.dx / imageWidth;
              cropHeight -= details.delta.dy / imageHeight;
            } else if (alignment == Alignment.bottomLeft) {
              cropX += details.delta.dx / imageWidth;
              cropWidth -= details.delta.dx / imageWidth;
              cropHeight += details.delta.dy / imageHeight;
            } else if (alignment == Alignment.bottomRight) {
              cropWidth += details.delta.dx / imageWidth;
              cropHeight += details.delta.dy / imageHeight;
            }

            // Clamp values
            cropX = cropX.clamp(0.0, 0.9);
            cropY = cropY.clamp(0.0, 0.9);
            cropWidth = cropWidth.clamp(0.1, 1.0 - cropX);
            cropHeight = cropHeight.clamp(0.1, 1.0 - cropY);
          });
        },
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: Colors.blue,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
          ),
        ),
      ),
    );
  }

  /// Build grid lines untuk crop guide
  Widget _buildGridLines() {
    return Stack(
      children: [
        // Vertical lines
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          bottom: 0,
          child: Row(
            children: [
              const Spacer(),
              Container(width: 1, color: Colors.white.withOpacity(0.5)),
              const Spacer(),
              Container(width: 1, color: Colors.white.withOpacity(0.5)),
              const Spacer(),
            ],
          ),
        ),
        // Horizontal lines
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          bottom: 0,
          child: Column(
            children: [
              const Spacer(),
              Container(height: 1, color: Colors.white.withOpacity(0.5)),
              const Spacer(),
              Container(height: 1, color: Colors.white.withOpacity(0.5)),
              const Spacer(),
            ],
          ),
        ),
      ],
    );
  }
}
