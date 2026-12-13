#!/usr/bin/env bash
set -euo pipefail

# Skrip ini dijalankan DI DALAM TERMINAL CHROOT CUBIC (sebagai root).
# Pastikan folder materi sudah disalin ke /tmp/eduos-materi sebelum menjalankan skrip ini,
# atau gunakan fitur Copy di Cubic untuk menyalin folder `materi-cpp` ke `/tmp/eduos-materi`.

export DEBIAN_FRONTEND=noninteractive

echo "=== [1/6] Update daftar paket ==="
apt-get update

echo "=== [2/6] Pasang Xfce, LightDM, pengelola file, terminal, dan jaringan ==="
apt-get install -y --no-install-recommends \
    xfce4 \
    xfce4-terminal \
    xfce4-whiskermenu-plugin \
    elementary-xfce-icon-theme \
    thunar \
    thunar-archive-plugin \
    lightdm \
    lightdm-gtk-greeter \
    dbus-x11 \
    network-manager-gnome \
    policykit-1-gnome \
    gvfs \
    gvfs-backends \
    mousepad \
    xdg-utils

echo "Mengatur LightDM & sesi default Xfce..."
echo "/usr/sbin/lightdm" > /etc/X11/default-display-manager
mkdir -p /etc/lightdm/lightdm.conf.d
cat <<'EOF' > /etc/lightdm/lightdm.conf.d/50-eduos-xfce.conf
[Seat:*]
autologin-user=ubuntu
autologin-user-timeout=0
user-session=xfce
autologin-session=xfce
EOF

# Pastikan GDM tidak mengambil alih dan display-manager.service mengarah ke lightdm
systemctl disable gdm.service 2>/dev/null || true
systemctl disable gdm3.service 2>/dev/null || true
if [ -f /usr/lib/systemd/system/lightdm.service ]; then
    ln -sf /usr/lib/systemd/system/lightdm.service /etc/systemd/system/display-manager.service
elif [ -f /lib/systemd/system/lightdm.service ]; then
    ln -sf /lib/systemd/system/lightdm.service /etc/systemd/system/display-manager.service
fi
systemctl enable lightdm.service 2>/dev/null || true

echo "=== [3/6] Pasang toolchain C++17, Python 3, dan utilitas dasar ==="
apt-get install -y \
    g++ \
    build-essential \
    python3 \
    python3-pip \
    wget \
    curl \
    gpg \
    ca-certificates \
    nano

echo "=== [4/6] Pasang VSCodium dari repositori resmi ==="
wget -qO - https://gitlab.com/paulcarroty/vscodium-deb-rpm-repo/raw/master/pub.gpg \
    | gpg --dearmor -o /usr/share/keyrings/vscodium-archive-keyring.gpg
echo 'deb [arch=amd64 signed-by=/usr/share/keyrings/vscodium-archive-keyring.gpg] https://download.vscodium.com/debs vscodium main' \
    > /etc/apt/sources.list.d/vscodium.list
apt-get update
apt-get install -y codium

echo "Mengizinkan userns untuk sandbox VSCodium (Electron) di Ubuntu 24.04..."
cat <<'EOF' > /etc/sysctl.d/99-eduos-userns.conf
kernel.apparmor_restrict_unprivileged_userns = 0
EOF

echo "=== [5/6] Siapkan Materi C++17 Offline & Pintasan Desktop (/etc/skel) ==="
mkdir -p /etc/skel/Materi_Praktikum
mkdir -p /etc/skel/Proyek_Saya
mkdir -p /etc/skel/Desktop

if [ -d /tmp/eduos-materi ]; then
    cp -r /tmp/eduos-materi/* /etc/skel/Materi_Praktikum/
else
    echo "PERINGATAN: /tmp/eduos-materi tidak ditemukan! Salin isi d:\\EduOS\\materi-cpp ke /etc/skel/Materi_Praktikum secara manual."
fi

chmod -R a+rX /etc/skel/Materi_Praktikum
chmod 755 /etc/skel/Proyek_Saya

cat <<'EOF' > /etc/skel/Desktop/Mulai_Praktikum.desktop
[Desktop Entry]
Version=1.0
Type=Application
Name=Mulai Praktikum
Comment=Buka folder materi praktikum C++17 dan Python 3
Exec=sh -c 'thunar "$HOME/Materi_Praktikum"'
Icon=folder-documents
Terminal=false
StartupNotify=false
EOF

cat <<'EOF' > /etc/skel/Desktop/Proyek_Saya.desktop
[Desktop Entry]
Version=1.0
Type=Application
Name=Proyek Saya
Comment=Folder kerja untuk membuat proyek C++ baru
Exec=sh -c 'mkdir -p "$HOME/Proyek_Saya" && thunar "$HOME/Proyek_Saya"'
Icon=folder-documents
Terminal=false
StartupNotify=false
EOF

chmod +x /etc/skel/Desktop/Mulai_Praktikum.desktop
chmod +x /etc/skel/Desktop/Proyek_Saya.desktop

# Tandai launcher desktop agar dipercaya di Xfce tanpa pop-up konfirmasi (jika gio tersedia)
mkdir -p /etc/skel/.config/autostart
cat <<'EOF' > /etc/skel/.config/autostart/eduos-trust-desktop.desktop
[Desktop Entry]
Type=Application
Name=EduOS Trust Desktop Launchers
Exec=sh -c 'for f in "$HOME/Desktop/"*.desktop; do gio set "$f" metadata::trusted true 2>/dev/null || true; done'
Hidden=false
NoDisplay=true
X-GNOME-Autostart-enabled=true
EOF

echo "=== [6/6] Optimasi ringan layanan & pembersihan cache ==="
# Nonaktifkan layanan pelaporan crash/printer discovery yang tidak diperlukan di sesi live praktikum
systemctl disable apport.service 2>/dev/null || true
systemctl disable whoopsie.service 2>/dev/null || true
systemctl disable cups-browsed.service 2>/dev/null || true

# Hapus cache apt agar ukuran ISO lebih ramping
apt-get autoremove -y
apt-get clean
rm -rf /var/lib/apt/lists/* /tmp/eduos-materi

echo ""
echo "=== Konfigurasi chroot EduOS selesai! ==="
echo "Lanjutkan di Cubic untuk generate ISO."
