# 🚀 Panduan Implementasi P2 & P3

Dokumentasi ini menjelaskan langkah-langkah implementasi untuk fitur Smart Scanner (P2) dan DOCX to PDF (P3).

---

## 📷 P2: Smart Scanner Implementation

### 1. Buat Service untuk Camera

File: `lib/services/camera_service.dart`

```dart
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image/image.dart' as img;

class CameraService {
  static CameraController? _controller;
  static List<CameraDescription>? _cameras;

  // Initialize camera
  static Future<CameraController?> initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras!.isEmpty) return null;

      _controller = CameraController(
        _cameras![0], // Back camera
        ResolutionPreset.high,
        enableAudio: false,
      );

      await _controller!.initialize();
      return _controller;
    } catch (e) {
      debugPrint('Error initializing camera: $e');
      return null;
    }
  }

  // Take picture
  static Future<File?> takePicture() async {
    if (_controller == null || !_controller!.value.isInitialized) {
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

  // Apply black & white filter
  static Future<File> applyBlackWhiteFilter(File imageFile) async {
    // Read image
    final bytes = await imageFile.readAsBytes();
    img.Image? image = img.decodeImage(bytes);

    if (image == null) return imageFile;

    // Convert to grayscale
    img.Image grayscale = img.grayscale(image);

    // Increase contrast untuk hasil lebih tajam
    img.Image contrast = img.adjustColor(
      grayscale,
      contrast: 1.3,
      brightness: 1.1,
    );

    // Save to temp file
    final tempDir = await Directory.systemTemp.createTemp();
    final tempFile = File('${tempDir.path}/filtered_${DateTime.now().millisecondsSinceEpoch}.jpg');
    await tempFile.writeAsBytes(img.encodeJpg(contrast, quality: 90));

    return tempFile;
  }

  // Dispose camera
  static void dispose() {
    _controller?.dispose();
    _controller = null;
  }
}
```

### 2. Buat Screen untuk Camera Scanner

File: `lib/screens/camera_scanner_screen.dart`

```dart
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'dart:io';
import '../services/camera_service.dart';
import '../services/pdf_service.dart';
import '../models/image_item.dart';

class CameraScannerScreen extends StatefulWidget {
  const CameraScannerScreen({super.key});

  @override
  State<CameraScannerScreen> createState() => _CameraScannerScreenState();
}

class _CameraScannerScreenState extends State<CameraScannerScreen> {
  CameraController? _controller;
  List<ImageItem> capturedImages = [];
  bool isLoading = true;
  bool useBlackWhiteFilter = true;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    _controller = await CameraService.initializeCamera();
    setState(() => isLoading = false);
  }

  Future<void> _takePicture() async {
    setState(() => isLoading = true);

    File? photo = await CameraService.takePicture();
    if (photo != null) {
      // Apply filter jika diperlukan
      if (useBlackWhiteFilter) {
        photo = await CameraService.applyBlackWhiteFilter(photo);
      }

      setState(() {
        capturedImages.add(ImageItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          file: photo!,
        ));
      });
    }

    setState(() => isLoading = false);
  }

  Future<void> _generatePdf() async {
    if (capturedImages.isEmpty) return;

    List<File> files = capturedImages.map((item) => item.file).toList();
    await PdfService.generatePdfFromImages(files, context: context);
  }

  @override
  void dispose() {
    CameraService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Smart Scanner'),
        backgroundColor: Colors.black,
        actions: [
          IconButton(
            icon: Icon(
              useBlackWhiteFilter ? Icons.filter_b_and_w : Icons.filter,
              color: useBlackWhiteFilter ? Colors.green : Colors.white,
            ),
            onPressed: () {
              setState(() => useBlackWhiteFilter = !useBlackWhiteFilter);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Camera Preview
          Expanded(
            flex: 3,
            child: isLoading || _controller == null
                ? const Center(child: CircularProgressIndicator())
                : CameraPreview(_controller!),
          ),

          // Captured images preview
          if (capturedImages.isNotEmpty)
            Container(
              height: 100,
              color: Colors.grey[900],
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: capturedImages.length,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.all(8),
                    width: 80,
                    child: Image.file(
                      capturedImages[index].file,
                      fit: BoxFit.cover,
                    ),
                  );
                },
              ),
            ),

          // Buttons
          Container(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Button Generate PDF
                if (capturedImages.isNotEmpty)
                  ElevatedButton.icon(
                    onPressed: _generatePdf,
                    icon: const Icon(Icons.picture_as_pdf),
                    label: Text('PDF (${capturedImages.length})'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),

                // Button Capture
                FloatingActionButton(
                  onPressed: _takePicture,
                  backgroundColor: Colors.white,
                  child: const Icon(Icons.camera_alt, color: Colors.black),
                ),

                // Button Clear
                if (capturedImages.isNotEmpty)
                  IconButton(
                    onPressed: () {
                      setState(() => capturedImages.clear());
                    },
                    icon: const Icon(Icons.delete, color: Colors.red),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

### 3. Update home_screen.dart

Ganti tombol Smart Scanner dengan:

```dart
MenuCard(
  title: "Smart Scanner",
  icon: Icons.document_scanner_rounded,
  color: Colors.green,
  badge: "P2",
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CameraScannerScreen(),
      ),
    );
  },
),
```

---

## 📄 P3: DOCX to PDF Implementation

### 1. Buat Service untuk DOCX

File: `lib/services/docx_service.dart`

```dart
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:docx_to_text/docx_to_text.dart';

class DocxService {
  // Pick DOCX file
  static Future<File?> pickDocxFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['docx'],
      );

      if (result != null && result.files.single.path != null) {
        return File(result.files.single.path!);
      }
      return null;
    } catch (e) {
      debugPrint('Error picking DOCX: $e');
      return null;
    }
  }

  // Extract text from DOCX
  static Future<String?> extractText(File docxFile) async {
    try {
      final bytes = await docxFile.readAsBytes();
      final text = docxToText(bytes);
      return text;
    } catch (e) {
      debugPrint('Error extracting text: $e');
      return null;
    }
  }
}
```

### 2. Buat Screen untuk DOCX Converter

File: `lib/screens/docx_converter_screen.dart`

```dart
import 'package:flutter/material.dart';
import 'dart:io';
import '../services/docx_service.dart';
import '../services/pdf_service.dart';

class DocxConverterScreen extends StatefulWidget {
  const DocxConverterScreen({super.key});

  @override
  State<DocxConverterScreen> createState() => _DocxConverterScreenState();
}

class _DocxConverterScreenState extends State<DocxConverterScreen> {
  File? selectedFile;
  String? extractedText;
  bool isLoading = false;

  Future<void> _pickDocx() async {
    setState(() => isLoading = true);

    File? file = await DocxService.pickDocxFile();
    if (file != null) {
      setState(() => selectedFile = file);

      // Extract text
      String? text = await DocxService.extractText(file);
      setState(() => extractedText = text);
    }

    setState(() => isLoading = false);
  }

  Future<void> _generatePdf() async {
    if (extractedText == null || extractedText!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak ada teks untuk dikonversi!')),
      );
      return;
    }

    await PdfService.generatePdfFromText(
      extractedText!,
      context: context,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DOCX to PDF'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Button Pick DOCX
            ElevatedButton.icon(
              onPressed: isLoading ? null : _pickDocx,
              icon: const Icon(Icons.folder_open),
              label: const Text('Pilih File DOCX'),
            ),

            const SizedBox(height: 20),

            // Preview text
            if (extractedText != null)
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      extractedText!,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 20),

            // Button Generate PDF
            if (extractedText != null)
              ElevatedButton.icon(
                onPressed: _generatePdf,
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text('Buat PDF'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
```

### 3. Update home_screen.dart

Ganti tombol DOCX to PDF dengan:

```dart
MenuCard(
  title: "DOCX to PDF",
  icon: Icons.file_present_rounded,
  color: Colors.orange,
  badge: "P3",
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const DocxConverterScreen(),
      ),
    );
  },
),
```

---

## 🧪 Testing Checklist

### P2 - Smart Scanner

- [ ] Kamera bisa terbuka tanpa crash
- [ ] Bisa mengambil foto
- [ ] Filter B&W berfungsi
- [ ] Bisa scan multiple halaman
- [ ] Preview gambar yang sudah difoto
- [ ] Generate PDF dari foto berhasil

### P3 - DOCX to PDF

- [ ] Bisa pilih file DOCX
- [ ] Ekstraksi teks berhasil
- [ ] Preview teks ditampilkan
- [ ] Generate PDF dari teks berhasil
- [ ] Handle error jika file corrupt

---

## ⚠️ Known Issues & Solutions

### Issue 1: Camera permission denied

**Solution**: Pastikan CAMERA permission ada di AndroidManifest.xml

### Issue 2: DOCX library error

**Solution**: Test dengan file DOCX sederhana dulu (tanpa gambar/tabel)

### Issue 3: Memory overflow dengan banyak foto

**Solution**: Compress gambar sebelum disimpan

---

## 📝 Next Steps

1. Implementasi P2 (Camera Scanner)
2. Test fitur camera di device fisik
3. Implementasi P3 (DOCX Converter)
4. Add image compression
5. Add settings page
6. Publish to Play Store

---

**Happy Coding! 🚀**
