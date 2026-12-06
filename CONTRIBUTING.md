# Contributing

Thank you for your interest in contributing! This document provides guidelines and instructions for contributing.

## Code of Conduct

By participating in this project, you agree to abide by our Code of Conduct (see `CODE_OF_CONDUCT.md`).

## Getting Started

### Prerequisites

- [rustup](https://rustup.rs/), Git, and [`just`](https://github.com/casey/just)
- Run `just setup` to install the pinned toolchain and tools

## Development Workflow

### Making Changes

1. Write your code following our style guidelines
2. Add tests for new functionality
3. Ensure all tests pass
4. Ensure all lints pass
5. Format your code properly to Rust guidelines
6. Update documentation if needed

### Committing Changes

Write clear, descriptive commit messages using [Conventional Commits](https://www.conventionalcommits.org):

```
<type>[optional scope][! breaking change]: <description> (#[optional issue])

[optional body]

[optional footer(s)]
```

Types: `feat`, `fix`, `build`, `chore`, `ci`, `docs`, `style`, `refactor`, `perf`, `test`

## Code Style Guidelines

### Rust Style

Run `just check` before opening a pull request; it runs the same checks as CI.
Use `just format-fix` to apply formatting. `just lint`, `just test`, and
`just work` accept a crate name to focus on one crate.

The lint policy in `Cargo.toml` applies through `[lints] workspace = true` in
every crate; crates created with `just create-crate` include it.

| Checks | Purpose |
| --- | --- |
| Rust safety, future compatibility, and idiom lints | Reject unsafe code by default, ignored must-use values, immediately dropped locks, and obsolete idioms |
| Clippy `all` and `pedantic` | Cover correctness, suspicious operations, performance, readability, casts, and API conventions |
| Clippy `cargo` | Check manifest and feature conventions; publication metadata and duplicate transitive versions are exempt |
| Selected restriction lints | Catch discarded futures/errors, accidental process exits, forgotten resources, and undocumented unsafe exceptions |
| Selected nursery lints | Catch suspicious lock lifetimes, mutable pointer casts, unused collections, excessive future sizes, and needless work |
| Rustdoc | Check links, HTML, code-block syntax, and formatting mistakes |

We select individual restriction and nursery lints. The restriction group has
conflicting rules, while nursery rules are still under development; neither is
enabled wholesale. See [Clippy's guidance](https://doc.rust-lang.org/clippy/usage.html).
The lists in `Cargo.toml` document the selected checks and deliberate exceptions.

Keep errors explicit in the library and process I/O in the binary. Ordinary
arithmetic, numeric indexing, division, and loops are allowed; choose checked
operations where input can exceed valid bounds. String slicing is checked more
strictly because byte offsets can split UTF-8 characters. We do not enforce source
item ordering, ban all `as` casts, require every public item to have documentation,
or require every returned value to be consumed.
Prefer a narrowly scoped `#[expect(..., reason = "...")]` for a justified lint
exception. Unfulfilled expectations fail checks so stale exceptions get removed.
Tests may use `expect`/`unwrap` for setup failures, as configured in `clippy.toml`.
Public APIs should include error behavior and executable documentation examples.

- Follow the official [Rust Style Guide](https://doc.rust-lang.org/nightly/style-guide/)
- Check formatting (`just format`); apply formatting with `just format-fix`
- Pass all lints (`just lint`)
- Write idiomatic Rust code

### Documentation

- Document all public APIs with `///` doc comments
- Include examples in documentation where appropriate
- Keep README.md up to date
- Document non-obvious code with inline comments

### Testing

- Write unit tests for all new functionality
- Maintain or improve code coverage
- Include integration tests for major features
- Test edge cases and error conditions

## Workspace Structure

This project uses a Cargo workspace. Every directory in `crates/` is a member.
Create new crates with `just create-crate <name>`, which copies
`crate-template/` into `crates/<name>` with workspace lints, shared package
metadata, tests, and a benchmark already configured. Use workspace dependencies where appropriate. Crates are versioned
and released independently by release-plz.

## Pull Requests

1. Use the following title format: `<type>: (#issue) short description`
2. Complete the PR description template

## Review Process

1. All PRs require at least one approval
2. CI checks must pass
3. Code coverage should not decrease significantly
4. Breaking changes require discussion and documentation

---

Thank you for contributing!
