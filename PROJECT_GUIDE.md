# 📱 R-Scanner & Converter

Aplikasi **Full Client-Side** untuk mengkonversi gambar dan dokumen menjadi PDF secara offline.

## 🎯 Status Pengembangan

### ✅ P1 - Image to PDF (SELESAI)

- [x] Pilih multiple images dari galeri
- [x] Drag & drop untuk mengatur urutan
- [x] Preview gambar sebelum konversi
- [x] Generate PDF dengan kualitas A4
- [x] Permission handling (Storage)

### 🚧 P2 - Smart Scanner (Coming Soon)

- [ ] Buka kamera untuk scanning
- [ ] Filter Hitam-Putih/Grayscale
- [ ] Auto crop & enhance
- [ ] Multiple page scanning

### 🚧 P3 - DOCX to PDF (Coming Soon)

- [ ] Pilih file DOCX dari storage
- [ ] Ekstrak teks dari DOCX
- [ ] Convert ke format PDF

---

## 📂 Struktur Folder

```
lib/
├── main.dart                    # Entry point aplikasi
├── models/                      # Data models
│   └── image_item.dart          # Model untuk gambar
├── screens/                     # Halaman UI
│   ├── home_screen.dart         # Menu utama
│   └── image_gallery_screen.dart # Pilih gambar & konversi
├── services/                    # Business logic
│   └── pdf_service.dart         # Service untuk PDF operations
└── widgets/                     # Reusable components
    └── menu_card.dart           # Widget kartu menu
```

---

## 🛠️ Tech Stack

| Library              | Versi   | Kegunaan                    |
| -------------------- | ------- | --------------------------- |
| `pdf`                | ^3.11.3 | Membuat dokumen PDF         |
| `printing`           | ^5.14.2 | Preview & save PDF          |
| `camera`             | ^0.11.3 | Akses kamera                |
| `file_picker`        | ^10.3.7 | Pilih file dari galeri      |
| `image`              | ^4.3.0  | Image processing (filter)   |
| `path_provider`      | ^2.1.5  | Akses direktori penyimpanan |
| `permission_handler` | ^12.0.1 | Handle permissions          |
| `docx_to_text`       | ^1.0.1  | Ekstrak teks dari DOCX      |

---

## ⚙️ Konfigurasi Android

### AndroidManifest.xml

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
```

### build.gradle.kts

```kotlin
minSdk = 21
targetSdk = 34
compileSdk = 34
```

---

## 🚀 Cara Menjalankan

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Run di Android Device/Emulator

```bash
flutter run
```

### 3. Build APK Release

```bash
flutter build apk --release
```

---

## 📱 User Flow (P1 - Image to PDF)

```
1. Buka aplikasi → Home Screen
2. Pilih menu "Image to PDF"
3. Klik "Tambah Gambar" → Pilih gambar dari galeri
4. Atur urutan dengan drag & drop
5. Klik "Buat PDF"
6. Preview PDF muncul → Pilih Save/Share
```

---

## 🔒 Fitur Keamanan & Optimasi

### ✅ Sudah Diimplementasi:

- **Permission Handling**: Minta izin sebelum akses storage
- **Error Handling**: Try-catch untuk operasi file
- **Loading State**: Indikator loading saat proses
- **Validation**: Cek apakah ada gambar sebelum generate PDF

### 🚧 Akan Ditambahkan:

- **Image Compression**: Kompres gambar > 1MB
- **Memory Management**: Batasi jumlah gambar maksimal
- **File Size Limit**: Batasi ukuran file DOCX

---

## 🎨 UI/UX Features

- ✅ Material 3 Design
- ✅ Responsive grid layout
- ✅ Card-based navigation
- ✅ Drag & drop reordering
- ✅ Info badges (P1, P2, P3)
- ✅ Snackbar notifications
- ✅ Dialog confirmations
- ✅ Empty state illustrations

---

## 🐛 Troubleshooting

### Error: "Permission denied"

**Solusi**: Pastikan permission sudah ditambahkan di AndroidManifest.xml

### Error: "minSdkVersion too low"

**Solusi**: Set `minSdk = 21` di build.gradle.kts

### Build error: NDK version

**Solusi**: Update NDK di Android Studio atau set di local.properties

### Gambar tidak muncul

**Solusi**: Cek permission storage, pastikan user memberi akses

---

## 📝 Changelog

### v1.0.0 (Current)

- ✅ Implementasi P1: Image to PDF
- ✅ Struktur folder terorganisir
- ✅ Permission handling
- ✅ Drag & drop reordering
- ✅ Error handling & validations

### Next Release (v1.1.0)

- 🚧 P2: Smart Scanner with Camera
- 🚧 Filter Hitam-Putih
- 🚧 Auto crop & enhance

### Future (v1.2.0)

- 🚧 P3: DOCX to PDF
- 🚧 Settings page
- 🚧 PDF templates

---

## 📞 Support

Jika ada pertanyaan atau issue, silakan buat issue di repository ini.

---

**100% Client-Side Processing** 🔒  
Semua proses terjadi di perangkat Anda. Tidak ada data yang dikirim ke server!
