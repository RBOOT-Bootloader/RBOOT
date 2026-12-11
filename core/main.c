#include <stdint.h>
#include "screen/vga.h"

void main(uint8_t boot_drive);

int start(uint8_t boot_drive) {
    /*
    clearscreen();

    printstr("RBOOT | Boot Drive: ", 0x0F);
    printint(boot_drive, 0x0F);
    */

    // We don't need C right now
    // Rust is better for this, so we will use it instead
    main(boot_drive);

    for(;;);
}