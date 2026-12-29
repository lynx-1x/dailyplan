# DailyPlan

Aplikasi perencanaan harian berbasis blok waktu untuk Android  .

## Fitur

- Agenda harian per jam dengan penanda kegiatan berlangsung
- Tambah, ubah, hapus kegiatan
- Pengingat lokal sebelum kegiatan
- Tandai selesai atau lewat dengan alasan
- Rutinitas berulang (harian, hari kerja, mingguan)
- Tampilan mingguan
- Catatan akhir hari dan ringkasan penyelesaian
- Mode gelap
- Tips dari API publik: tab Tips menampilkan daftar kartu dari internet (JSONPlaceholder). Saat tab dibuka, 15 item pertama dimuat. Scroll ke bawah untuk memuat 15 item berikutnya. Data yang sudah dimuat disimpan di HP, jadi tidak perlu internet lagi untuk item yang sama. Ini data contoh, bukan tips rencana harian asli.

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

## Build APK

```bash
flutter build apk --release
```
