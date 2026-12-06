set quiet

export PATH := env("CARGO_HOME", home_directory() / ".cargo") / "bin" + (if os_family() == "windows" { ";" } else { ":" }) + env("PATH")

# Pinned Cargo tools; CI installs them with `just setup` too.
cargo_tools := "bacon@3.26.0 cargo-careful@0.4.10 cargo-deny@0.22.3 cargo-generate@0.26.0 cargo-llvm-cov@0.9.3 cargo-machete@0.10.1 cargo-mutants@27.1.0 cargo-nextest@0.9.152 cargo-semver-checks@0.52.0 typos-cli@1.53.0 zizmor@1.33.1"

# display available recipes
help:
    just --list

alias c := check
alias f := format
alias ff := format-fix
alias l := lint
alias t := test
alias w := work

# install the pinned toolchain and the cargo tools used by these recipes
setup:
    rustup toolchain install
    if command -v cargo-binstall >/dev/null; then cargo binstall -y --locked {{cargo_tools}}; else cargo install --locked {{cargo_tools}}; fi

# run everything CI runs
check: format lint docs test spelling unused audit workflows

# create a crate in crates/ from crate-template/
create-crate name:
    cargo generate --path crate-template --destination crates --name {{quote(name)}}
    cargo update --workspace

# watch the workspace or one crate with bacon
work crate="":
    bacon {{ if crate == "" { "" } else { "--project " + quote("crates" / crate) } }}

# check formatting
format:
    cargo fmt --all --check

# apply formatting
format-fix:
    cargo fmt --all

# lint the workspace or one crate
lint crate="":
    cargo clippy --locked {{ if crate == "" { "--workspace" } else { "--package " + quote(crate) } }} --all-targets --all-features -- -D warnings

# test the workspace or one crate with extra runtime checks (cargo-careful)
test crate="":
    cargo careful nextest run --locked {{ if crate == "" { "--workspace" } else { "--package " + quote(crate) } }} --all-targets --all-features --no-tests=pass
    cargo careful test --locked {{ if crate == "" { "--workspace" } else { "--package " + quote(crate) } }} --all-features --doc

# generate documentation, treating rustdoc warnings as errors
docs:
    RUSTDOCFLAGS="-D warnings" cargo doc --locked --workspace --no-deps --all-features

# check documentation and source spelling
spelling:
    typos --hidden

# quickly find unused dependencies without compiling
unused:
    cargo machete

# check dependency advisories, licenses, bans, and sources
audit:
    cargo deny --locked check

# audit GitHub Actions workflows for security issues
workflows:
    zizmor .github

# check library APIs for breaking changes since a baseline revision
semver baseline="origin/main":
    #!/usr/bin/env sh
    set -eu
    # --workspace skips unpublished crates, and crates new since the baseline
    # make it error, so select each library crate that exists at the baseline.
    set --
    for manifest in crates/*/Cargo.toml; do
        dir=${manifest%/Cargo.toml}
        if [ -f "$dir/src/lib.rs" ] && git cat-file -e {{quote(baseline)}}":$dir/src/lib.rs" 2>/dev/null; then
            set -- "$@" --package "$(sed -n 's/^name = "\(.*\)"$/\1/p' "$manifest" | head -n 1)"
        fi
    done
    if [ "$#" -gt 0 ]; then
        cargo semver-checks "$@" --baseline-rev {{quote(baseline)}}
    fi

# collect test coverage
coverage:
    cargo llvm-cov nextest --locked --workspace --all-targets --all-features

# benchmark the workspace or one crate
bench crate="":
    cargo bench --locked {{ if crate == "" { "--workspace" } else { "--package " + quote(crate) } }} --benches

# detect undefined behavior with Miri (slow; most useful once unsafe code exists)
miri:
    cargo miri nextest run --locked --workspace --lib --bins

# check that tests catch source changes (slow; results in mutants.out/)
mutants:
    cargo mutants --workspace --test-tool nextest --cargo-arg=--locked
