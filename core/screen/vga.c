#include <stdint.h>
#include "lib/io.h"
#include "vga.h"

#define VIDEO_MEMORY 0xB8000
#define SCREEN_WIDTH 80
#define SCREEN_HEIGHT 25

static volatile uint16_t *video_memory = (volatile uint16_t *)VIDEO_MEMORY;
static uint16_t cursor_pos = 0;

void update_cursor() {
    uint16_t pos = cursor_pos;
    port_byte_out(0x3D4, 0x0F);
    port_byte_out(0x3D5, (uint8_t)(pos & 0xFF));
    port_byte_out(0x3D4, 0x0E);
    port_byte_out(0x3D5, (uint8_t)((pos >> 8) & 0xFF));
}

void printchar(char c, uint8_t color) {
    if (cursor_pos >= SCREEN_WIDTH * SCREEN_HEIGHT) {
        return;
    }

    video_memory[cursor_pos++] = ((uint16_t)color << 8) | (uint8_t)c;
    update_cursor();
}

void printstr(const char *str, uint8_t color) {
    while (*str) {
        printchar(*str++, color);
    }
}

void printint(uint16_t value, uint8_t color) {
    char buffer[5];
    int digits = 0;
    do {
        buffer[digits++] = (char)('0' + (value % 10));
        value /= 10;
    } while (value > 0);

    while (digits > 0) {
        printchar(buffer[--digits], color);
    }
}

void delchar() {
    if (cursor_pos > 0) {
        cursor_pos--;
        video_memory[cursor_pos] = ' ' | (0x07 << 8);
        update_cursor();
    } else {
        video_memory[cursor_pos] = ' ' | (0x07 << 8);
    }
}

void clearscreen() {
    for (uint16_t i = 0; i < SCREEN_WIDTH * SCREEN_HEIGHT; i++) {
        video_memory[i] = ' ' | (0x07 << 8);
    }
    cursor_pos = 0;
    update_cursor();
}

void paintscreen(uint8_t color) {
    for (uint16_t i = 0; i < SCREEN_WIDTH * SCREEN_HEIGHT; i++) {
        video_memory[i] = ' ' | (color << 8);
    }
    cursor_pos = 0;
    update_cursor();
}


void clearline(uint16_t line) {
    if (line >= SCREEN_HEIGHT) {
        return;
    }

    for (uint16_t col = 0; col < SCREEN_WIDTH; col++) {
        video_memory[line * SCREEN_WIDTH + col] = ' ' | (0x07 << 8);
    }

    if (cursor_pos / SCREEN_WIDTH == line) {
        cursor_pos = line * SCREEN_WIDTH;
        update_cursor();
    }
}

void paintline(uint16_t line, uint8_t color) {
    if (line >= SCREEN_HEIGHT) {
        return;
    }

    for (uint16_t col = 0; col < SCREEN_WIDTH; col++) {
        video_memory[line * SCREEN_WIDTH + col] = ' ' | (color << 8);
    }

    if (cursor_pos / SCREEN_WIDTH == line) {
        cursor_pos = line * SCREEN_WIDTH;
        update_cursor();
    }
}

void printct(const char *str, uint8_t color) {
    uint16_t length = 0;
    while (str[length] != '\0' && length < SCREEN_WIDTH) {
        length++;
    }

    uint16_t row = cursor_pos / SCREEN_WIDTH;
    if (row >= SCREEN_HEIGHT) {
        return;
    }
    cursor_pos = row * SCREEN_WIDTH + (SCREEN_WIDTH - length) / 2;

    for (uint16_t i = 0; i < length; i++) {
        video_memory[cursor_pos++] = ((uint16_t)color << 8) | (uint8_t)str[i];
    }

    update_cursor();
}