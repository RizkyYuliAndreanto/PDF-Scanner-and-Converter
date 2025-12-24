import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/camera_service.dart';
import '../models/image_item.dart';
import 'image_preview_screen.dart';
import 'scanner_gallery_screen.dart';
import 'document_enhancer_screen.dart';

/// Screen untuk mengambil foto dokumen dengan kamera
class CameraScannerScreen extends StatefulWidget {
  const CameraScannerScreen({super.key});

  @override
  State<CameraScannerScreen> createState() => _CameraScannerScreenState();
}

class _CameraScannerScreenState extends State<CameraScannerScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  List<ImageItem> capturedImages = [];
  bool isLoading = true;
  bool isFlashOn = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPermissionsAndInitCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    CameraService.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_controller == null || !_controller!.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      _controller?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initCamera();
    }
  }

  /// Check permission dan init camera
  Future<void> _checkPermissionsAndInitCamera() async {
    final status = await Permission.camera.status;
    if (!status.isGranted) {
      final result = await Permission.camera.request();
      if (!result.isGranted) {
        if (mounted) {
          _showFloatingNotification(
            'Izin kamera diperlukan untuk scan dokumen',
            backgroundColor: Colors.red,
          );
          Navigator.pop(context);
        }
        return;
      }
    }

    await _initCamera();
  }

  /// Initialize camera
  Future<void> _initCamera() async {
    setState(() => isLoading = true);

    _controller = await CameraService.initializeCamera();

    if (_controller == null) {
      if (mounted) {
        _showFloatingNotification(
          'Tidak dapat membuka kamera',
          backgroundColor: Colors.red,
        );
        Navigator.pop(context);
      }
      return;
    }

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  /// Ambil foto
  Future<void> _takePicture() async {
    if (_controller == null || !_controller!.value.isInitialized) {
      _showFloatingNotification('Kamera belum siap');
      return;
    }

    setState(() => isLoading = true);

    try {
      File? photo = await CameraService.takePicture();

      if (photo != null && mounted) {
        // Step 1: Auto-enhance document
        final edgeDetectedImage = await Navigator.push<File>(
          context,
          MaterialPageRoute(
            builder: (context) => DocumentEnhancerScreen(imageFile: photo),
          ),
        );

        // Step 2: Jika ada hasil dari edge detection, lanjut ke preview
        if (edgeDetectedImage != null && mounted) {
          final result = await Navigator.push<File>(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  ImagePreviewScreen(imageFile: edgeDetectedImage),
            ),
          );

          // Jika user save foto dari preview
          if (result != null && mounted) {
            setState(() {
              capturedImages.add(
                ImageItem(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  file: result,
                ),
              );
            });

            _showFloatingNotification(
              'Foto disimpan! Total: ${capturedImages.length}',
              backgroundColor: Colors.green,
            );
          }
        }
      }
    } catch (e) {
      _showFloatingNotification(
        'Error: ${e.toString()}',
        backgroundColor: Colors.red,
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  /// Toggle flash
  Future<void> _toggleFlash() async {
    await CameraService.toggleFlash();
    setState(() {
      isFlashOn = CameraService.isFlashOn();
    });
  }

  /// Buka gallery untuk review foto sebelum generate PDF
  Future<void> _openGallery() async {
    if (capturedImages.isEmpty) {
      _showFloatingNotification('Belum ada foto yang disimpan');
      return;
    }

    final result = await Navigator.push<List<ImageItem>>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ScannerGalleryScreen(capturedImages: capturedImages),
      ),
    );

    // Jika user kembali dengan list (bisa kosong atau ada isinya)
    if (result != null) {
      setState(() {
        capturedImages = result;
      });
    }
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

  /// Konfirmasi keluar
  Future<bool> _onWillPop() async {
    if (capturedImages.isEmpty) return true;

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
          '${capturedImages.length} foto belum dibuat PDF. Keluar sekarang?',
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

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: capturedImages.isEmpty,
      onPopInvokedWithResult: (bool didPop, dynamic result) async {
        if (didPop) return;
        final shouldPop = await _onWillPop();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          title: const Text('Smart Scanner'),
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          actions: [
            // Flash toggle
            IconButton(
              icon: Icon(isFlashOn ? Icons.flash_on : Icons.flash_off),
              onPressed: _toggleFlash,
            ),
            // Counter foto
            if (capturedImages.isNotEmpty)
              Center(
                child: Container(
                  margin: const EdgeInsets.only(right: 16),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(
                    '${capturedImages.length}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
          ],
        ),
        body: isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Colors.white),
              )
            : Column(
                children: [
                  // Camera Preview
                  Expanded(
                    child: _controller == null
                        ? const Center(
                            child: Text(
                              'Kamera tidak tersedia',
                              style: TextStyle(color: Colors.white),
                            ),
                          )
                        : CameraPreview(_controller!),
                  ),

                  // Bottom Controls
                  Container(
                    padding: const EdgeInsets.all(20),
                    color: Colors.black,
                    child: SafeArea(
                      child: Row(
                        children: [
                          // Left Side: Gallery Button atau Empty Space
                          Expanded(
                            child: capturedImages.isNotEmpty
                                ? Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        onPressed: _openGallery,
                                        icon: Stack(
                                          children: [
                                            const Icon(
                                              Icons.photo_library,
                                              color: Colors.white,
                                              size: 32,
                                            ),
                                            Positioned(
                                              right: 0,
                                              top: 0,
                                              child: Container(
                                                padding: const EdgeInsets.all(
                                                  4,
                                                ),
                                                decoration: const BoxDecoration(
                                                  color: Colors.green,
                                                  shape: BoxShape.circle,
                                                ),
                                                child: Text(
                                                  '${capturedImages.length}',
                                                  style: const TextStyle(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Text(
                                        'Lihat',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  )
                                : const SizedBox(),
                          ),

                          // Center: Button Capture (selalu di tengah)
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 70,
                                height: 70,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 4,
                                  ),
                                ),
                                child: Material(
                                  color: Colors.white,
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    onTap: isLoading ? null : _takePicture,
                                    customBorder: const CircleBorder(),
                                    child: Center(
                                      child: Container(
                                        width: 60,
                                        height: 60,
                                        decoration: const BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Ambil Foto',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),

                          // Right Side: Empty Space untuk simetri
                          const Expanded(child: SizedBox()),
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
