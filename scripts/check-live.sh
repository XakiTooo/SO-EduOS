#!/usr/bin/env bash
BASE="/home/dzaki/eduos-cubic"
echo "=== custom-root display-manager ==="
ls -la "$BASE/custom-root/etc/systemd/system/display-manager.service" 2>&1 || true
echo "=== custom-live display-manager ==="
ls -la "$BASE/custom-live/etc/systemd/system/display-manager.service" 2>&1 || true
echo "=== custom-live casper.conf ==="
cat "$BASE/custom-live/etc/casper.conf" 2>&1 || true
echo "=== custom-live lightdm/gdm3 ==="
ls -la "$BASE/custom-live/etc/lightdm/lightdm.conf.d/" "$BASE/custom-live/etc/gdm3/" 2>&1 || true
echo "=== custom-root lightdm.conf.d ==="
cat "$BASE/custom-root/etc/lightdm/lightdm.conf.d/50-eduos-xfce.conf" 2>&1 || true
