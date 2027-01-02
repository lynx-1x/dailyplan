# DailyPlan+ · Kelompok 12

Agenda harian Android berbahasa Indonesia untuk mahasiswa Universitas Darussalam Gontor. Rencanakan jadwal per jam, lihat kegiatan berikutnya, lalu tutup hari dengan tiga pertanyaan refleksi.

**Abdullah Tsaqif Cakrawibowo · Andika Kurniawan Yulianto · Aripin Suprianto**

## Menjalankan aplikasi

Gunakan Flutter 3.35.7, Dart 3.9.2, JDK 17, SDK Android 36 dan NDK 27.0.12077973. Perangkat minimum Android 8 (API 26). Dari folder proyek jalankan perintah berikut.

```sh
flutter doctor
flutter pub get
flutter analyze
flutter test
flutter run
flutter build apk --release
```

APK berada di `build/app/outputs/flutter-apk/app-release.apk`. [Daftar rilis](https://github.com/lynx-1x/dailyplan/releases) memuat juga versi lama. Pilih DailyPlan+ versi 2 bila tersedia. Build kelas memakai tanda tangan debug dan ID `id.ac.unida.kelompok12.dailyplan`. Data versi 1 tidak dipindahkan. Build dari kunci yang berbeda tidak dapat dipasang sebagai pembaruan biasa. Menghapus aplikasi menghapus data lokal.

## Demo

1. Buat satu profil lokal dan PIN enam angka. Login berlaku sampai keluar atau proses berakhir. Verifikator PIN menggunakan PBKDF2 dan penyimpanan aman Android. SQLite berada di ruang aplikasi dan tidak dienkripsi terpisah. Tidak tersedia pemulihan PIN.
2. Tambah kegiatan, lokasi, kategori, prioritas, pengingat, dan barang bawaan dipisahkan koma. Ketuk judul untuk mengubah atau menghapus. Waktu yang bertumpuk ditolak. Jadwal harus selesai pada hari yang sama.
3. Pilih pengulangan setiap hari, Senin–Jumat atau hari tertentu dengan tanggal akhir hingga satu tahun. Perubahan berlaku untuk satu kejadian. Penghapusan dapat mencakup sisa seri.
4. Izinkan notifikasi dan alarm di Profil. Aplikasi menjadwalkan maksimal 64 pengingat terdekat dan memperbaruinya saat dibuka kembali atau jadwal berubah. Tanpa izin alarm presisi, Android bisa menunda notifikasi. Buka ulang setelah pindah zona waktu. Keluar mengunci tampilan tetapi pengingat tetap berjalan.
5. Tandai selesai atau lengkapi alasan terlewat. Buka Minggu untuk memilih hari dan Refleksi untuk menyimpan evaluasi. Kosongkan ketiga jawaban untuk menghapusnya. Fokus menggunakan waktu akhir selama proses aplikasi masih hidup.
6. Profil memuat mode gelap, izin dan hari libur. Agenda dan login berfungsi tanpa jaringan. [API Hari Libur](https://github.com/kresnasatya/api-harilibur) hanya menerima tahun, tanpa isi agenda atau nama. Hasil per tahun disimpan di SQLite. Hari kerja berarti Senin–Jumat, termasuk hari libur.

## Struktur

- `lib/agenda.dart` memuat model, aturan waktu dan pengulangan.
- `lib/store.dart` menangani transaksi SQLite, jurnal, cache dan REST.
- `lib/access.dart` dan `lib/reminders.dart` menangani PIN dan notifikasi.
- `lib/planner.dart` memisahkan state dan aksi melalui ChangeNotifier.
- `lib/main.dart`, `dashboard.dart`, dan `editor.dart` menampilkan halaman Material 3.
- `test/` menguji model, penyimpanan dan aplikasi. [Skenario manual](docs/testing.md) untuk perangkat fisik.

Acuan desain berupa [navigasi adaptif Flutter](https://api.flutter.dev/flutter/material/NavigationRail-class.html) dan [agenda serta fokus TickTick](https://ticktick.com/features). Palet hijau pinus, limau, dan koral membedakan aktivitas, progres, dan prioritas. Navigasi berpindah ke samping pada lebar 720 dp.
