#!/usr/bin/env bash
set -euo pipefail

BASE="/home/dzaki/eduos-cubic"
ROOT="$BASE/custom-root"
DISK="$BASE/custom-disk"

echo "=== [1/4] Perbaiki izin sandbox VSCodium (AppArmor userns Ubuntu 24.04) ==="
mkdir -p "$ROOT/etc/sysctl.d"
cat <<'EOF' > "$ROOT/etc/sysctl.d/99-eduos-userns.conf"
kernel.apparmor_restrict_unprivileged_userns = 0
EOF

echo "=== [2/4] Rapikan ikon pintasan desktop & pasang tema ikon Xfce ==="
sed -i 's/Icon=folder-home/Icon=folder-documents/g' "$ROOT/etc/skel/Desktop/Proyek_Saya.desktop"

# Pasang tango-icon-theme & elementary-xfce-icon-theme di chroot (opsional jika tersedia)
mount --bind /dev "$ROOT/dev" 2>/dev/null || true
mount --bind /proc "$ROOT/proc" 2>/dev/null || true
mount --bind /sys "$ROOT/sys" 2>/dev/null || true
cp /etc/resolv.conf "$ROOT/etc/resolv.conf" 2>/dev/null || true

chroot "$ROOT" /bin/bash -c "
export DEBIAN_FRONTEND=noninteractive
apt-get update && apt-get install -y --no-install-recommends elementary-xfce-icon-theme || true
apt-get clean
rm -rf /var/lib/apt/lists/*
"

umount "$ROOT/sys" 2>/dev/null || true
umount "$ROOT/proc" 2>/dev/null || true
umount "$ROOT/dev" 2>/dev/null || true

echo "=== [3/4] Kompres ulang minimal.squashfs & update md5sum ==="
rm -f "$DISK/casper/minimal.squashfs"
mksquashfs "$ROOT" "$DISK/casper/minimal.squashfs" -comp zstd -noappend
printf '%s' "$(du -sx --block-size=1 "$ROOT" | cut -f1)" > "$DISK/casper/minimal.size"

(
    cd "$DISK"
    rm -f md5sum.txt
    find . -type f -print0 | xargs -0 md5sum | grep -v './md5sum.txt' > md5sum.txt
)

echo "=== [4/4] Bungkus ulang ISO final ==="
bash /media/sf_eduos/scripts/03-build-iso-xorriso.sh "$BASE"
