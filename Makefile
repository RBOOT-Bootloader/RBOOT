NASM        ?= nasm
CLANG       ?= clang
LD          ?= ld
OBJCOPY     ?= objcopy
INSTALL_SH  := ./install_disk.sh

SRC_DIRS    := core
BOOT_ASM    := boot/x86_64/boot.asm
BOOT_INC    := $(wildcard boot/x86_64/*.inc)
LINKER_LD   := linker.ld

BUILD_DIR   := build
DISK_IMG    := $(BUILD_DIR)/disk/disk.img

RBOOT_BOOT  := $(BUILD_DIR)/boot/x86_64/rboot-boot.bin
RBOOT_ELF   := $(BUILD_DIR)/core/rboot.elf
RBOOT_BIN   := $(BUILD_DIR)/core/rboot.bin

C_SRCS      := $(shell find $(SRC_DIRS) -type f -name '*.c' 2>/dev/null)
ASM_SRCS    := $(shell find $(SRC_DIRS) -type f -name '*.asm' 2>/dev/null)

C_OBJS      := $(patsubst %.c,$(BUILD_DIR)/%.o,$(C_SRCS))
ASM_OBJS    := $(patsubst %.asm,$(BUILD_DIR)/%.o,$(ASM_SRCS))
ALL_OBJS    := $(ASM_OBJS) $(C_OBJS)

NASMFLAGS   := -f bin -I boot/x86_64/
ASMFLAGS    := -f elf32
TARGET      := --target=i386-unknown-none-elf
CFLAGS      := $(TARGET) -ffreestanding -fno-pie -fno-stack-protector -mno-sse -mno-mmx -msoft-float -nostdlib -Wall -Wextra -O2 -I$(SRC_DIRS)
LDFLAGS     := -m elf_i386 -T $(LINKER_LD) --nostdlib

QEMU_LOG := $(BUILD_DIR)/qemu.log

.PHONY: all install clean run

all: $(RBOOT_BOOT) $(RBOOT_BIN)

$(RBOOT_BOOT): $(BOOT_ASM) $(BOOT_INC)
	@mkdir -p $(dir $@)
	$(NASM) $(NASMFLAGS) $< -o $@

$(BUILD_DIR)/%.o: %.c
	@mkdir -p $(dir $@)
	$(CLANG) $(CFLAGS) -c $< -o $@

$(BUILD_DIR)/%.o: %.asm
	@mkdir -p $(dir $@)
	$(NASM) $(ASMFLAGS) $< -o $@

$(RBOOT_ELF): $(ALL_OBJS) $(LINKER_LD)
	@mkdir -p $(dir $@)
	$(LD) $(LDFLAGS) $(ALL_OBJS) -o $@

$(RBOOT_BIN): $(RBOOT_ELF)
	$(OBJCOPY) -O binary $< $@

install: all $(INSTALL_SH)
	$(INSTALL_SH) "$(RBOOT_BOOT)" "$(RBOOT_BIN)" "$(DISK_IMG)" 2880 2

clean:
	rm -rf $(BUILD_DIR)

run: install
	qemu-system-i386 -hda $(DISK_IMG) -d int,cpu_reset,guest_errors -D $(QEMU_LOG)