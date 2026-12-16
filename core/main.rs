#![no_std]
#![no_main]

mod screen;

use core::panic::PanicInfo;
use screen::vga::Vga;

#[unsafe(no_mangle)]
extern "C" fn main() -> ! {
    let mut vga = Vga::new();
    vga.init();
    vga.print("Hello, World!");

    loop {
        unsafe { 
            core::arch::asm!("hlt")
        };
    }
}

#[panic_handler]
fn panic(_info: &PanicInfo) -> ! {
    loop {
        unsafe { 
            core::arch::asm!("hlt")
        };
    }
}