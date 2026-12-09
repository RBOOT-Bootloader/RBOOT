# RBOOT

RBOOT is a small BIOS (and UEFI in the future) bootloader written in NASM, C and Rust. Built for fun.

## Requirements to compile 

- GNU Make
- NASM
- Clang
- GNU binutils (`ld` and `objcopy`)
- QEMU (`qemu-system-i386`) to run the image

## Build and run

Build the bootloader:

```sh
make
```

Create the raw disk image and launch it in QEMU:

```sh
make run
```

The build outputs are placed under `build/`.

Remove generated build files:

```sh
make clean
```

## Project layout

- `boot/x86_64/` - BIOS boot sector, second stage, and GDT definitions
- `core/` - the bootloader's core.

## Credits

See [CREDITS.md](CREDITS.md) for projects and resources that helped shape the code.

