# DailyPlan

Aplikasi perencanaan harian berbasis blok waktu untuk Android.

## Fitur

- Agenda harian per jam dengan penanda kegiatan berlangsung
- Tambah, ubah, hapus kegiatan
- Pengingat lokal sebelum kegiatan
- Tandai selesai atau lewat dengan alasan
- Rutinitas berulang (harian, hari kerja, mingguan)
- Tampilan mingguan
- Catatan akhir hari dan ringkasan penyelesaian
- Mode gelap
- Tips perencanaan harian: tab Tips menampilkan daftar kartu tips dalam bahasa Indonesia. Saat tab dibuka, 15 item pertama dimuat. Scroll ke bawah untuk memuat 15 item berikutnya. Data tersedia langsung di aplikasi, tanpa koneksi internet.
- Kutipan motivasi: tab Tips juga menampilkan satu kutipan dari API publik eksternal (ZenQuotes) sebagai contoh penggunaan External Public API.

## Teknologi

- Flutter 3.x
- SQLite (sqflite)
- flutter_local_notifications
- Provider
- http

## Menjalankan

```bash
flutter pub get
flutter run
```

## Kontributor

- aripinsuprianto118@gmail.com
- abdullahtsaqifcakrawibowo70@student.cs.unida.gontor.ac.id

## Build APK

```bash
flutter build apk --release
```
