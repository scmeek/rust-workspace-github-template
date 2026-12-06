#![doc = include_str!("../README.md")]
#![allow(
    clippy::print_stdout,
    clippy::print_stderr,
    reason = "the binary owns process output"
)]

use std::process::ExitCode;

use {{crate_name}}::add;

fn main() -> ExitCode {
    let Some(sum) = add(1, 2) else {
        eprintln!("addition overflowed");
        return ExitCode::FAILURE;
    };
    println!("Hello, world!");
    println!("{sum}");
    ExitCode::SUCCESS
}
