#!/bin/sh
set -eu

if [ "$#" -ne 3 ]; then
	printf 'Usage: %s <boot-bin> <core-bin> <disk-img>\n' "$0" >&2
	exit 2
fi

boot_bin=$1
core_bin=$2
disk_img=$3

mkdir -p "$(dirname "$disk_img")"
dd if=/dev/zero of="$disk_img" bs=512 count=2880 status=none
dd if="$boot_bin" of="$disk_img" bs=512 conv=notrunc status=none
dd if="$core_bin" of="$disk_img" bs=512 seek=2 conv=notrunc status=none
printf 'Built %s\n' "$disk_img"
