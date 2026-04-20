# Jatong App

Jatong App adalah sebuah aplikasi produktivitas berbasis *mobile* (lintas platform) yang dibangun menggunakan spesifikasi lingkungan pengembangan modern dari Flutter dan Dart. Aplikasi ini menonjolkan fitur penjadwalan, jurnal, serta pencatatan harian yang dikelola dan dijalankan serba lokal guna memastikan privasi dan kecepatan pengguna.

## Fitur Utama

- **Penyimpanan Lokal Interaktif:** Data jurnal dan agenda harian Anda disimpan secara rapi dan aman di perangkat lokal menggunakan database **SQLite** (`sqflite`). Pilihan untuk beroperasi mandiri secara offline.
- **Notifikasi dan Pengingat Presisi:** Ditenagai oleh `flutter_local_notifications` dan `timezone`, Jatong App mampu menjadwalkan notifikasi dan alarm lokal (pengingat agenda) tanpa koneksi internet.
- **Catat Momen Lewat Kamera (Snap):** Kemampuan untuk langsung mengambil dokumentasi foto saat membukukan jurnal atau memilih gambar yang telah ada di galeri menggunakan kapabilitas `image_picker`.
- **Manajemen Izin Transparan:** Menggunakan fitur terkelola melalui `permission_handler` sehingga akses notifikasi dan penggunaan kamera diminta ke pengguna sebagaimana mestinya untuk keamanan lebih baik.
- **Lokalisasi Tanggal Terintegrasi:** Menjamin bahwa segala bentuk representasi tanggal, angka koma, dan waktu dicetak secara presisi sesuai kalender lokal menggunakan `intl`.

## Teknologi dan Pustaka (Dependencies)

Proyek ini telah dikonfigurasi untuk berjalan dengan dukungan librari handal di ekosistem Flutter:

*   **SDK Core**: Flutter (^3.11.4)
*   **Gaya Antarmuka**: Flutter Material Design, `google_fonts` (^6.2.1), `cupertino_icons` (^1.0.8)
*   **Sistem Penyimpanan**: `sqflite` (^2.4.1), `path` (^1.9.0)
*   **Interaksi Pemrosesan Gambar**: `image_picker` (^1.1.2)
*   **Notifikasi & Zona Waktu**: `flutter_local_notifications` (^18.0.1), `timezone` (^0.10.0)
*   **Penangan Perangkat**: `permission_handler` (^11.3.1)
*   **Formatters**: `intl` (^0.20.1)

## Persiapan Pengembangan

Pastikan Anda telah memiliki instalasi [Flutter](https://docs.flutter.dev/get-started/install) minimal versi 3.11 yang tervalidasi oleh sistem:

```bash
# 1. Mendapatkan semua dependensi
flutter pub get

# 2. Menjalankan aplikasi ke perangkat terhubung
flutter run
```

## Dukungan Sistem
Berdasarkan berkas proyek yang tersedia, aplikasi Jatong App saat ini dapat dibuild menargetkan OS umum berupa Android, iOS, Windows, Web, Linux, dan macOS.
