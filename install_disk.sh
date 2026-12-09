#!/usr/bin/env bash
set -e

RBOOT_BOOT="${1:-build/boot/x86_64/rboot-boot.bin}"
RBOOT_BIN="${2:-build/core/rboot.bin}"
DISK_IMG="${3:-build/disk/disk.img}"
TOTAL_SECTORS="${4:-2880}"
RBOOT_SECTOR="${5:-2}"

mkdir -p "$(dirname "$DISK_IMG")"

dd if=/dev/zero of="$DISK_IMG" bs=512 count="$TOTAL_SECTORS" status=none
dd if="$RBOOT_BOOT" of="$DISK_IMG" conv=notrunc status=none

if [ -f "$RBOOT_BIN" ]; then
    dd if="$RBOOT_BIN" of="$DISK_IMG" bs=512 seek="$RBOOT_SECTOR" conv=notrunc status=none
fi