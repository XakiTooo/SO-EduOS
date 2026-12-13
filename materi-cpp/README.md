# Panduan Praktikum C++17 & Python 3 — EduOS (Offline)

Selamat datang di **EduOS**! Lingkungan ini sudah dilengkapi **VSCodium**, compiler **`g++` (C++17)**, dan **`python3`** sehingga Anda dapat belajar pemrograman tanpa koneksi internet atau akun tambahan.

> **Penting (Mode Live):**
> Semua file yang Anda buat di sesi Live berada di memori sementara. **Salin folder proyek Anda ke flashdisk, kartu SD, atau disk data eksternal sebelum mematikan (shutdown) komputer** agar pekerjaan Anda tidak hilang.

---

## 1. Membuat Proyek Baru dari Folder Kosong

1. Buka pintasan **Proyek Saya** di Desktop (atau buat folder baru di `~/Proyek_Saya`).
2. Buat folder baru untuk proyek Anda, misalnya `latihan1`.
3. Buka **VSCodium**, lalu pilih **File → Open Folder...** dan pilih folder `latihan1`.
4. Buat file baru bernama `main.cpp`.
5. Buka terminal terintegrasi di VSCodium dengan menekan **`Ctrl + ` `** (atau menu **Terminal → New Terminal**).
6. Kompilasi dan jalankan program C++17 Anda dengan perintah:
   ```bash
   g++ -std=c++17 -Wall -Wextra main.cpp -o program
   ./program
   ```

---

## 2. Daftar Materi Bawaan

1. **`01-hello-world/`** — Program C++17 pertama untuk memastikan compiler bekerja.
2. **`02-latihan-rata-rata/`** — Latihan menghitung rata-rata nilai menggunakan input, perulangan, dan `std::vector` (disertai kode awal dan contoh keluaran).
3. **`03-python3-contoh/`** — Contoh program sederhana menggunakan `python3`.
