import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';

/// Service untuk handle operasi kamera
class CameraService {
  static CameraController? _controller;
  static List<CameraDescription>? _cameras;

  /// Initialize kamera (back camera untuk scanning)
  static Future<CameraController?> initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras == null || _cameras!.isEmpty) {
        debugPrint('No cameras available');
        return null;
      }

      // Pilih back camera (kamera belakang)
      final backCamera = _cameras!.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => _cameras!.first,
      );

      _controller = CameraController(
        backCamera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await _controller!.initialize();
      return _controller;
    } catch (e) {
      debugPrint('Error initializing camera: $e');
      return null;
    }
  }

  /// Ambil foto
  static Future<File?> takePicture() async {
    if (_controller == null || !_controller!.value.isInitialized) {
      debugPrint('Camera not initialized');
      return null;
    }

    try {
      final XFile photo = await _controller!.takePicture();
      return File(photo.path);
    } catch (e) {
      debugPrint('Error taking picture: $e');
      return null;
    }
  }

  /// Toggle flash
  static Future<void> toggleFlash() async {
    if (_controller == null || !_controller!.value.isInitialized) return;

    try {
      final currentFlashMode = _controller!.value.flashMode;
      if (currentFlashMode == FlashMode.off) {
        await _controller!.setFlashMode(FlashMode.torch);
      } else {
        await _controller!.setFlashMode(FlashMode.off);
      }
    } catch (e) {
      debugPrint('Error toggling flash: $e');
    }
  }

  /// Get current flash status
  static bool isFlashOn() {
    if (_controller == null) return false;
    return _controller!.value.flashMode == FlashMode.torch;
  }

  /// Dispose camera
  static Future<void> dispose() async {
    await _controller?.dispose();
    _controller = null;
  }

  /// Get controller
  static CameraController? get controller => _controller;
}
