NASM        ?= nasm
LD          ?= ld.lld
CARGO       ?= cargo

BOOT_ASM    := boot/boot.asm
BOOT_INC    := $(wildcard boot/*.inc)
CORE_DIR    := core
LINKER_LD   := linker.ld
RUST_MANIFEST := Cargo.toml
RUST_TARGET := i686-unknown-none

BUILD_DIR   := build
BOOT_BIN    := $(BUILD_DIR)/boot-bios.bin
CORE_BIN    := $(BUILD_DIR)/core/rboot.bin
DISK_IMG    := $(BUILD_DIR)/disk.img
QEMU_LOG    := $(BUILD_DIR)/qemu.log

RUST_DIR    := $(BUILD_DIR)/rust
RUST_OUT_DIR := $(RUST_DIR)/$(RUST_TARGET)/release
RUST_SRCS   := $(shell find $(CORE_DIR) -type f -name '*.rs' 2>/dev/null)
RUST_LIB    := $(wildcard $(RUST_OUT_DIR)/lib*.a)

ASM_SRCS    := $(shell find $(CORE_DIR) -type f -name '*.asm' 2>/dev/null | sort)
ASM_OBJS    := $(patsubst $(CORE_DIR)/%.asm,$(BUILD_DIR)/$(CORE_DIR)/%.o,$(ASM_SRCS))

.PHONY: all build boot core disk run clean

all: build

build: $(BOOT_BIN) $(CORE_BIN)

boot: $(BOOT_BIN)

core: $(CORE_BIN)

disk: $(DISK_IMG)

$(BOOT_BIN): $(BOOT_ASM) $(BOOT_INC)
	@mkdir -p $(dir $@)
	$(NASM) -f bin -I boot/ $< -o $@
	@echo "Built $@"

$(BUILD_DIR)/$(CORE_DIR)/%.o: $(CORE_DIR)/%.asm
	@mkdir -p $(dir $@)
	$(NASM) -f elf32 $< -o $@

.PHONY: rust_lib
rust_lib: $(RUST_MANIFEST) $(RUST_SRCS)
	@mkdir -p $(RUST_OUT_DIR)
	CARGO_TARGET_DIR=$(abspath $(RUST_DIR)) $(CARGO) +nightly build \
		-Z build-std=core \
		--manifest-path $(RUST_MANIFEST) \
		--target $(RUST_TARGET) \
		--release

$(CORE_BIN): $(ASM_OBJS) rust_lib $(LINKER_LD)
	@mkdir -p $(dir $@)
	$(LD) -m elf_i386 --oformat binary -T $(LINKER_LD) --nostdlib \
		$(ASM_OBJS) $(wildcard $(RUST_OUT_DIR)/lib*.a) \
		-o $@
	@echo "Built $@"

$(DISK_IMG): $(BOOT_BIN) $(CORE_BIN) Makefile
	@mkdir -p $(dir $@)
	dd if=/dev/zero of=$@ bs=512 count=2880 status=none
	dd if=$(BOOT_BIN) of=$@ bs=512 conv=notrunc status=none
	dd if=$(CORE_BIN) of=$@ bs=512 seek=2 conv=notrunc status=none
	@echo "Built $@"

run: $(DISK_IMG)
	qemu-system-x86_64 \
		-drive format=raw,file=$(DISK_IMG) \
		-d int,cpu_reset,guest_errors \
		-D $(QEMU_LOG)

clean:
	rm -rf $(BUILD_DIR)
	@echo "Cleaned $(BUILD_DIR)"