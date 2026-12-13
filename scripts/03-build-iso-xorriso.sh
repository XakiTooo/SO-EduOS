#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${1:-$HOME/eduos-cubic}"
OUT_ISO="$PROJECT_DIR/eduos-1.0-amd64.iso"

if [ ! -d "$PROJECT_DIR/custom-disk" ]; then
    echo "ERROR: $PROJECT_DIR/custom-disk tidak ditemukan."
    exit 1
fi

rm -f "$OUT_ISO"

echo "=== Membangun ISO EduOS dengan xorriso ==="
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

chown "$(logname):$(logname)" "$OUT_ISO" 2>/dev/null || true
ls -lh "$OUT_ISO"
echo "=== Selesai! Jalankan: cd $PROJECT_DIR && python3 -m http.server 8000 ==="
