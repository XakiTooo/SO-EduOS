# EduOS — Remastering Ubuntu 24.04 LTS untuk Praktikum C++ Offline

Proyek Tugas Besar Sistem Operasi (Tema 3: Remastering Linux OS).

## Struktur Folder (`d:\EduOS`)
- `materi-cpp/` — Panduan praktikum C++17 berbahasa Indonesia, contoh *Hello World*, latihan rata-rata nilai (`std::vector`), dan contoh Python 3.
- `scripts/01-setup-build-host.sh` — Skrip instalasi `virtualbox-guest-utils` dan `cubic` di VM `EduOs_build`.
- `scripts/02-chroot-remaster.sh` — Resep remastering yang dijalankan di dalam terminal *chroot* Cubic (Xfce default, VSCodium, `g++`, `python3`, materi offline, pintasan desktop).
- `docs/catatan-build-dan-pengujian.md` — Log versi ISO, checksum, hasil uji VM & fisik, serta tabel benchmark RAM.

## Ringkasan Cara Pakai di `EduOs_build`
1. Buka terminal di Ubuntu VM `EduOs_build` dan pastikan Shared Folder terpasang (atau jalankan skrip dari `/media/sf_eduos/scripts/01-setup-build-host.sh`).
2. Logout/reboot VM sekali agar izin `vboxsf` aktif.
3. Buka **Cubic**, arahkan ISO sumber ke `/media/sf_iso_source/ubuntu-24.04.4-desktop-amd64.iso`.
4. Di tahap **Terminal Chroot** Cubic, salin `materi-cpp` ke `/tmp/eduos-materi` dan jalankan `02-chroot-remaster.sh`.
5. Ekspor ISO final ke `/media/sf_iso_out` (`E:\EduOS-ISO`), lalu uji di VM `EduOS-Test`.
