#![no_std]

mod drivers;
use drivers::vga::Vga;

#[no_mangle]
pub extern "C" fn main(boot_drive: u8) {
    let mut vga = Vga::new();
    vga.print("world hello!");
}

#[panic_handler]
fn panic(_: &core::panic::PanicInfo) -> ! {
    loop {
        unsafe {
            core::arch::asm!("hlt");
        }
    }
}
