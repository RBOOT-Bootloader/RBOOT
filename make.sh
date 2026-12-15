#!/usr/bin/env bash
set -euo pipefail

SRC="boot/boot.asm"
OUT="build/boot.bin"

build() {
    mkdir -p build
    nasm -f bin "$SRC" -o "$OUT"
    echo "Built $OUT"
}

run() {
    build
    qemu-system-x86_64 -drive format=raw,file="$OUT"
}

case "${1:-build}" in
    build)
        build
        ;;
    run)
        run
        ;;
    *)
        build
        ;;
esac