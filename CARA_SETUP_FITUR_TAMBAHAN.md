# BukuKu — Panduan Setup & Testing 10 Kriteria

Aplikasi **perpustakaan (BukuKu)** — FIRDA HASAN ALI · 2301111110023

Dokumen ini menjelaskan cara menjalankan aplikasi dan menguji **10 kriteria** (fitur 5–10 baru ditambahkan).

---

## 1. Persiapan (WAJIB dijalankan sekali)

```bash
# 1) Ambil semua package
flutter pub get

# 2) KHUSUS WEB: siapkan file SQLite untuk browser
#    (menyalin sqlite3.wasm + worker ke folder web/)
dart run sqflite_common_ffi_web:setup
```

> ⚠️ Kalau langkah ke-2 dilewati, fitur Local Storage (SQLite) TIDAK jalan di web dan akan error saat membuka tab Pinjam/Riwayat.

---

## 2. Menjalankan Aplikasi

### Opsi A — Web (paling ringan, cocok untuk laptop tanpa Android Studio)
```bash
flutter run -d edge      # atau: flutter run -d chrome
```

### Opsi B — Emulator / HP Android
```bash
flutter run              # pastikan emulator/HP sudah aktif
```

> Satu kode program ini jalan di **web maupun emulator/HP**. Tidak perlu ganti kode.

---

## 3. Daftar 10 Kriteria & Cara Tesnya

| # | Kriteria | Lokasi di App | Cara Uji |
|---|----------|---------------|----------|
| 1 | Widget Layout | semua layar | Buka app, lihat susunan Column/Row/Card/Scaffold rapi |
| 2 | Widget Component | semua layar | Tombol, Card, TextField, Icon, dll tampil |
| 3 | Navigasi | Bottom Navigation (6 tab) + tombol | Pindah antar tab; tab Pinjam → ikon Riwayat |
| 4 | List View | Koleksi & Beranda | Scroll daftar buku (ListView/GridView) |
| 5 | **Local Storage (SQLite)** | Pinjam → Riwayat | Isi form Pinjam → Simpan → buka Riwayat → data ada; tutup & buka lagi app → data TETAP ada |
| 6 | Widget Form | Pinjam | Form validasi (kosongkan field → muncul pesan error) |
| 7 | **REST API** | Online → tab "REST API" | Ketik judul (mis. "Harry Potter") → hasil buku dari internet muncul |
| 8 | **Camera (Foto + Video)** | Kamera | Ambil/pilih FOTO lalu VIDEO; video bisa diputar |
| 9 | **GPS & Location** | Peta | Tekan "Lokasi Saya" → izinkan lokasi → marker biru + koordinat asli muncul |
| 10 | **Security API Call** | Online → tab "Secure API" | "Tanpa Token" → HTTP 401; "Dengan Token" → HTTP 200 (pakai header Bearer) |

---

## 4. Catatan Izin (Permission)

- **Web (Edge/Chrome):**
  - Lokasi & kamera: browser akan menampilkan popup "Allow". Klik **Allow**.
  - GPS web butuh dijalankan di `localhost`/https (otomatis saat `flutter run`).
- **Emulator Android:**
  - Lokasi: buka **Extended controls ("...")** → **Location** → set titik → **Send**, baru tekan "Lokasi Saya".
  - Kamera: emulator memakai webcam laptop / pola default; izinkan popup permission.
- **HP Android asli:** izinkan Lokasi & Kamera saat diminta.

---

## 5. Ringkasan Teknis Fitur Baru

- **SQLite:** `lib/services/db_service.dart` (otomatis pilih native / web-wasm), model `lib/models/peminjaman_model.dart`, layar `lib/screens/riwayat_screen.dart`.
- **REST + Security API:** `lib/services/api_service.dart` (Open Library + httpbin Bearer), layar `lib/screens/online_screen.dart`.
- **Video:** `lib/screens/kamera_screen.dart` + conditional import `video_factory_io.dart` / `video_factory_web.dart`.
- **GPS:** `lib/screens/peta_screen.dart` (paket `geolocator`), tile map memakai CARTO (bebas error 403).
