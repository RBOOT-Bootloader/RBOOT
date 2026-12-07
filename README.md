# RBOOT

A lightweight bootloader in Rust.

## How to Build and Run

1. Install Rust from the official [Rust website](https://rust-lang.org/tools/install/).
2. Install the UEFI target and `cargo-make`:

   ```
   rustup target add x86_64-unknown-uefi
   cargo install cargo-make
   ```

3. Build the project:

   ```
   cargo make build
   ```

4. Run it in QEMU:

   ```
   cargo make run-qemu
   ```

   This requires `qemu-system-x86_64` and an internet connection to download OVMF firmware.