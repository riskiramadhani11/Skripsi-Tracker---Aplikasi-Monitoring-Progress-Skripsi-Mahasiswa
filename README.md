# Skripsi Tracker

Aplikasi Flutter Android sederhana untuk monitoring progress skripsi mahasiswa.

## Fitur

- Splash screen
- Dashboard
- Tambah progress skripsi
- Riwayat progress
- Edit progress
- Hapus progress
- Halaman tentang

## Teknologi

- Flutter
- Material Design 3
- SQLite via `sqflite`

## Struktur Folder

```text
lib/
  main.dart
  src/
    app.dart
    data/
      progress_database.dart
      progress_item.dart
    screens/
      about_screen.dart
      dashboard_screen.dart
      history_screen.dart
      home_screen.dart
      progress_form_screen.dart
      splash_screen.dart
```

## Database

Tabel `progress`:

```sql
CREATE TABLE progress (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  judul TEXT,
  bab TEXT,
  tanggal TEXT,
  status TEXT,
  catatan TEXT
);
```

## Menjalankan Aplikasi

```bash
flutter pub get
flutter run
flutter build apk --release
```
"# Skripsi-Tracker---Aplikasi-Monitoring-Progress-Skripsi-Mahasiswa" 
