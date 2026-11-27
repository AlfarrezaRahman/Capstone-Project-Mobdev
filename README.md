# Mood Tracker App — Capstone Project MobDev RISTEK 2026

Aplikasi mobile **Mood Tracker** berbasis Flutter untuk mencatat perasaan harian, memantau konsistensi (*streak*), serta melihat tren emosi mingguan. Dibuat sebagai proyek akhir **Open Class Mobile Development RISTEK Fasilkom UI 2026**.

## Fitur Utama

- **Onboarding (3 Slide):** Pengenalan aplikasi dengan ilustrasi karakter mood (`CustomPainter`) dan penyimpanan status kunjungan pertama.
- **Catatan Mood Harian (CRUD):**
  - **Create:** Tambah mood baru dengan pilihan tanggal, 6 kategori emosi (*Senang, Sedih, Marah, Tenang, Cemas, Bersemangat*), dan catatan opsional.
  - **Read:** Daftar riwayat mood yang dikelompokkan otomatis berdasarkan hari (*Hari ini*, *Kemarin*, dan tanggal sebelumnya) beserta penghitung *streak* harian.
  - **Update:** Edit catatan mood yang sudah tersimpan.
  - **Delete:** Hapus catatan mood dengan dialog konfirmasi.
- **Penyimpanan Lokal:** Data tersimpan secara persisten di perangkat menggunakan `shared_preferences`.
- **Statistik & Grafik Mingguan (`fl_chart`):** Visualisasi tren skor mood 7 hari terakhir, total catatan mingguan, mood dominan, dan distribusi tiap perasaan.

## Struktur Proyek

```text
lib/
├── models/
│   └── mood_entry.dart            # Model data MoodEntry & enum MoodType
├── screens/
│   ├── onboarding_screen.dart     # Halaman onboarding 3 slide
│   ├── home_screen.dart           # Halaman utama, streak, & riwayat mood
│   ├── add_edit_mood_screen.dart  # Form tambah dan edit mood
│   └── weekly_chart_screen.dart   # Grafik mood mingguan (fl_chart)
├── services/
│   └── mood_storage_service.dart  # Layanan CRUD penyimpanan lokal
├── widgets/
│   └── mood_style.dart            # Konfigurasi warna dan ikon tiap mood
└── main.dart                      # Entry point aplikasi
```

## Cara Menjalankan Aplikasi

1. Pastikan Flutter SDK sudah terpasang di perangkat.
2. Clone repositori ini:
   ```bash
   git clone [https://github.com/AlfarrezaRahman/Capstone-Project-Mobdev.git](https://github.com/AlfarrezaRahman/Capstone-Project-Mobdev.git)
   cd Capstone-Project-Mobdev
   ```
3. Unduh seluruh dependensi:
   ```bash
   flutter pub get
   ```
4. Jalankan aplikasi:
   ```bash
   flutter run
   ```

## Tech Stack

- **Framework:** Flutter & Dart
- **Local Storage:** `shared_preferences`
- **Data Visualization:** `fl_chart`
