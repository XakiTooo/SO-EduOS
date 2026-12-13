# Catatan Build, Pengujian, & Benchmark RAM — EduOS

## 1. Identitas ISO Sumber & Hasil

| Item | Nilai |
|------|-------|
| Distro Sumber | Ubuntu Desktop 24.04.4 LTS (`amd64`) |
| Nama File ISO Sumber | `ubuntu-24.04.4-desktop-amd64.iso` |
| Ukuran ISO Sumber | `6,655,619,072` bytes (`6.199 GB`) |
| SHA256 ISO Sumber | `3a4c9877b483ab46d7c3fbe165a0db275e1ae3cfe56a5657e5a47c2f99a99d1e` |
| Tool Remastering | Cubic (`ppa:cubic-wizard/release`) |
| Nama File ISO EduOS Final | `eduos-1.0-amd64.iso` (v1) |
| Ukuran ISO EduOS Final | `5,652,377,600` bytes (`5.264 GB`) |
| SHA256 ISO EduOS Final | `4dc39d9f8b0302c701a92b5a4c237ed29fa75308ca9b8db00350d9f41785bfc4` |

---

## 2. Daftar Perangkat (4 Laptop Kelompok)

*Catatan: Karena kelompok berjumlah 4 laptop total, status Laptop 1 (Build Workstation) sebagai perangkat uji ke-4 perlu dikonfirmasi ke dosen.*

| No | Peran | Pemilik | Merek & Model | CPU | RAM | GPU / Wi-Fi | Media Boot |
|----|-------|---------|---------------|-----|-----|-------------|------------|
| 1 | Build Workstation (+ Uji*) | Dzaki | ASUS TUF Gaming F15 FX506LH | Intel Core i5-10300H | 16 GB | GTX 1650 | USB Reader (Ventoy) |
| 2 | Target Uji 1 (Benchmark RAM Utama) | Oktav | Lenovo LOQ 15IAX9 (83GS) | Intel Core i5-12450HX | 20 GB | RTX 3050 6GB / Intel Wi-Fi 6 AX203 | USB Reader (Ventoy) |
| 3 | Target Uji 2 | Marvel | Lenovo IdeaPad Slim 3 14IAH8 | Intel Core i5-12450H | 16 GB | Intel UHD Graphics | USB Reader (Ventoy) |
| 4 | Target Uji 3 | Rio | Acer Aspire A314-23M | AMD Ryzen 5 7520U | 8 GB | AMD Radeon 610M | USB Reader (Ventoy) |

---

## 3. Hasil Uji Fungsional di VM (`EduOS-Test`, Jaringan Dimatikan)

- [x] Sesi default langsung masuk ke **Xfce** (bukan GNOME).
- [x] Pintasan **Mulai Praktikum** membuka `~/Materi_Praktikum`.
- [x] Pintasan **Proyek Saya** membuka `~/Proyek_Saya` dan bisa ditulis oleh user biasa.
- [x] Uji C++17 dari folder kosong (`g++ -std=c++17 -Wall -Wextra main.cpp -o program && ./program`) berhasil.
- [x] Uji latihan bawaan rata-rata nilai (`std::vector`) berhasil.
- [x] Uji program Python 3 (`python3 halo.py`) berhasil.
- [ ] Uji penyimpanan antar-sesi menggunakan disk virtual data `EduOS-Test-Data.vdi` berhasil.

### Benchmark Awal di VM (Terpisah dari Uji Fisik)
| ISO | Boot 1 `used` (MiB) | Boot 2 `used` (MiB) | Boot 3 `used` (MiB) | Median (MiB) |
|-----|---------------------|---------------------|---------------------|--------------|
| Ubuntu 24.04.4 Asli | `1527` (`1.5 GiB`) | ... | ... | ... |
| EduOS v1 | `847` (`847Mi`) | ... | ... | ... |
| EduOS Final (polesan ikon & VSCodium) | `945` (`945Mi`) | ... | ... | ... |

---

## 4. Hasil Uji Fisik 4 Aspek (Sesuai Panduan Hal. 4–5)

### A. Bootability, Driver & Peripherals, dan Integritas Paket
| Laptop | Boot Tanpa Kernel Panic | Wi-Fi | Touchpad | Port USB | Resolusi Layar | Integritas Aplikasi (VSCodium, g++, Python 3) | Catatan |
|--------|-------------------------|-------|----------|----------|----------------|-------------------------------------------------|---------|
| Laptop 1* | ... | ... | ... | ... | ... | ... | ... |
| Laptop 2 | ... | ... | ... | ... | ... | ... | ... |
| Laptop 3 | ... | ... | ... | ... | ... | ... | ... |
| Laptop 4 | ... | ... | ... | ... | ... | ... | ... |

### B. Benchmark RAM Idle Fisik (Laptop Teman — `free -m`, Tunggu 60 Detik Setelah Desktop Siap)
| ISO | Boot 1 `used` (MiB) | Boot 2 `used` (MiB) | Boot 3 `used` (MiB) | Median (MiB) | Selisih vs Ubuntu (MiB) | Penurunan (%) |
|-----|---------------------|---------------------|---------------------|--------------|-------------------------|---------------|
| Ubuntu 24.04.4 Asli | ... | ... | ... | ... | - | - |
| EduOS Final | ... | ... | ... | ... | ... | ... |
