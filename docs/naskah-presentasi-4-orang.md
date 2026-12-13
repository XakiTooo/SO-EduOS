# Naskah Presentasi & Urutan Live Demo EduOS (4 Orang)

**Kelas:** Sistem Operasi IF-H  
**Judul Proyek:** Remastering Linux OS: EduOS — Praktikum C++ Secara Offline & Analisis Penggunaan RAM  
**File Slide:** `d:\EduOS\docs\slides\EduOS-Presentasi.pptx` (8 Slide)

---

## Pembagian Peran (PPT vs Live Demo)

| Urutan | Nama & NIM | Media yang Dipegang | Slide / Bagian |
|--------|------------|---------------------|----------------|
| **1** | **Rio Prasetio** (`123240136`) | **PPT** (Slide 1–4) | Cover, Perkenalan Anggota, Deskripsi Sistem, & Arsitektur 4 Laptop |
| **2** | **Dzaki Ghatfaan Abhipraya** (`123240160`) | **PPT** (Slide 5) | Konfigurasi Inti, Resep Remastering (`Cubic` + `xorriso`), & Persiapan Demo |
| **3** | **Oktavian Prasetya Adi** (`123240135`) | **Laptop Live Demo** | Demo Langsung di EduOS (Xfce, `free -m`, Wi-Fi/Driver, VSCodium C++17, Python 3) |
| **4** | **Marvel Valensiano** (`123240019`) | **PPT** (Slide 6–8) | Kinerja & RAM, Kendala Teratasi, Keterbatasan v1.0, & Penutup |

> **Tips Teknis Sebelum Mulai:**
> Siapkan **2 laptop** di depan jika memungkinkan: **Laptop A** membuka `EduOS-Presentasi.pptx` (untuk Rio, Dzaki, Marvel), dan **Laptop B** sudah dalam keadaan *boot* ke **EduOS Live (Xfce)** lewat Ventoy (untuk langsung didemokan Okta tanpa menunggu waktu boot).

---

## Pembicara 1 — Rio Prasetio (PPT Slide 1, 2, 3, & 4)

### Slide 1 & 2 — Cover & Perkenalan Anggota
> "Selamat pagi/siang Bapak/Ibu dosen dan teman-teman. Kami dari kelompok **Sistem Operasi IF-H**, Tema 3 (*Remastering Linux OS*), akan mempresentasikan proyek **EduOS: Remastering Ubuntu 24.04.4 LTS untuk Praktikum C++ Offline & Analisis RAM**.
>
> Anggota kelompok kami terdiri dari: **Dzaki Ghatfaan Abhipraya** selaku *Leader*, **Oktavian Prasetya Adi**, saya sendiri **Rio Prasetio**, dan **Marvel Valensiano**."

### Slide 3 — Deskripsi Sistem (`Masalah → Proses → Solusi`)
> "Latar belakang kami merancang **EduOS** adalah karena pada praktikum pemrograman dasar, mahasiswa sering terkendala perbedaan OS dan versi compiler antar laptop, ketergantungan koneksi internet saat instalasi, serta risiko mengubah partisi jika harus menginstal Linux baru.
>
> Solusinya, kami melakukan *remastering* Ubuntu 24.04.4 LTS menjadi **EduOS** — sebuah **Live OS offline** berbasis Xfce yang sudah siap pakai berisi VSCodium, compiler `g++` (C++17), dan Python 3, lalu dijalankan via **Ventoy** tanpa menginstal ke SSD internal."

### Slide 4 — Arsitektur Sistem (`1. Build → 2. Ventoy → 3. Uji`)
> "Arsitektur pengerjaan kami dibagi menjadi tiga tahap:
> 1. **Build Workstation**: Menggunakan VM `EduOs_build` untuk meracik sistem dengan Cubic dan `xorriso`, serta VM `EduOS-Test` (4 GB RAM, jaringan dimatikan) untuk uji awal offline.
> 2. **Media Boot Ventoy**: Menggunakan kartu SD *exFAT* di USB *card reader* (dengan *Secure Boot MOK*) yang memuat 2 ISO sekaligus: Ubuntu 24.04.4 asli (`6.199 GB`) sebagai pembanding dan EduOS (`5.264 GB`).
> 3. **Uji 4 Laptop**: Menguji *bootability*, driver (Wi-Fi, touchpad, USB, resolusi), integritas aplikasi, serta benchmark RAM dengan `free -m`."

---

## Pembicara 2 — Dzaki Ghatfaan Abhipraya (PPT Slide 5)

### Slide 5 — Konfigurasi Inti & Resep Remastering
> "Selanjutnya saya jelaskan konfigurasi inti yang kami terapkan di dalam *chroot* sistem EduOS — seluruh langkahnya kami simpan dalam skrip resep agar *build* dapat direplikasi:
>
> 1. **Desktop Ringan (`{01}`)**: Kami mengganti desktop bawaan GNOME + GDM3 menjadi **Xfce 4 + LightDM**, mengatur *autologin* langsung ke sesi live Xfce (`autologin-user=ubuntu`), serta memperbaiki *symlink* `display-manager.service`.
> 2. **Toolchain Offline (`{02}`)**: Memasang **VSCodium** dari repositori resmi, **`g++` (`build-essential`)** untuk standar C++17, **`python3`**, pengelola berkas **Thunar**, dan **`xfce4-terminal`**.
> 3. **Materi & Pintasan `/etc/skel` (`{03}`)**: Menyediakan folder `~/Materi_Praktikum` berbahasa Indonesia (*Hello World*, latihan rata-rata nilai `std::vector`, contoh Python 3) serta folder `~/Proyek_Saya` dengan dua pintasan desktop (**Mulai Praktikum** dan **Proyek Saya**) yang dapat ditulis oleh pengguna biasa.
> 4. **Optimasi & Kompatibilitas (`{04}`)**: Menghapus 3 aplikasi *snap* berat yang tidak dibutuhkan (`firefox`, `thunderbird`, `snap-store`), menonaktifkan layanan `apport`, `whoopsie`, dan `cups-browsed`, serta menambahkan `kernel.apparmor_restrict_unprivileged_userns = 0` di `/etc/sysctl.d/` agar VSCodium berjalan mulus di Ubuntu 24.04.
>
> Sekarang bagian **Live Demo** di EduOS akan dipraktikkan langsung oleh **Okta**."

---

## Pembicara 3 — Oktavian Prasetya Adi (Full Live Demo di Laptop EduOS)

*(Okta mengoperasikan laptop yang sudah boot ke sesi Live EduOS — tampilkan ke proyektor/layar).*

### Langkah 1 — Tunjukkan Desktop Xfce & Pintasan
- Tunjukkan bahwa sistem langsung masuk ke desktop **Xfce** tanpa login manual.
- Klik dua kali pintasan **Mulai Praktikum** (membuka `~/Materi_Praktikum`) dan **Proyek Saya** (membuka `~/Proyek_Saya`).
> *"Ini tampilan desktop Xfce EduOS; kedua pintasan desktop langsung membuka folder materi dan folder kerja mahasiswa."*

### Langkah 2 — Cek RAM Idle (`free -m` & `free -h`)
Buka Terminal (`Applications → Terminal Emulator`), lalu jalankan:
```bash
free -m && free -h
```
*(Opsional: ketik `top` untuk menunjukkan proses aktif, lalu tekan `q` untuk keluar).*
> *"Terlihat di `free -m`, penggunaan memori `used` saat idle berada di angka ... MiB."*

### Langkah 3 — Cek Driver & Periferal (Wi-Fi, Resolusi, USB)
Di Terminal yang sama, jalankan:
```bash
nmcli device status
```
```bash
ping -c 3 8.8.8.8
```
```bash
xrandr | head -n 5
```
> *"Wi-Fi terdeteksi dan terkoneksi normal, resolusi layar sesuai, serta touchpad dan port USB berfungsi."*

### Langkah 4 — Demo Buat Proyek C++17 Offline dari Folder Kosong
Matikan Wi-Fi (atau tunjukkan kondisi offline), lalu buat folder baru kosong dan buka di **VSCodium**:
```bash
mkdir -p ~/Proyek_Saya/demo_cpp && cd ~/Proyek_Saya/demo_cpp
codium .
```
Di VSCodium:
1. Buat file `main.cpp`, ketik program C++17 sederhana (*Hello World*), lalu simpan (**`Ctrl + S`**).
2. Buka terminal terintegrasi VSCodium (**`Ctrl + ` `** atau **Terminal → New Terminal**), lalu kompilasi & jalankan:
   ```bash
   g++ -std=c++17 -Wall -Wextra main.cpp -o program
   ./program
   ```

### Langkah 5 — Demo Latihan `std::vector` & Python 3
Di terminal terintegrasi VSCodium yang sama:
```bash
cd ~/Materi_Praktikum/02-latihan-rata-rata
g++ -std=c++17 -Wall -Wextra main.cpp -o rata_rata && ./rata_rata
```
```bash
python3 ~/Materi_Praktikum/03-python3-contoh/halo.py
```
> *"Semua alur kompilasi C++17 dan eksekusi Python 3 berjalan normal secara offline. Selanjutnya hasil kinerja dan kendala akan disampaikan oleh **Marvel**."*

---

## Pembicara 4 — Marvel Valensiano (PPT Slide 6, 7, & 8)

### Slide 6 — Kinerja & Efisiensi RAM
> "Dari hasil pengujian yang sudah kami lakukan:
> - **Ukuran ISO**: EduOS berukuran **`5.264 GB`**, lebih kecil **~15.1%** dibandingkan Ubuntu 24.04.4 asli (`6.199 GB`), sehingga kedua ISO muat sekaligus di kartu SD Ventoy.
> - **Efisiensi RAM Idle**: Pada pengujian awal di VM `EduOS-Test` (4 GB RAM, offline, tunggu 60 detik), Ubuntu asli memakai **`1527 MiB`**, sedangkan EduOS hanya memakai **`847 MiB`** (v1, hemat **44.5%**) hingga **`945 MiB`** (versi final dengan tema ikon, hemat **38.1%**).
> - *(Tambahkan pembacaan singkat hasil uji fisik di 4 laptop: status boot tanpa kernel panic, Wi-Fi/touchpad/USB/layar, dan hasil `free -m` di laptop pembanding).*"

### Slide 7 — Kendala yang Berhasil Diatasi
> "Selama proses *build* dan uji coba, kami menemukan dan menyelesaikan beberapa kendala teknis:
> 1. **Cubic (`{01}`)**: GUI Cubic gagal di 99.8% sehingga ISO terpotong; kami atasi dengan membungkus langsung `custom-disk` memakai **`xorriso`**.
> 2. **LightDM (`{02}`)**: Sistem sempat berhenti di layar hitam karena `gdm3` menghapus `display-manager.service`; kami perbaiki dengan *symlink* ke `lightdm.service` dan konfigurasi `autologin-user=ubuntu`.
> 3. **VSCodium (`{03}`)**: Sempat terkena *Permission denied* oleh *sandbox* AppArmor Ubuntu 24.04; kami atasi dengan `kernel.apparmor_restrict_unprivileged_userns = 0`.
> 4. **Ventoy & Ikon (`{04}`)**: Memasang `elementary-xfce-icon-theme` untuk ikon desktop serta melakukan *Enroll MOK Key* agar Ventoy lolos *Secure Boot* di laptop uji."

### Slide 8 — Keterbatasan v1.0 & Penutup
> "Secara jujur, ada beberapa keterbatasan pada v1.0 yang akan kami bahas lebih detail di laporan akhir:
> - Dialog *Open Folder* GTK3 di VSCodium kurang intuitif (solusi praktis: buka lewat terminal `codium .` atau *drag-and-drop* dari Thunar).
> - Sesi Live bersifat non-persisten sehingga berkas perlu disalin ke media eksternal sebelum *shutdown*.
> - Saat kondisi offline, layanan `NetworkManager-wait-online` menunggu *timeout* sekitar 30–60 detik saat boot.
>
> Demikian presentasi dan demo dari kelompok kami, terima kasih."
