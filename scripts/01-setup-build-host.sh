#!/usr/bin/env bash
set -euo pipefail

echo "=== [EduOS] Setup Build Host (Ubuntu 24.04 VM) ==="

sudo apt-get update
sudo apt-get install -y software-properties-common virtualbox-guest-utils

echo "Menambahkan user '$USER' ke grup vboxsf untuk Shared Folder..."
sudo usermod -aG vboxsf "$USER"

echo "Menambahkan PPA resmi Cubic dan memasang Cubic..."
sudo add-apt-repository -y ppa:cubic-wizard/release
sudo apt-get update
sudo apt-get install -y cubic

mkdir -p "$HOME/eduos-cubic"

echo ""
echo "=== Selesai! ==="
echo "Langkah berikutnya:"
echo "1. Logout atau reboot VM sekali agar akses Shared Folder (/media/sf_eduos, /media/sf_iso_source, /media/sf_iso_out) aktif."
echo "2. Jalankan 'cubic' dari terminal atau menu aplikasi."
echo "3. Pilih project directory: $HOME/eduos-cubic"
echo "4. Pilih ISO sumber dari: /media/sf_iso_source/ubuntu-24.04.4-desktop-amd64.iso"
echo "5. Saat masuk terminal chroot Cubic, salin & jalankan:"
echo "   - Di host VM (terminal biasa): cp -r /media/sf_eduos/materi-cpp /tmp/eduos-materi"
echo "   - Lalu drag/copy atau arahkan ke chroot, lihat README.md di d:\\EduOS."
