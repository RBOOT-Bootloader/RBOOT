org 0x7c00
bits 16

main:
    jmp .skip
    nop
.bpb:
    times 3-($-$$) db 0
    .bpb_oem_id:            db "RBOOT   "
    .bpb_sector_size:       dw 512
    .bpb_sects_per_cluster: db 0
    .bpb_reserved_sects:    dw 0
    .bpb_fat_count:         db 0
    .bpb_root_dir_entries:  dw 0
    .bpb_sector_count:      dw 0
    .bpb_media_type:        db 0
    .bpb_sects_per_fat:     dw 0
    .bpb_sects_per_track:   dw 18
    .bpb_heads_count:       dw 2
    .bpb_hidden_sects:      dd 0
    .bpb_sector_count_big:  dd 0
    .bpb_drive_num:         db 0
    .bpb_reserved:          db 0
    .bpb_signature:         db 0
    .bpb_volume_id:         dd 0
    .bpb_volume_label:      db "RBOOT      "
    .bpb_filesystem_type:   times 8 db 0
.skip:
    cli
    cld
    jmp 0x0000:.next
.next:
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7c00

    mov [BOOT_DRIVE], dl
    sti
    call read_sector

    mov dl, [BOOT_DRIVE]
    cli
    lgdt [gdt_descriptor]
    jmp 0x0000:0x8000

%include "boot/x86_64/disk.inc"
%include "boot/x86_64/gdt.inc"

BOOT_DRIVE db 0
error_msg db 'Disk read error!', 0

times 510 - ($ - $$) db 0
dw 0xaa55