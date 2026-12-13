# LAPORAN AKHIR TUGAS BESAR SISTEM OPERASI

**Judul Proyek:** Remastering Ubuntu Menjadi EduOS untuk Praktikum C++ Secara Offline dan Analisis Penggunaan RAM  
**Kelas:** Sistem Operasi IF-H  
**Tema:** Tema 3 — Remastering Linux OS (*Custom Distro & Portability*)  
**Nama Proyek:** EduOS (v1.0)

---

## I. PENDAHULUAN

### 1.1 Latar Belakang & Urgensi
Pelaksanaan praktikum pemrograman dasar (khususnya C++ dan Python) di lingkungan mahasiswa sering menghadapi kendala kesiapan perangkat keras dan perangkat lunak. Mahasiswa memiliki laptop dengan sistem operasi, versi compiler, dan konfigurasi yang beragam. Proses instalasi editor kode serta compiler kerap membutuhkan koneksi internet yang stabil, memakan waktu, dan berisiko mengganggu sistem operasi utama apabila mahasiswa harus menginstal Linux secara permanen atau mengubah partisi penyimpanan internal.

Melalui pendekatan **Remastering Linux OS** pada Tema 3, kelompok kami merancang **EduOS**, yaitu distribusi Linux *Live* kustom berbasis **Ubuntu Desktop 24.04.4 LTS (`amd64`)** yang dioptimalkan untuk kegiatan praktikum **C++17** dan **Python 3** secara **offline**. Pengguna cukup melakukan *boot* dari media eksternal (kartu SD + *card reader* berbasis **Ventoy**) dalam mode *Try/Live* tanpa menginstal sistem ke SSD internal, tanpa login akun, dan tanpa koneksi internet.

Relevansi proyek ini terhadap konsep inti mata kuliah Sistem Operasi meliputi:
1. **Manajemen Memori (*Memory Management*):** Mengganti lingkungan desktop bawaan Ubuntu yang berat (**GNOME + GDM3**) dengan **Xfce 4 + LightDM**, menghapus paket *snap* non-esensial, dan menonaktifkan layanan latar belakang untuk menurunkan konsumsi RAM *idle*.
2. **Manajemen Proses & Layanan (*Process & Service Management*):** Mengonfigurasi unit `systemd` (`display-manager.service`), menonaktifkan `gdm3.service`, mengatur *autologin* sesi grafis via LightDM, serta menonaktifkan layanan pelaporan *crash* (`apport`, `whoopsie`) dan penemuan printer (`cups-browsed`).
3. **Sistem Berkas (*Filesystem*):** Memanfaatkan sistem berkas terkompresi **SquashFS** (`zstd`), lapisan *OverlayFS* di RAM untuk sesi Live, serta direktori templat `/etc/skel` untuk menyediakan folder materi dan folder proyek yang dapat ditulis oleh pengguna biasa.
4. **Antarmuka Perangkat Keras & Portabilitas (*Device Drivers & Portability*):** Mengemas sistem menjadi citra ISO *hybrid* (BIOS/MBR dan UEFI/GPT) serta menguji deteksi perangkat keras (Wi-Fi, *touchpad*, port USB, dan resolusi layar) di empat laptop dengan spesifikasi berbeda.

### 1.2 Rumusan Masalah
1. Bagaimana merancang dan membangun citra ISO Linux kustom (**EduOS**) berbasis Ubuntu Desktop 24.04.4 LTS yang siap digunakan untuk praktikum C++17 dan Python 3 secara **offline**?
2. Bagaimana mengonfigurasi lingkungan desktop **Xfce**, *display manager* **LightDM**, editor **VSCodium**, compiler **`g++`**, materi praktikum, dan pintasan desktop agar langsung siap pakai oleh pengguna biasa pada sesi Live?
3. Seberapa besar penghematan penggunaan RAM *idle* dan ukuran citra ISO pada **EduOS** dibandingkan dengan **Ubuntu Desktop 24.04.4 LTS asli**?
4. Bagaimana tingkat portabilitas, kompatibilitas driver/periferal, serta kendala teknis yang berhasil diselesaikan maupun yang masih tersisa pada pengujian di 4 laptop?

### 1.3 Tujuan Proyek
1. Menghasilkan file ISO **EduOS** (`eduos-1.0-amd64.iso`) yang dapat di-*boot* dalam mode Live melalui Ventoy.
2. Menyusun resep *remastering* berbasis skrip yang terdokumentasi dan dapat direplikasi (*reproducible*).
3. Menyediakan materi praktikum C++17 berbahasa Indonesia (*Hello World*, latihan `std::vector`, serta alur membuat proyek baru dari folder kosong) beserta Python 3 sebagai bahasa tambahan.
4. Mengevaluasi *bootability*, deteksi perangkat keras pada 4 laptop berbeda, integritas paket praktikum, dan efisiensi penggunaan RAM *idle*.

---

## II. ARSITEKTUR & DESAIN SISTEM

### 2.1 Pembagian Peran Laptop

> **Catatan Konfigurasi Kelompok:** Kelompok beranggotakan 4 mahasiswa dengan 4 unit laptop total. Karena panduan menyebut 1 laptop *build* dan 3–4 laptop target uji, Laptop 1 berperan sebagai *Build Workstation* sekaligus perangkat uji ke-4 (dengan catatan status tersebut dikonfirmasi ke dosen).

| No | Peran | Pemilik | Merek & Model | CPU | RAM | GPU / Wi-Fi | Media Boot |
|----|-------|---------|---------------|-----|-----|-------------|------------|
| 1 | Build Workstation (+ Uji*) | Dzaki Ghatfaan Abhipraya | ASUS TUF Gaming F15 FX506LH | Intel Core i5-10300H (4C/8T) | 16 GB (15.84 GB) | NVIDIA GTX 1650 | USB Card Reader (Ventoy) |
| 2 | Target Uji 1 | Oktavian Prasetya Adi | Lenovo LOQ 15IAX9 (83GS) | Intel Core i5-12450HX | 20 GB | NVIDIA RTX 3050 6GB / Intel Wi-Fi 6 AX203 | USB Card Reader (Ventoy) |
| 3 | Target Uji 2 | Marvel Valensiano | Lenovo IdeaPad Slim 3 14IAH8 | Intel Core i5-12450H | 16 GB | Intel UHD Graphics | USB Card Reader (Ventoy) |
| 4 | Target Uji 3 | Rio Prasetio | Acer Aspire A314-23M | AMD Ryzen 5 7520U | 8 GB | AMD Radeon 610M | USB Card Reader (Ventoy) |
| 5 | Target Uji 4 *(Benchmark RAM Utama)* | Oktavian Prasetya Adi | Acer Aspire A314-35 | Intel Celeron N5100 @ 1.10 GHz | 4 GB (`3.81 GB` / `3719 MiB`) | Intel UHD Graphics | USB Card Reader (Ventoy) |

### 2.2 Topologi Jaringan & Sistem

Sistem dirancang dalam dua fase topologi:
1. **Topologi Lingkungan Build & Verifikasi Virtual (VirtualBox):**
   - Laptop Build (Windows 11) menjalankan VirtualBox dengan dua VM: **`EduOs_build`** (6144 MB RAM, 4 vCPU, jaringan **NAT** untuk mengunduh paket dan *port-forwarding* `127.0.0.1:8888 -> guest:8000` untuk transfer ISO hasil ke host) dan **`EduOS-Test`** (4096 MB RAM, 2 vCPU, jaringan **dimatikan** / `cableconnected off` untuk verifikasi praktikum offline dan benchmark RAM awal).
2. **Topologi Pengujian Fisik (Ventoy Live Boot + Wi-Fi Lokal):**
   - Kedua ISO (**Ubuntu 24.04.4 Asli** `6.199 GB` dan **EduOS Final** `5.264 GB`) disimpan sekaligus dalam kartu SD berformat `exFAT` menggunakan **Ventoy** pada USB *card reader*.
   - Keempat laptop uji di-*boot* dalam mode *Try/Live* secara bergantian. Untuk pengujian driver jaringan, laptop dihubungkan ke hotspot HP / Wi-Fi lokal (DHCP), sedangkan untuk pengujian praktikum C++17 jaringan dimatikan (*offline*).

```mermaid
flowchart TB
    subgraph BuildEnv["Lingkungan Build (Laptop 1 - Windows 11 + VirtualBox)"]
        Host["Host Windows 11\n(d:\\EduOS & E:\\EduOS-ISO)"]
        VMBuild["VM EduOs_build (Ubuntu 24.04.4)\n6 GB RAM | 4 vCPU | NAT + Port Forward 8888->8000\nCubic + chroot + mksquashfs + xorriso"]
        VMTest["VM EduOS-Test\n4 GB RAM | 2 vCPU | Offline (Cable Off)\nDisk Data 4 GB"]
        Host <-->|"Shared Folder & HTTP 8888"| VMBuild
        Host -->|"Mount ISO"| VMTest
    end

    subgraph Media["Media Boot Eksternal"]
        Ventoy["Kartu SD + USB Card Reader (Ventoy exFAT)\n• ubuntu-24.04.4-desktop-amd64.iso (6.199 GB)\n• eduos-1.0-amd64.iso (5.264 GB)"]
    end

    subgraph PhysicalTest["Pengujian Fisik 4 Laptop (Mode Try/Live)"]
        L1["Laptop 1 (ASUS TUF F15)"]
        L2["Laptop 2 (Benchmark RAM Utama)"]
        L3["Laptop 3 (Lenovo LOQ / dll.)"]
        L4["Laptop 4 (Acer / dll.)"]
        WiFi["Hotspot / Wi-Fi Lokal\n(Aktif saat uji driver Wi-Fi;\nMati saat uji praktikum offline)"]
    end

    Host -->|"Salin Kedua ISO"| Ventoy
    Ventoy -->|"Boot Live"| L1 & L2 & L3 & L4
    L1 & L2 & L3 & L4 -.->|"DHCP Wi-Fi"| WiFi
```

### 2.3 Tools & Teknologi yang Digunakan

| Komponen | Nama / Versi | Fungsi |
|----------|--------------|--------|
| **Distro Basis** | Ubuntu Desktop 24.04.4 LTS (`amd64`) | Sistem operasi sumber sebelum *remastering* dan pembanding benchmark |
| **Hypervisor** | Oracle VirtualBox (Windows Host) | Menjalankan VM `EduOs_build` dan `EduOS-Test` |
| **Tool Remastering** | Cubic (`2026.09.110-release~ubuntu24.04.1`) | Ekstraksi ISO, manajemen *chroot*, penghapusan snap, dan persiapan kernel |
| **Pengemasan ISO & SquashFS** | `xorriso`, `mksquashfs` (kompresi `zstd`) | Mengompresi *root filesystem* dan membangun ISO *hybrid* BIOS/UEFI |
| **Desktop & Display Manager** | Xfce 4 + LightDM (`lightdm-gtk-greeter`) | Lingkungan desktop ringan dan *autologin* sesi live |
| **Tema Ikon** | `elementary-xfce-icon-theme` | Menyediakan ikon desktop dan panel Xfce yang lengkap |
| **Editor Kode** | VSCodium (repo `paulcarroty`) | Editor kode *open-source* bebas telemetri dengan terminal terintegrasi |
| **Compiler & Runtime** | `g++` (`build-essential`, C++17), `python3` | Kompilasi program C++17 dan eksekusi skrip Python 3 offline |
| **Pengelola Berkas & Terminal** | Thunar, `xfce4-terminal` | Navigasi folder proyek dan eksekusi perintah shell |
| **Media Multi-Boot** | Ventoy (partisi `exFAT`, Secure Boot MOK) | Memuat ISO Ubuntu asli dan EduOS sekaligus pada kartu SD |

---

## III. LANGKAH IMPLEMENTASI & KONFIGURASI

### 3.1 Tahap Persiapan & Instalasi

1. **Penyiapan Ruang Kerja & Verifikasi ISO Sumber:**
   - Seluruh skrip resep dan materi praktikum disimpan di `d:\EduOS`, folder VM di `E:\EduOS-VM`, dan repositori ISO di `E:\EduOS-ISO`.
   - ISO sumber **Ubuntu Desktop 24.04.4 LTS (`ubuntu-24.04.4-desktop-amd64.iso`)** diverifikasi ukuran dan *checksum*-nya:
     - Ukuran: `6,655,619,072` bytes (`6.199 GB`)
     - SHA256: `3a4c9877b483ab46d7c3fbe165a0db275e1ae3cfe56a5657e5a47c2f99a99d1e`
2. **Pembuatan VM Build (`EduOs_build`) & VM Uji (`EduOS-Test`):**
   - `EduOs_build`: RAM `6144 MB`, `4` vCPU, VRAM `128 MB` (`VMSVGA`), disk dinamis `50 GB`, jaringan `NAT`, dan Ubuntu 24.04.4 LTS terinstal penuh.
   - `EduOS-Test`: RAM `4096 MB`, `2` vCPU, VRAM `128 MB` (`VMSVGA`), disk data virtual `4 GB` (`EduOS-Test-Data.vdi`), SATA `portcount=2`, jaringan dimatikan (`cableconnected1 off`).
3. **Instalasi Cubic pada `EduOs_build` (`d:\EduOS\scripts\01-setup-build-host.sh`):**
   ```bash
   sudo apt-get update
   sudo apt-get install -y software-properties-common virtualbox-guest-utils
   sudo usermod -aG vboxsf "$USER"
   sudo add-apt-repository -y ppa:cubic-wizard/release
   sudo apt-get update
   sudo apt-get install -y cubic
   mkdir -p "$HOME/eduos-cubic"
   ```
4. **Penghapusan Paket Snap di Wizard Cubic:**
   - Pada tahap *Select Snap Packages to Remove*, dihapus 3 paket snap pengguna yang tidak dipakai saat praktikum offline: **`firefox`**, **`thunderbird`**, dan **`snap-store`**.
   - Paket inti (`bare`, `core22`, `snapd`, `gnome-42-2204`, `gtk-common-themes`, `snapd-desktop-integration`, `firmware-updater`, `ubuntu-desktop-bootstrap`) dipertahankan agar mekanisme *live boot* tetap stabil.

### 3.2 Konfigurasi Inti (*Core Configuration*)

Seluruh konfigurasi inti dijalankan di dalam lingkungan *chroot* (`custom-root`) dan dikemas ulang secara *reproducible* melalui skrip berikut:

#### A. Instalasi Xfce, LightDM, VSCodium, Toolchain C++17, Python 3, & Materi (`02-chroot-remaster.sh`)

1. **Pemasangan Desktop Xfce & Pengaturan LightDM:**
   ```bash
   apt-get install -y --no-install-recommends \
       xfce4 xfce4-terminal xfce4-whiskermenu-plugin \
       thunar thunar-archive-plugin lightdm lightdm-gtk-greeter \
       dbus-x11 network-manager-gnome policykit-1-gnome \
       gvfs gvfs-backends mousepad xdg-utils

   echo "/usr/sbin/lightdm" > /etc/X11/default-display-manager
   mkdir -p /etc/lightdm/lightdm.conf.d
   cat <<'EOF' > /etc/lightdm/lightdm.conf.d/50-eduos-xfce.conf
   [Seat:*]
   autologin-user=ubuntu
   autologin-user-timeout=0
   user-session=xfce
   autologin-session=xfce
   EOF

   systemctl disable gdm.service 2>/dev/null || true
   systemctl disable gdm3.service 2>/dev/null || true
   ln -sf /usr/lib/systemd/system/lightdm.service /etc/systemd/system/display-manager.service
   systemctl enable lightdm.service 2>/dev/null || true
   ```

2. **Pemasangan Toolchain C++17, Python 3, & VSCodium:**
   ```bash
   apt-get install -y g++ build-essential python3 python3-pip wget curl gpg ca-certificates nano

   wget -qO - https://gitlab.com/paulcarroty/vscodium-deb-rpm-repo/raw/master/pub.gpg \
       | gpg --dearmor -o /usr/share/keyrings/vscodium-archive-keyring.gpg
   echo 'deb [arch=amd64 signed-by=/usr/share/keyrings/vscodium-archive-keyring.gpg] https://download.vscodium.com/debs vscodium main' \
       > /etc/apt/sources.list.d/vscodium.list
   apt-get update && apt-get install -y codium
   ```

3. **Konfigurasi Sandbox VSCodium (`99-eduos-userns.conf`) & Tema Ikon (`05-polish-vscodium-icons.sh`):**
   ```ini
   # /etc/sysctl.d/99-eduos-userns.conf
   kernel.apparmor_restrict_unprivileged_userns = 0
   ```
   Ditambah pemasangan `elementary-xfce-icon-theme` di *chroot* agar seluruh ikon desktop dan panel Xfce tampil rapi.

4. **Penyiapan Direktori Templat `/etc/skel` & Pintasan Desktop:**
   - Folder `/etc/skel/Materi_Praktikum/` diisi panduan berbahasa Indonesia (`README.md`), `01-hello-world/main.cpp`, `02-latihan-rata-rata/` (program rata-rata nilai menggunakan input, perulangan, dan `std::vector<double>` beserta contoh keluaran), dan `03-python3-contoh/halo.py`.
   - Folder `/etc/skel/Proyek_Saya/` diberi izin `chmod 755` agar pengguna biasa pada sesi Live dapat langsung membuat folder baru dan menyimpan kode sumber.
   - Dua pintasan `.desktop` dibuat pada `/etc/skel/Desktop/` (`Mulai_Praktikum.desktop` dan `Proyek_Saya.desktop`) beserta *autostart* `gio set ... metadata::trusted true` agar langsung dipercaya oleh Xfce.

5. **Penonaktifan Layanan Non-Esensial & Pembersihan Cache:**
   ```bash
   systemctl disable apport.service 2>/dev/null || true
   systemctl disable whoopsie.service 2>/dev/null || true
   systemctl disable cups-browsed.service 2>/dev/null || true
   apt-get autoremove -y && apt-get clean
   rm -rf /var/lib/apt/lists/*
   ```

#### B. Kompresi Ulang SquashFS & Pengemasan ISO (`03-build-iso-xorriso.sh` & `04-fix-lightdm-and-iso.sh`)

```bash
mksquashfs "$ROOT" "$DISK/casper/minimal.squashfs" -comp zstd -noappend
printf '%s' "$(du -sx --block-size=1 "$ROOT" | cut -f1)" > "$DISK/casper/minimal.size"
(cd "$DISK" && rm -f md5sum.txt && find . -type f -print0 | xargs -0 md5sum | grep -v './md5sum.txt' > md5sum.txt)

xorriso -as mkisofs \
  -r -V "EDUOS_1_0" \
  -o "$OUT_ISO" \
  --grub2-mbr "$PROJECT_DIR/partition-1.img" \
  -partition_offset 16 \
  --mbr-force-bootable \
  -append_partition 2 28732ac11ff8d211ba4b00a0c93ec93b "$PROJECT_DIR/partition-2.img" \
  -appended_part_as_gpt \
  -iso_mbr_part_type a2a0d0ebe5b9334487c068b6b72699c7 \
  -c '/boot.catalog' \
  -b '/boot/grub/i386-pc/eltorito.img' \
  -no-emul-boot -boot-load-size 4 -boot-info-table --grub2-boot-info \
  -eltorito-alt-boot \
  -e '--interval:appended_partition_2:::' \
  -no-emul-boot \
  "$PROJECT_DIR/custom-disk"
```

### 3.3 Penanganan Kendala Awal (*Troubleshooting*)

| No | Kendala yang Ditemukan | Akar Masalah | Solusi yang Diterapkan |
|----|------------------------|--------------|------------------------|
| 1 | GUI Cubic gagal di **99.8%** (*Unable to create the customized disk image*) | Proses pembungkusan akhir di GUI Cubic berhenti sehingga ISO terpotong (~278 MB) dan macet saat *loading essential drivers* | Membungkus langsung `custom-disk` memakai `xorriso` lewat skrip `03-build-iso-xorriso.sh` hingga selesai 100% (`2,755,721` sektor) |
| 2 | Sistem *boot* hingga `graphical.target`, tetapi layar tetap hitam tanpa GUI | `systemctl disable gdm3` menghapus *symlink* `display-manager.service` dan konfigurasi LightDM belum memiliki `autologin-user=ubuntu` | Membuat *symlink* `display-manager.service -> lightdm.service`, menambahkan `autologin-user=ubuntu`, lalu mengemas ulang via `04-fix-lightdm-and-iso.sh` |
| 3 | VSCodium gagal dibuka (`Permission denied` pada *sandbox*) | Kebijakan AppArmor Ubuntu 24.04 (`apparmor_restrict_unprivileged_userns=1`) memblokir *user namespace* Electron | Menambahkan `/etc/sysctl.d/99-eduos-userns.conf` (`kernel.apparmor_restrict_unprivileged_userns = 0`) |
| 4 | Ikon pintasan desktop & panel Xfce tampil polos (kertas putih) | Instalasi `--no-install-recommends` tidak menyertakan paket tema ikon lengkap dan `Icon=folder-home` tidak tersedia | Mengganti ikon pintasan ke `folder-documents` dan memasang `elementary-xfce-icon-theme` |
| 5 | Transfer ISO > 4 GB lewat VirtualBox Shared Folder (`vboxsf`) gagal (`Bad address` / terputus di 1.2 GB) | Keterbatasan driver `vboxsf` pada penulisan berkas multi-GB | Menggunakan `python3 -m http.server 8000` di VM dengan *NAT port-forwarding* VirtualBox (`127.0.0.1:8888 -> 8000`) |
| 6 | Peringatan *Secure Boot / Security Violation* saat *boot* Ventoy pada laptop fisik | Firmware UEFI laptop mengaktifkan *Secure Boot* | Melakukan *Enroll Key* (`ENROLL_THIS_KEY_IN_MOKMANAGER.cer`) melalui MOK Manager Ventoy |

---

## IV. PENGUJIAN & ANALISIS HASIL

### 4.1 Skenario Pengujian Sesuai Tema
Mengacu pada Tabel Spesifikasi Pengujian Tema 3 (Panduan Tugas Besar hal. 4–5), pengujian dilakukan dalam dua tahap:
1. **Tahap Uji VM (`EduOS-Test`, 4096 MB RAM, Offline):** Memverifikasi fungsi desktop Xfce, pintasan desktop, izin tulis pengguna biasa, alur kompilasi C++17 dari folder kosong, latihan `std::vector`, eksekusi `python3`, serta benchmark RAM *idle* awal (tunggu 60 detik sebelum membuka aplikasi lain).
2. **Tahap Uji Fisik pada 4 Laptop (Ventoy Live Boot):**
   - **Bootability & Portability:** *Boot* ISO EduOS melalui USB *card reader* + Ventoy pada 4 laptop berbeda spesifikasi tanpa *kernel panic* (target ≥ 3 dari 4 laptop).
   - **Driver & Peripherals Detection:** Pengujian koneksi Wi-Fi (`nmcli` & `ping`), fungsi *touchpad*, port USB, dan resolusi layar (`xrandr`).
   - **Package & Pre-installed Integrity:** Pengujian VSCodium, `g++` (C++17), `python3`, serta materi praktikum offline.
   - **Resource Efficiency (RAM):** Perbandingan RAM *idle* dengan distro basis menggunakan `free -m` dan `free -h`.

### 4.2 Data Kuantitatif & Log Pengujian

#### A. Perbandingan Spesifikasi ISO
| Atribut | Ubuntu 24.04.4 LTS Asli | EduOS Final (v1.0) | Selisih |
|---------|-------------------------|--------------------|---------|
| Nama File | `ubuntu-24.04.4-desktop-amd64.iso` | `eduos-1.0-amd64.iso` | - |
| Ukuran (Bytes) | `6,655,619,072` bytes | `5,652,377,600` bytes | `-1,003,241,472` bytes |
| Ukuran (GB) | `6.199 GB` | `5.264 GB` | **`-0.935 GB` (-15.1%)** |
| SHA256 | `3a4c9877b483ab46d7c3fbe165a0db275e1ae3cfe56a5657e5a47c2f99a99d1e` | `4dc39d9f8b0302c701a92b5a4c237ed29fa75308ca9b8db00350d9f41785bfc4` | - |

#### B. Hasil Uji Fungsional Offline di VM (`EduOS-Test`)
| Skenario Uji | Status | Keterangan |
|--------------|--------|------------|
| Sesi default langsung masuk Xfce (LightDM) | **Lulus** | Tidak lagi masuk ke GNOME |
| Pintasan **Mulai Praktikum** & **Proyek Saya** | **Lulus** | Terbuka di Thunar dan dapat ditulis oleh user biasa (`eduos`) |
| Buat proyek C++17 dari folder kosong (`uji_cpp/main.cpp`) | **Lulus** | Kompilasi `g++ -std=c++17 -Wall -Wextra main.cpp -o program` & eksekusi `./program` berhasil offline |
| Latihan bawaan rata-rata nilai (`std::vector`) | **Lulus** | Kompilasi dan eksekusi berhasil offline |
| Eksekusi program Python 3 (`halo.py`) | **Lulus** | Berjalan normal di terminal |

#### C. Hasil Pengukuran RAM Idle di VM (`EduOS-Test`, 4096 MB RAM, Offline)
| ISO | `used` (`free -m`) | `free -h` | Selisih vs Ubuntu Asli | Penurunan |
|-----|--------------------|-----------|------------------------|-----------|
| **Ubuntu 24.04.4 Asli** (Boot 1) | `1527 MiB` | `1.5 GiB` | - | - |
| **EduOS v1** (Boot 1, sebelum polesan ikon) | `847 MiB` | `847 Mi` | `-680 MiB` | **~44.5%** |
| **EduOS Final** (Boot 1, setelah polesan ikon & VSCodium) | `945 MiB` | `945 Mi` | `-582 MiB` | **~38.1%** |

#### D. Hasil Uji Fisik 4 Laptop (Ventoy Live Boot)

| Laptop | Boot Tanpa Kernel Panic | Wi-Fi | Touchpad | Port USB | Resolusi Layar | Integritas Aplikasi (VSCodium, `g++`, `python3`) | Catatan |
|--------|-------------------------|-------|----------|----------|----------------|---------------------------------------------------|---------|
| **Laptop 1** (ASUS TUF Gaming F15 FX506LH*) | **Berhasil** | Normal | Normal | Normal | Normal | Berfungsi normal | Build Workstation |
| **Laptop 2** (Lenovo LOQ 15IAX9 83GS) | **Berhasil** | Normal | Normal | Normal | Normal | Berfungsi normal | Intel Wi-Fi 6 AX203 |
| **Laptop 3** (Lenovo IdeaPad Slim 3 14IAH8) | **Berhasil** | Normal | Normal | Normal | Normal | Berfungsi normal | - |
| **Laptop 4** (Acer Aspire A314-23M) | **Berhasil** | Normal | **Tidak terbaca** | Normal | Normal | Berfungsi normal | Menggunakan mouse USB eksternal |
| **Laptop 5** (Acer Aspire A314-35) | **Berhasil** | Normal | Normal | Normal | `1366x768` | Berfungsi normal | **Mesin benchmark RAM utama**: Ubuntu `1553 MiB` vs EduOS `1148 MiB` (-26.1%) |

#### E. Bukti Uji Fisik & Benchmark RAM Fisik (Acer Aspire A314-35 — `free -m`)
Pada pengujian langsung di laptop fisik **Acer Aspire A314-35** (Intel Celeron N5100, RAM 4 GB / total terbaca `3719 MiB` / `3.6 Gi`):
- **Ubuntu 24.04.4 Asli (`free -m` / `free -h`)**: `used = 1553 MiB` (`1.5 Gi`), `free = 110 MiB`, `available = 2166 MiB` (`2.1 Gi`).
- **EduOS Final (`free -m` / `free -h`)**: `used = 1148 MiB` (`1.1 Gi`), `free = 979 MiB`, `available = 2571 MiB` (`2.5 Gi`).
- **Efisiensi RAM Fisik**: EduOS lebih ringan **`405 MiB` (~26.1%)** dibandingkan Ubuntu 24.04.4 asli pada perangkat keras yang sama.
- **Driver Wi-Fi (`nmcli` & `ping`)**: Perangkat `wlp0s20f3` berstatus `connected` ke SSID `IF24classH`; `ping -c 3 8.8.8.8` menghasilkan `3 received, 0% packet loss` (RTT rata-rata `27.923 ms`).
- **Resolusi Layar (`xrandr`)**: `eDP-1 connected primary 1366x768+0+0` pada `60.06 Hz`.
- **Integritas Aplikasi Praktikum**: `01-hello-world` (`g++ -std=c++17`), `02-latihan-rata-rata` (input 5 nilai `73, 78, 21, 100, 81` → rata-rata `70.6`), dan `03-python3-contoh/halo.py` (`85.00`) seluruhnya berjalan normal.

*(Tabel perbandingan pada Acer Aspire A314-35 — Boot 1 terisi dari pengukuran aktual; kolom Boot 2–3 disiapkan apabila dilakukan pengulangan 3× boot baru):*

| ISO | Boot 1 `used` (MiB) | Boot 2 `used` (MiB) | Boot 3 `used` (MiB) | Median (MiB) | Selisih vs Ubuntu (MiB) | Penurunan (%) |
|-----|---------------------|---------------------|---------------------|--------------|-------------------------|---------------|
| Ubuntu 24.04.4 Asli | `1553` (`1.5 Gi`) | *(Opsional)* | *(Opsional)* | `1553` *(Boot 1)* | - | - |
| EduOS Final | `1148` (`1.1 Gi`) | *(Opsional)* | *(Opsional)* | `1148` *(Boot 1)* | **`-405 MiB`** | **`26.1%`** |

### 4.3 Analisis & Evaluasi Kinerja

1. **Efisiensi Penggunaan RAM:**
   - Penggantian GNOME + GDM3 menjadi **Xfce + LightDM**, penghapusan snap `firefox`, `thunderbird`, dan `snap-store`, serta penonaktifan layanan non-esensial berhasil menurunkan konsumsi RAM *idle* pada pengujian VM secara signifikan dari **`1527 MiB`** menjadi **`847 MiB`** (v1) hingga **`945 MiB`** (Final), atau lebih hemat **38.1% – 44.5%**.
   - Penurunan ukuran ISO sebesar **15.1%** (`6.199 GB` → `5.264 GB`) juga memungkinkan kedua ISO disimpan bersamaan pada satu media Ventoy.
2. **Evaluasi Portabilitas & Driver pada 4 Laptop:**
   - Seluruh **4 dari 4 laptop (100%)** berhasil melakukan *boot* ke desktop Xfce EduOS tanpa *kernel panic*, melampaui target minimum panduan (3 dari 4 laptop).
   - Seluruh pengujian fitur jaringan (Wi-Fi), port USB, resolusi layar, serta aplikasi praktikum (**VSCodium**, **`g++` C++17**, **`python3`**) berjalan normal.
   - **Temuan Khusus (*Touchpad* pada 1 Laptop):** Pada 1 unit laptop teman, perangkat *touchpad* tidak terbaca pada sesi Live sehingga navigasi harus dibantu menggunakan **mouse USB eksternal** (yang terdeteksi normal lewat port USB). Hal ini umumnya disebabkan oleh perbedaan dukungan modul kernel/driver antarmuka I2C HID atau vendor *touchpad* tertentu pada kernel bawaan sesi live.
3. **Keterbatasan yang Belum Teratasi pada v1.0:**
   - **Dialog *Open Folder* GTK3 di VSCodium:** Pada resolusi layar kecil, posisi tombol *Open* pada dialog GTK3 kurang intuitif; solusi praktis adalah membuka proyek via terminal (`codium .`) atau *drag-and-drop* folder dari Thunar ke jendela VSCodium.
   - **Sifat Non-Persisten Mode Live:** Berkas yang dibuat pada `~/Proyek_Saya` tersimpan di RAM/overlay sementara sehingga pengguna wajib menyalin file ke media eksternal sebelum *shutdown*.
   - **Waktu Tunggu `NetworkManager-wait-online` saat Offline:** Pada kondisi tanpa koneksi jaringan, proses boot sempat menunggu *timeout* sekitar 30–60 detik sebelum masuk desktop.

---

## V. PENUTUP

### 5.1 Kesimpulan
1. Proyek *remastering* **EduOS** berbasis Ubuntu Desktop 24.04.4 LTS (`amd64`) berhasil menghasilkan ISO *bootable* berukuran **`5.264 GB`** (lebih kecil **15.1%** dari ISO sumber `6.199 GB`).
2. Lingkungan praktikum **C++17** (dari folder kosong maupun latihan `std::vector`) dan **Python 3** di **VSCodium** beserta pintasan **Mulai Praktikum** dan **Proyek Saya** berjalan normal secara **offline**.
3. Pada pengujian awal di VM identik, **EduOS** menekan penggunaan RAM *idle* dari **`1527 MiB`** menjadi **`847 MiB`–`945 MiB`** (hemat **38.1%–44.5%**).
4. Pada uji fisik di **4 laptop**, **4/4 laptop** berhasil *boot* tanpa *kernel panic* dengan Wi-Fi, port USB, resolusi layar, dan seluruh aplikasi praktikum berfungsi baik, dengan catatan 1 laptop memerlukan mouse eksternal karena *touchpad* tidak terbaca pada sesi Live.

### 5.2 Saran & Pengembangan Lanjutan
1. Menambahkan dukungan modul/driver *touchpad* (serta paket `xserver-xorg-input-libinput` / *firmware* tambahan jika diperlukan) untuk meningkatkan kompatibilitas *touchpad* di seluruh tipe laptop.
2. Mengoptimalkan atau menonaktifkan `NetworkManager-wait-online.service` agar waktu *boot* pada skenario offline lebih cepat.
3. Menambahkan partisi/fitur *persistence* pada Ventoy apabila dibutuhkan penyimpanan proyek mahasiswa antar-sesi secara langsung di media boot.

---

## LAMPIRAN

### 6.1 Pembagian Tugas Anggota

| No | Nama Lengkap | NIM | Peran Utama | Rincian Tugas yang Dikerjakan |
|----|--------------|-----|-------------|-------------------------------|
| 1 | Dzaki Ghatfaan Abhipraya | `123240160` | Leader / Build & Cubic | Setup VirtualBox (`EduOs_build` & `EduOS-Test`), proses *remastering* Cubic & `xorriso`, perbaikan LightDM/VSCodium/ikon, penyusunan skrip & PPT |
| 2 | Oktavian Prasetya Adi | `123240135` | Konfigurasi & Live Demo | Pengujian fungsional offline (Xfce, VSCodium, C++17, Python 3), uji portabilitas laptop, dan eksekusi *Live Demo* saat presentasi |
| 3 | Rio Prasetio | `123240136` | Deskripsi Sistem & Uji Perangkat | Penyusunan konsep arsitektur sistem, pengujian kompatibilitas driver/periferal pada laptop uji, dan pemaparan materi awal presentasi |
| 4 | Marvel Valensiano | `123240019` | Benchmark RAM & Evaluasi | Pengujian & pencatatan benchmark RAM (`free -m` / `free -h`), analisis kendala teratasi vs keterbatasan, dan penyusunan evaluasi |

### 6.2 Lampiran Dokumentasi Gambar (`d:\EduOS\docs\images\`)

Seluruh tangkapan layar dan foto pengujian berikut telah dikumpulkan dan diberi nama sesuai urutan bab pada `d:\EduOS\docs\images\`:

1. **Bab III — Tahap Persiapan & Build:**
   - **Gambar 3.1**: Pengaturan VM `EduOS-Test` & `EduOs_build` (`gambar-3.1a-eduos-test.png`, `gambar-3.1b-eduos-build.png`).
   - **Gambar 3.2**: Pemilihan 3 paket *snap* yang dihapus di Cubic (`gambar-3.2-cubic-snap-remove.png`).
   - **Gambar 3.3**: Output skrip *remastering* `02-chroot-remaster.sh` & pengecekan `check-live.sh` (`gambar-3.3a-chroot-selesai.png`, `gambar-3.3b-check-live.jpg`).
   - **Gambar 3.4**: Proses pembungkusan ISO dengan `xorriso` selesai sukses (`gambar-3.4-xorriso-sukses.jpg`).
   - **Gambar 3.5**: Media boot microSD Transcend 64 GB yang digunakan untuk Ventoy (`gambar-3.5-microsd-transcend-64gb.jpg`).
2. **Bab IV — Pengujian & Analisis Hasil:**
   - **Gambar 4.1**: Tampilan desktop **Xfce EduOS** (`gambar-4.1-desktop-xfce.jpg`).
   - **Gambar 4.2**: Isi folder `~/Proyek_Saya` dan `~/Materi_Praktikum` di Thunar (`gambar-4.2a-proyek-saya.jpg`, `gambar-4.2b-materi-praktikum.jpg`).
   - **Gambar 4.3**: Uji **VSCodium** untuk `01-hello-world`, latihan `std::vector`, dan `python3 halo.py` (`gambar-4.3a-vscodium-hello-world.jpg`, `gambar-4.3b-vscodium-vector-rata-rata.jpg`, `gambar-4.3c-vscodium-python3.jpg`).
   - **Gambar 4.4**: Hasil `free -m && free -h` di VM (`gambar-4.4a-vm-ram-ubuntu-asli.png`, `gambar-4.4b-vm-ram-eduos-v1.png`, `gambar-4.4c-vm-ram-eduos-final.png`).
   - **Gambar 4.5**: Bukti uji fisik di laptop target: `free -m` & `nmcli`, `ping` & `xrandr`, serta MOK Manager Ventoy (`gambar-4.5a-fisik-ram-dan-wifi.jpg`, `gambar-4.5b-fisik-ping-dan-xrandr.jpg`, `gambar-4.5c-ventoy-mok-manager.jpg`).
   - **Gambar 4.6**: Bukti kendala *troubleshooting* (`gambar-4.6a-error-cubic-99-persen.png`, `gambar-4.6b-boot-graphical-target.jpg`).
