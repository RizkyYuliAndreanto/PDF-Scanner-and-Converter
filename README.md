# 📱 R-Scanner & Converter

**Aplikasi Full Client-Side** untuk mengkonversi gambar dan dokumen menjadi PDF secara offline menggunakan Flutter.

![Version](https://img.shields.io/badge/version-1.0.0-blue)
![Flutter](https://img.shields.io/badge/Flutter-3.10.4-02569B?logo=flutter)
![Platform](https://img.shields.io/badge/platform-Android%20%7C%20iOS-lightgrey)

---

## 📖 Daftar Isi

- [Overview](#-overview)
- [Fitur Utama](#-fitur-utama)
- [Tech Stack](#-tech-stack)
- [Arsitektur Project](#-arsitektur-project)
- [Struktur Folder](#-struktur-folder)
- [Alur Pembuatan Project](#-alur-pembuatan-project)
- [Cara Instalasi](#-cara-instalasi)
- [Cara Penggunaan](#-cara-penggunaan)
- [Konfigurasi](#%EF%B8%8F-konfigurasi)
- [Flow Fungsional](#-flow-fungsional)
- [Screenshot](#-screenshot)
- [Troubleshooting](#-troubleshooting)
- [Roadmap](#-roadmap)
- [Lisensi](#-lisensi)

---

## 🎯 Overview

**R-Scanner & Converter** adalah aplikasi mobile berbasis Flutter yang memungkinkan pengguna untuk:

- ✅ **Mengkonversi gambar ke PDF** (Multi-image support)
- 🚧 **Memindai dokumen dengan kamera** (Smart Scanner dengan filter)
- 🚧 **Mengkonversi DOCX ke PDF** (Ekstraksi teks otomatis)

**🔒 100% Client-Side Processing** - Semua proses dilakukan di perangkat Anda, tidak ada data yang dikirim ke server eksternal. Privacy dan security terjamin!

---

## ✨ Fitur Utama

### ✅ P1: Image to PDF (SUDAH IMPLEMENTASI)

- **Multi-image selection** - Pilih banyak gambar sekaligus dari galeri
- **Drag & Drop reordering** - Atur urutan halaman PDF dengan mudah
- **Real-time preview** - Lihat preview gambar sebelum dikonversi
- **High-quality output** - Generate PDF format A4 dengan kualitas tinggi
- **Permission handling** - Otomatis request permission storage
- **Error handling** - Notifikasi error yang informatif
- **Loading states** - Indikator loading saat proses berlangsung
- **Empty state UI** - Ilustrasi dan panduan saat belum ada gambar

### 🚧 P2: Smart Scanner (DALAM PENGEMBANGAN)

- **Camera integration** - Buka kamera untuk scanning dokumen
- **B&W filter** - Filter hitam-putih untuk hasil scan lebih jelas
- **Auto crop & enhance** - Deteksi tepi dokumen otomatis
- **Multi-page scanning** - Scan beberapa halaman sekaligus

### 🚧 P3: DOCX to PDF (DALAM PENGEMBANGAN)

- **File picker** - Pilih file DOCX dari storage
- **Text extraction** - Ekstrak teks dari dokumen Word
- **PDF conversion** - Konversi teks ke format PDF dengan layout yang rapi

---

## 🛠️ Tech Stack

### Framework & Language

- **Flutter** `^3.10.4` - Cross-platform UI framework
- **Dart** `^3.10.4` - Programming language

### Core Dependencies

| Library                    | Version | Fungsi                                      |
| -------------------------- | ------- | ------------------------------------------- |
| `pdf`                      | ^3.11.3 | Library untuk membuat dokumen PDF           |
| `printing`                 | ^5.14.2 | Preview, save, dan share PDF                |
| `camera`                   | ^0.11.3 | Akses kamera device                         |
| `file_picker`              | ^10.3.7 | Pilih file dari galeri/storage              |
| `image`                    | ^4.3.0  | Image processing (resize, filter, compress) |
| `path_provider`            | ^2.1.5  | Akses direktori penyimpanan                 |
| `permission_handler`       | ^12.0.1 | Handle runtime permissions                  |
| `docx_to_text`             | ^1.0.1  | Ekstrak teks dari file DOCX                 |
| `opencv_dart`              | ^1.3.0  | Computer vision untuk edge detection        |
| `cunning_document_scanner` | ^1.3.2  | Document scanning & cropping                |
| `path`                     | ^1.9.0  | Path manipulation utilities                 |
| `cupertino_icons`          | ^1.0.8  | iOS-style icons                             |

### Dev Dependencies

- `flutter_test` - Testing framework
- `flutter_lints` ^6.0.0 - Linting rules

---

## 🏗️ Arsitektur Project

Project ini menggunakan **Clean Architecture** dengan pemisahan yang jelas antara:

```
┌─────────────────────────────────────────┐
│            PRESENTATION LAYER            │
│  (Screens, Widgets, UI Components)      │
└─────────────────────────────────────────┘
                  ↓
┌─────────────────────────────────────────┐
│            BUSINESS LOGIC LAYER          │
│  (Services, Use Cases, State Management) │
└─────────────────────────────────────────┘
                  ↓
┌─────────────────────────────────────────┐
│              DATA LAYER                  │
│  (Models, File I/O, External APIs)       │
└─────────────────────────────────────────┘
```

### Design Pattern

- **MVC (Model-View-Controller)** untuk structure
- **Service Pattern** untuk business logic
- **StatefulWidget** untuk state management
- **Singleton Pattern** untuk service instances

---

## 📂 Struktur Folder

```
r_scanner/
│
├── lib/
│   ├── main.dart                          # Entry point aplikasi
│   │
│   ├── models/                            # Data models
│   │   └── image_item.dart                # Model untuk gambar yang dipilih
│   │
│   ├── screens/                           # Halaman UI
│   │   ├── home_screen.dart               # Menu utama (4 cards)
│   │   ├── image_gallery_screen.dart      # P1: Image picker & converter
│   │   ├── camera_scanner_screen.dart     # P2: Camera scanner
│   │   ├── document_edge_detection_screen.dart  # P2: Edge detection
│   │   ├── document_enhancer_screen.dart  # P2: Image enhancement
│   │   ├── image_preview_screen.dart      # Preview gambar
│   │   └── scanner_gallery_screen.dart    # Gallery hasil scan
│   │
│   ├── services/                          # Business logic
│   │   ├── pdf_service.dart               # Service untuk PDF operations
│   │   ├── camera_service.dart            # Service untuk camera operations
│   │   └── image_processor_service.dart   # Service untuk image processing
│   │
│   └── widgets/                           # Reusable components
│       └── menu_card.dart                 # Widget kartu menu
│
├── android/                               # Android platform code
├── ios/                                   # iOS platform code
├── web/                                   # Web platform code
├── windows/                               # Windows platform code
├── linux/                                 # Linux platform code
├── macos/                                 # macOS platform code
│
├── test/                                  # Unit & widget tests
│   └── widget_test.dart
│
├── pubspec.yaml                           # Dependencies & assets
├── analysis_options.yaml                  # Linting rules
├── README.md                              # Dokumentasi ini
├── PROJECT_GUIDE.md                       # Panduan project lengkap
├── STATUS.md                              # Status implementasi
└── IMPLEMENTATION_P2_P3.md                # Panduan implementasi P2 & P3
```

---

## 🚀 Alur Pembuatan Project

### Phase 1: Setup & Planning (✅ SELESAI)

1. **Inisialisasi project Flutter**

   ```bash
   flutter create r_scanner
   ```

2. **Analisis requirement**

   - Definisi 3 fitur utama (P1, P2, P3)
   - Pemilihan library yang sesuai
   - Desain arsitektur folder

3. **Setup dependencies**

   - Tambahkan semua dependencies ke `pubspec.yaml`
   - Run `flutter pub get`

4. **Konfigurasi platform**
   - Android: Update `AndroidManifest.xml` (permissions)
   - Android: Update `build.gradle.kts` (minSdk, targetSdk)
   - iOS: Update `Info.plist` (permissions)

### Phase 2: P1 - Image to PDF (✅ SELESAI)

1. **Buat data model**

   - `models/image_item.dart` - Model untuk menyimpan data gambar

2. **Buat service layer**

   - `services/pdf_service.dart` - Logic untuk generate PDF
   - Implementasi method `generatePdfFromImages()`
   - Implementasi method `savePdfToFile()`

3. **Buat reusable widgets**

   - `widgets/menu_card.dart` - Widget kartu menu dengan badge

4. **Buat screens**

   - `screens/home_screen.dart` - Menu utama dengan 4 kartu
   - `screens/image_gallery_screen.dart` - Image picker & reorder

5. **Implementasi fitur inti**

   - Multi-image selection dengan `file_picker`
   - Drag & drop reordering
   - Preview gambar dalam grid
   - Generate PDF dengan library `pdf`
   - Preview & save PDF dengan library `printing`

6. **Implementasi UX enhancements**
   - Permission handling
   - Loading states
   - Error handling
   - Confirmation dialogs
   - Snackbar notifications
   - Empty state UI

### Phase 3: P2 - Smart Scanner (🚧 DALAM PROGRES)

1. **Setup camera service**

   - `services/camera_service.dart` - Camera controller & capture
   - Initialize camera dengan `camera` plugin
   - Implementasi capture & filter

2. **Buat camera screens**

   - `screens/camera_scanner_screen.dart` - Camera view & capture
   - `screens/document_edge_detection_screen.dart` - Edge detection
   - `screens/document_enhancer_screen.dart` - Image enhancement

3. **Implementasi image processing**

   - `services/image_processor_service.dart` - Filters & enhancement
   - Black & white filter dengan library `image`
   - Auto crop dengan OpenCV
   - Brightness & contrast adjustment

4. **Integrasi dengan PDF service**
   - Multi-page scanning
   - Auto-save scanned images
   - Generate PDF dari hasil scan

### Phase 4: P3 - DOCX to PDF (🚧 BELUM DIMULAI)

1. **File picker untuk DOCX**

   - Extend `file_picker` untuk file type DOCX

2. **Text extraction service**

   - Gunakan `docx_to_text` untuk ekstrak teks
   - Parse formatting & structure

3. **PDF generator dari teks**
   - Extend `pdf_service.dart`
   - Layout teks dalam PDF
   - Preserve formatting (bold, italic, etc.)

### Phase 5: Testing & Optimization (🚧 BELUM DIMULAI)

1. **Unit testing**

   - Test service methods
   - Test data models

2. **Widget testing**

   - Test screen interactions
   - Test state management

3. **Integration testing**

   - Test full user flows
   - Test permission handling

4. **Performance optimization**

   - Image compression
   - Memory management
   - Loading time optimization

5. **Bug fixes & polish**
   - Fix UI glitches
   - Improve error messages
   - Optimize animations

---

## 💻 Cara Instalasi

### Prerequisites

Pastikan Anda sudah install:

- **Flutter SDK** >= 3.10.4 ([Download Flutter](https://flutter.dev))
- **Android Studio** / **VS Code** dengan Flutter extension
- **Android SDK** (untuk build Android)
- **Xcode** (untuk build iOS - Mac only)

### Langkah Instalasi

1. **Clone repository**

   ```bash
   git clone https://github.com/yourusername/r_scanner.git
   cd r_scanner
   ```

2. **Install dependencies**

   ```bash
   flutter pub get
   ```

3. **Check Flutter setup**

   ```bash
   flutter doctor
   ```

   Pastikan tidak ada error critical (tanda ✗)

4. **Connect device atau start emulator**

   ```bash
   flutter devices
   ```

5. **Run aplikasi**
   ```bash
   flutter run
   ```

### Build APK (Android)

```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release

# APK will be at: build/app/outputs/flutter-apk/
```

### Build IPA (iOS)

```bash
# Release build
flutter build ios --release

# Open Xcode untuk archive & upload
open ios/Runner.xcworkspace
```

---

## 📱 Cara Penggunaan

### P1: Image to PDF

1. **Buka aplikasi** → Anda akan melihat Home Screen dengan 4 kartu menu
2. **Tap "Image to PDF"** (kartu dengan badge P1)
3. **Tap tombol "Tambah Gambar"** di pojok kanan bawah
4. **Pilih beberapa gambar** dari galeri (bisa pilih banyak sekaligus)
5. **Atur urutan** gambar dengan cara:
   - Tekan dan tahan gambar
   - Drag ke posisi yang diinginkan
6. **Hapus gambar** (opsional) dengan tap icon delete
7. **Tap "Buat PDF"** di bagian bawah
8. **Preview PDF** akan muncul
9. **Save atau Share** PDF sesuai kebutuhan

### P2: Smart Scanner (Coming Soon)

1. Buka aplikasi → Tap "Smart Scanner"
2. Kamera akan terbuka
3. Arahkan kamera ke dokumen
4. Tap tombol capture
5. Pilih filter (Original / B&W)
6. Crop & enhance gambar
7. Scan halaman berikutnya atau generate PDF

### P3: DOCX to PDF (Coming Soon)

1. Buka aplikasi → Tap "DOCX to PDF"
2. Pilih file DOCX dari storage
3. Preview teks hasil ekstraksi
4. Tap "Convert to PDF"
5. PDF akan otomatis dibuat

---

## ⚙️ Konfigurasi

### Android Configuration

**File: `android/app/src/main/AndroidManifest.xml`**

```xml
<!-- Permissions -->
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES"
                 android:minSdkVersion="33" />

<uses-feature android:name="android.hardware.camera" android:required="false" />
<uses-feature android:name="android.hardware.camera.autofocus" android:required="false" />
```

**File: `android/app/build.gradle.kts`**

```kotlin
android {
    compileSdk = 34

    defaultConfig {
        minSdk = 21
        targetSdk = 34
    }
}
```

### iOS Configuration

**File: `ios/Runner/Info.plist`**

```xml
<key>NSCameraUsageDescription</key>
<string>Aplikasi membutuhkan akses kamera untuk scan dokumen</string>

<key>NSPhotoLibraryUsageDescription</key>
<string>Aplikasi membutuhkan akses galeri untuk memilih gambar</string>

<key>NSPhotoLibraryAddUsageDescription</key>
<string>Aplikasi membutuhkan akses untuk menyimpan gambar</string>
```

---

## 🔄 Flow Fungsional

### Flow P1: Image to PDF

```
┌─────────────┐
│  Home Screen │
└──────┬──────┘
       │ Tap "Image to PDF"
       ▼
┌────────────────────────┐
│ ImageGalleryScreen     │
└──────┬─────────────────┘
       │ Tap "Tambah Gambar"
       ▼
┌────────────────────────┐
│ File Picker (Native)   │◄──── Multi-select images
└──────┬─────────────────┘
       │ Images selected
       ▼
┌────────────────────────┐
│ ImageItem Model        │◄──── Convert to ImageItem objects
│ (List<ImageItem>)      │
└──────┬─────────────────┘
       │ Display in UI
       ▼
┌────────────────────────┐
│ ReorderableListView    │◄──── User can drag & drop
│ + Image Preview        │
└──────┬─────────────────┘
       │ Tap "Buat PDF"
       ▼
┌────────────────────────┐
│ PdfService             │
│ .generatePdfFromImages()│
└──────┬─────────────────┘
       │ Convert images to PDF
       ▼
┌────────────────────────┐
│ Printing.layoutPdf()   │◄──── Show PDF preview
└──────┬─────────────────┘
       │ User saves/shares
       ▼
┌────────────────────────┐
│ PDF Saved to Device    │
└────────────────────────┘
```

### State Management Flow

```
┌─────────────────────────────────────────────┐
│ ImageGalleryScreen (StatefulWidget)         │
│                                             │
│  State:                                     │
│  • List<ImageItem> selectedImages = []      │
│  • bool isLoading = false                   │
│                                             │
│  Methods:                                   │
│  • pickImages() → Update selectedImages     │
│  • removeImage(index) → Remove from list    │
│  • clearAllImages() → Clear list            │
│  • setState() → Rebuild UI                  │
└─────────────────────────────────────────────┘
```

### Error Handling Flow

```
Try pickImages()
├── Success → Add to selectedImages → Show success snackbar
└── Catch error → Show error snackbar

Try generatePDF()
├── No images? → Show "Tidak ada gambar" snackbar
├── Success → Show "PDF berhasil dibuat" snackbar
└── Catch error → Show error details snackbar
```

---

## 📸 Screenshot

_Coming soon - Tambahkan screenshot aplikasi di sini_

---

## 🐛 Troubleshooting

### Problem: Permission denied saat akses galeri

**Solusi:**

1. Pastikan permission sudah ditambahkan di `AndroidManifest.xml`
2. Uninstall dan reinstall aplikasi
3. Check device settings → Apps → R-Scanner → Permissions → Enable Storage

### Problem: Build error - minSdkVersion too low

```
Error: The plugin camera requires a higher Android SDK version.
```

**Solusi:**
Update `android/app/build.gradle.kts`:

```kotlin
defaultConfig {
    minSdk = 21  // Minimal SDK 21
}
```

### Problem: Gradle build error

**Solusi:**

```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

### Problem: Camera tidak muncul di emulator

**Solusi:**

- Emulator Android tidak support kamera hardware
- Gunakan device fisik untuk test camera
- Atau enable webcam di emulator settings

### Problem: PDF preview tidak muncul

**Solusi:**

1. Check apakah ada aplikasi PDF reader di device
2. Install Google PDF Viewer atau Adobe Reader
3. Restart aplikasi

---

## 🗺️ Roadmap

### ✅ Version 1.0.0 (Current)

- ✅ P1: Image to PDF fully functional
- ✅ Material 3 UI design
- ✅ Drag & drop reordering
- ✅ Permission handling
- ✅ Error handling & validations

### 🚧 Version 1.1.0 (Next Release)

- 🚧 P2: Smart Scanner implementation
- 🚧 Camera integration
- 🚧 B&W filter
- 🚧 Auto crop & edge detection
- 🚧 Multi-page scanning

### 🔮 Version 1.2.0 (Future)

- 🔮 P3: DOCX to PDF
- 🔮 Image compression
- 🔮 Settings page
- 🔮 PDF templates
- 🔮 Dark mode
- 🔮 Cloud backup (optional)

### 🌟 Version 2.0.0 (Long Term)

- 🌟 OCR (Text recognition)
- 🌟 QR Code scanner
- 🌟 Batch processing
- 🌟 PDF editing (merge, split, rotate)
- 🌟 Export to other formats (PNG, DOCX, etc.)

---

## 👥 Kontribusi

Kontribusi selalu welcome! Jika Anda ingin berkontribusi:

1. Fork repository ini
2. Buat branch baru (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add some AmazingFeature'`)
4. Push ke branch (`git push origin feature/AmazingFeature`)
5. Buat Pull Request

---

## 📄 Lisensi

Project ini menggunakan lisensi MIT. Lihat file `LICENSE` untuk detail lengkap.

---

## 📞 Kontak & Support

Jika ada pertanyaan atau issue:

- 📧 Email: your.email@example.com
- 🐛 Issues: [GitHub Issues](https://github.com/yourusername/r_scanner/issues)
- 💬 Discussions: [GitHub Discussions](https://github.com/yourusername/r_scanner/discussions)

---

## 🙏 Credits

Project ini menggunakan open-source libraries berikut:

- [Flutter](https://flutter.dev) - UI Framework
- [pdf](https://pub.dev/packages/pdf) - PDF generation
- [printing](https://pub.dev/packages/printing) - PDF preview & save
- [camera](https://pub.dev/packages/camera) - Camera access
- [file_picker](https://pub.dev/packages/file_picker) - File selection
- [image](https://pub.dev/packages/image) - Image processing
- Dan library-library lainnya yang tercantum di `pubspec.yaml`

---

**Made with ❤️ using Flutter**

🔒 **100% Client-Side Processing** - Your privacy is our priority!
