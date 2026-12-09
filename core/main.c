#include <stdint.h>
#include "screen/vga.h"

int main(uint8_t boot_drive) {
    clearscreen();

    printstr("RBOOT | Boot Drive: ", 0x0F);
    printint(boot_drive, 0x0F);

    for(;;);
}