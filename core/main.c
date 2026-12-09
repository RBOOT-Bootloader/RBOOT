#include <stdint.h>

#define VGA_MEM ((volatile uint16_t *)0xb8000)
#define VGA_W   80
#define VGA_H   25

static void clear_screen(uint8_t color) {
    uint16_t blank = ((uint16_t)color << 8) | (uint8_t)' ';
    for (int i = 0; i < VGA_W * VGA_H; i++) {
        VGA_MEM[i] = blank;
    }
}

static void print_vga(int row, int col, const char *str, uint8_t color) {
    int idx = row * VGA_W + col;
    for (int i = 0; str[i] != '\0'; i++) {
        VGA_MEM[idx + i] = ((uint16_t)color << 8) | (uint8_t)str[i];
    }
}

int main(void) {
    clear_screen(0x07);
    print_vga(0, 0, "RBOOT", 0x0F);
    for(;;);
}