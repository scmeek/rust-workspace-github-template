use std::hint::black_box;

use example::add;

fn main() {
    divan::main();
}

#[divan::bench]
fn bench_add() -> Option<u64> {
    add(black_box(42), black_box(58))
}
