#!/usr/bin/env bash
set -euo pipefail

BASE="/home/dzaki/eduos-cubic"
ROOT="$BASE/custom-root"
DISK="$BASE/custom-disk"

echo "=== [1/4] Perbaiki display-manager.service & autologin LightDM ==="
if [ -f "$ROOT/usr/lib/systemd/system/lightdm.service" ]; then
    ln -sf /usr/lib/systemd/system/lightdm.service "$ROOT/etc/systemd/system/display-manager.service"
elif [ -f "$ROOT/lib/systemd/system/lightdm.service" ]; then
    ln -sf /lib/systemd/system/lightdm.service "$ROOT/etc/systemd/system/display-manager.service"
else
    echo "ERROR: lightdm.service tidak ditemukan di $ROOT!"
    exit 1
fi

mkdir -p "$ROOT/etc/lightdm/lightdm.conf.d"
cat <<'EOF' > "$ROOT/etc/lightdm/lightdm.conf.d/50-eduos-xfce.conf"
[Seat:*]
autologin-user=ubuntu
autologin-user-timeout=0
user-session=xfce
autologin-session=xfce
EOF

echo "=== [2/4] Kompres ulang minimal.squashfs (zstd) ==="
rm -f "$DISK/casper/minimal.squashfs"
mksquashfs "$ROOT" "$DISK/casper/minimal.squashfs" -comp zstd -noappend

# Hitung ukuran uncompressed (minimal.size)
printf '%s' "$(du -sx --block-size=1 "$ROOT" | cut -f1)" > "$DISK/casper/minimal.size"

echo "=== [3/4] Update md5sum.txt ==="
(
    cd "$DISK"
    rm -f md5sum.txt
    find . -type f -print0 | xargs -0 md5sum | grep -v './md5sum.txt' > md5sum.txt
)

echo "=== [4/4] Bungkus ulang ISO dengan xorriso ==="
bash /media/sf_eduos/scripts/03-build-iso-xorriso.sh "$BASE"
