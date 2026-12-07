#![no_main]
#![no_std]

use core::fmt::Write;
use core::panic::PanicInfo;
use uefi::prelude::*;

#[entry]
fn main() -> Status {
    uefi::system::with_stdout(|stdout| {
        let _ = writeln!(stdout, "Hello, world from RBOOT!");
    });

    loop {
        core::hint::spin_loop();
    }
}

#[panic_handler]
fn panic_handler(info: &PanicInfo) -> ! {
    uefi::system::with_stdout(|stdout| {
        let _ = writeln!(stdout, "PANIC: {info}");
    });

    loop {
        core::hint::spin_loop();
    }
}