# ABIZAR Absensi — Aplikasi Android Flutter Presensi & Penugasan Tim ABIZAR DEV

Aplikasi mobile Android internal untuk **Presensi & Penugasan Tim Developer ABIZAR DEV** menggunakan Flutter (Dart, Material 3) yang terhubung ke backend Supabase `attendance-api` v2.

## Fitur Utama
- **Autentikasi Supabase** (Email & Password, sesi persisten, auto-logout saat `401 UNAUTHORIZED`).
- **Beranda**: Header gradient, status jam masuk/pulang, pengaturan dinamis `WFO / WFH / HYBRID`, tombol cepat **Absen WFH Langsung**, banner update APK otomatis, dan grid **Rekap Presensi** 6 kategori (`Hari Kerja`, `Hadir`, `Izin`, `Sakit`, `Dinas Luar`, `Terlambat`).
- **Kehadiran**: Switcher bulan, kalender bulanan interaktif (`Sen–Min`) dengan pewarnaan status, dan detail daftar hadir per tanggal.
- **Scan QR - Presensi**: Kamera live (`mobile_scanner`), toggle flash, debounce 3 detik, validasi GPS WFO, dan Device Binding (`deviceId` + `deviceName`).
- **Penugasan (Kanban Board)**: 3 kolom horizontal (`TODO`, `DOING`, `DONE`), filter proyek, `+ Tambah tugas`, pindah kolom, ubah prioritas/tenggat, dan checklist interaktif.
- **Profile & Notifikasi**: Informasi akun developer, tombol keluar akun dengan konfirmasi, serta halaman notifikasi dari ikon lonceng AppBar.

## Perintah Pengembangan & Build
```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```
Hasil build APK release tersimpan di `build/app/outputs/flutter-apk/app-release.apk`.
