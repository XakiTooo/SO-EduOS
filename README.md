# EduOS — Remastering Ubuntu 24.04.4 LTS untuk Praktikum C++ Offline

**Tugas Besar Mata Kuliah Sistem Operasi — Kelas IF-H**  
**Tema 3:** Remastering Linux OS (*Custom Distro & Portability*)

## Anggota Kelompok
1. **Dzaki Ghatfaan Abhipraya** (`123240160`) — *Leader* (Build & Cubic)
2. **Oktavian Prasetya Adi** (`123240135`) — Konfigurasi & Live Demo
3. **Rio Prasetio** (`123240136`) — Deskripsi Sistem & Uji Perangkat
4. **Marvel Valensiano** (`123240019`) — Benchmark RAM & Evaluasi

---

## Ringkasan Sistem & Hasil
- **Distro Basis:** Ubuntu Desktop 24.04.4 LTS (`amd64`)
- **Desktop & Display Manager:** Xfce 4 + LightDM (*autologin* sesi live)
- **Toolchain Offline:** VSCodium, `g++` (C++17), `python3`, Thunar, `xfce4-terminal`
- **Ukuran ISO Final (`eduos-1.0-amd64.iso`):** `5.264 GB` (turun ~15.1% dari ISO sumber `6.199 GB`)
- **Unduh ISO EduOS Final (Google Drive):** [eduos-1.0-amd64.iso](https://drive.google.com/file/d/12plqHgDF3BhA2OED_XN1X9C672yP4Q-2/view?usp=sharing)
- **SHA256 ISO Final:** `4dc39d9f8b0302c701a92b5a4c237ed29fa75308ca9b8db00350d9f41785bfc4`
- **Efisiensi RAM Idle:**
  - VM (`EduOS-Test`, 4 GB RAM): `1527 MiB` → `847 MiB` (v1, **-44.5%**) / `945 MiB` (Final, **-38.1%**)
  - Fisik (**Acer Aspire A314-35**, Celeron N5100, 4 GB RAM): `1553 MiB` → `1148 MiB` (**-26.1%**)

---

## Struktur Repositori
- `scripts/` — Skrip resep *remastering* (*reproducible*):
  - `01-setup-build-host.sh` — Setup `virtualbox-guest-utils` dan Cubic pada VM build.
  - `02-chroot-remaster.sh` — Resep utama di *chroot* Cubic (Xfce, LightDM, VSCodium, `g++`, `python3`, `userns=0`, `/etc/skel`).
  - `03-build-iso-xorriso.sh` — Pengemasan ISO *hybrid* langsung menggunakan `xorriso`.
  - `04-fix-lightdm-and-iso.sh` — Perbaikan *symlink* `display-manager.service` & *autologin* LightDM.
  - `05-polish-vscodium-icons.sh` — Perbaikan *sandbox* VSCodium & tema ikon `elementary-xfce-icon-theme`.
  - `check-live.sh` — Pengecekan konfigurasi *live session*.
- `materi-cpp/` — Materi praktikum C++17 berbahasa Indonesia (*Hello World*, latihan rata-rata nilai `std::vector`, dan contoh Python 3).

## Cara Replikasi Build
1. Pasang Ubuntu 24.04.4 LTS pada VM build dan jalankan `scripts/01-setup-build-host.sh`.
2. Buka **Cubic**, pilih ISO sumber `ubuntu-24.04.4-desktop-amd64.iso`, lalu hapus 3 paket *snap* (`firefox`, `thunderbird`, `snap-store`).
3. Pada tahap **Terminal Chroot** Cubic, salin `materi-cpp/` ke `/tmp/eduos-materi` dan jalankan `scripts/02-chroot-remaster.sh`.
4. Ekspor ISO dengan `zstd` (atau jalankan `scripts/03-build-iso-xorriso.sh` pada folder proyek Cubic).
