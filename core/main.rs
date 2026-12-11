#![no_std]

#[no_mangle]
pub extern "C" fn main(boot_drive: u8) {
    
}

#[panic_handler]
fn panic(_: &core::panic::PanicInfo) -> ! {
    loop {
        unsafe {
            core::arch::asm!("hlt");
        }
    }
}
