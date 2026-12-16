// Based of https://wiki.osdev.org/Bare_Bones and https://os.phil-opp.com/vga-text-mode/
use bit_field::BitField;

const VGA_ADDR: usize = 0xB8000;

#[repr(usize)]
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum VgaColor {
    Black = 0,
    Blue = 1,
    Green = 2,
    Cyan = 3,
    Red = 4,
    Magenta = 5,
    Brown = 6,
    LightGrey = 7,
    DarkGrey = 8,
    LightBlue = 9,
    LightGreen = 10,
    LightCyan = 11,
    LightRed = 12,
    LightMagenta = 13,
    LightBrown = 14,
    White = 15,
}

pub struct Vga {
    addr: *mut u16,
    height: usize,
    width: usize,
    pos: usize,
    fg: VgaColor,
    bg: VgaColor,
}

impl Vga {
    pub fn new() -> Self {
        Self {
            addr: VGA_ADDR as *mut u16,
            width: 80,
            height: 25,
            pos: 0,
            fg: VgaColor::White,
            bg: VgaColor::Black,
        }
    }

    pub fn init(&mut self) {
        self.pos = 0;
        for _ in 0..(self.width * self.height) {
            self.put_char(' ');
        }
        self.pos = 0;
    }

    pub fn set_color(&mut self, fg: VgaColor, bg: VgaColor) {
        self.fg = fg;
        self.bg = bg;
    }

    pub fn put_char(&mut self, c: char) {
        if self.pos >= self.width * self.height {
            self.pos = 0;
        }

        let mut entry = 0u16;
        entry.set_bits(0..8, c as u16);
        entry.set_bits(8..12, self.fg as u16);
        entry.set_bits(12..15, (self.bg as u16).min(7));
        entry.set_bit(15, false); // some blink shit

        unsafe {
            self.addr.add(self.pos).write_volatile(entry);
        }
        self.pos += 1;
    }

    pub fn print(&mut self, text: &str) {
        for c in text.chars() {
            self.put_char(c);
        }
    }
}
