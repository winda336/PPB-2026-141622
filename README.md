# Campus Lost & Found

Aplikasi mobile untuk membantu mahasiswa Universitas Sebelas Maret melaporkan dan mencari barang hilang atau ditemukan, serta membantu satpam mengelola titipan dan serah terima barang.

Final Project Pemrograman Perangkat Bergerak — PTIK FKIP UNS, 2026/2027.

## Fitur Utama

**Pengguna**
- Registrasi, login, dan profil.
- Laporan barang hilang dan ditemukan dengan foto opsional.
- Pencarian, filter, detail barang, dan penanda laporan lebih dari 14 hari.
- Laporan Saya: edit, hapus, dan tandai selesai laporan hilang milik sendiri.

**Satpam**
- Dashboard titipan berdasarkan pos (multi-pos).
- Edit, hapus, dan pencatatan serah terima barang.

## Teknologi

Flutter, Dart, Firebase Authentication, Cloud Firestore, dan Firestore Security Rules. Data disimpan dalam koleksi `users`, `items`, dan `pos`, dengan pembatasan hak akses sesuai peran.

## Cara Menjalankan

Pastikan Flutter SDK, emulator/perangkat Android, dan konfigurasi Firebase tersedia. Jika menggunakan proyek Firebase sendiri, aktifkan autentikasi Email/Password, konfigurasi FlutterFire, terapkan rules dan indeks, serta siapkan data pos dan akun satpam.

```bash
git clone https://github.com/winda336/PPB-2026-141622.git
cd PPB-2026-141622
flutter pub get
flutter run
```

## Tim Pengembang

| Nama | NIM | Kontribusi |
| --- | --- | --- |
| Merallda Prisca Daniza | K3524014 | Beranda, pencarian, filter, detail, dan UI |
| Winda Luthfi Itsnaini | K3524016 | Form laporan, foto, dan Laporan Saya |
| Aliswandani Nashifa S. P. | K3524022 | Firebase, autentikasi, satpam, dan Security Rules |

## Dokumentasi
- Demo : https://drive.google.com/file/d/1dojh46Fqqyks3uIMLUKlIZDUFVio4fw8/view?usp=sharing (Web) & https://drive.google.com/file/d/10Vhyecc-cV83Fr0NApqHQm3YbYt0ukp2/view?usp=drive_link (mobile)
- Pengujian : https://docs.google.com/document/d/1PvBB4SVEv3qNf08oQLAyqoDubEB3mHKl/edit?usp=sharing&ouid=104848173937028241258&rtpof=true&sd=true 
