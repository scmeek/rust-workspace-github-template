use std::process::Command;

#[test]
fn prints_greeting_and_sum() {
    let output = Command::new(env!("CARGO_BIN_EXE_{{project-name}}"))
        .output()
        .expect("binary should run");

    assert!(output.status.success(), "binary should exit successfully");
    assert_eq!(output.stdout, b"Hello, world!\n3\n", "unexpected stdout");
    assert_eq!(output.stderr, [] as [u8; 0], "unexpected stderr");
}
