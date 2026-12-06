# Rust Workspace Github Template

A template for Rust workspaces hosted on GitHub.

## Features

- [`just`](https://github.com/casey/just) recipes for everything; `just check` runs exactly what CI runs
- New crates generated from `crate-template/` with [`cargo-generate`](https://github.com/cargo-generate/cargo-generate)
- Pinned nightly toolchain, so every test run uses [`cargo-careful`](https://github.com/RalfJung/cargo-careful)
  extra runtime checks and [Miri](https://github.com/rust-lang/miri) is always available
- Tests with [`nextest`](https://nexte.st), coverage with [`cargo-llvm-cov`](https://github.com/taiki-e/cargo-llvm-cov),
  mutation testing with [`cargo-mutants`](https://mutants.rs/), benchmarks with [`divan`](https://docs.rs/divan)
- Strict workspace-wide lints (`Cargo.toml`)
- Dependency policy with [`cargo-deny`](https://github.com/EmbarkStudios/cargo-deny) (`deny.toml`) and
  unused dependency detection with [`cargo-machete`](https://github.com/bnjbvr/cargo-machete)
- Spelling with [`typos`](https://github.com/crate-ci/typos) and workflow auditing with [`zizmor`](https://github.com/zizmorcore/zizmor)
- Watch mode with [`bacon`](https://dystroy.org/bacon/)
- [Conventional Commits](https://www.conventionalcommits.org) PR titles and releases with [`release-plz`](https://github.com/release-plz/release-plz)
- Dependabot, `CODEOWNERS`, issue/PR templates, security policy, code of conduct, and contributing guidelines

Assumes `main` is the default branch.

## Getting started

```sh
just setup                  # install the pinned toolchain and cargo tools
just                        # list available recipes
just check                  # run everything CI runs
just work example           # watch one crate (c: clippy, n: tests)
```

`just setup` uses [`cargo-binstall`](https://github.com/cargo-bins/cargo-binstall)
for prebuilt binaries when it is installed, and falls back to `cargo install`.
Tool versions are pinned in the `justfile`; CI installs the same ones.

`just lint`, `just test`, and `just bench` take an optional crate name.
`just coverage`, `just miri`, `just mutants`, and `just semver` are not part
of `just check`. CI runs `just check` on Linux, macOS, and Windows.

## Workspace layout

| Location | Responsibility |
| --- | --- |
| `crates/` | Workspace crates; every directory here is a member |
| `crate-template/` | Template used by `just create-crate <name>` |
| `crates/example/` | Example generated from the template; replace it |

A generated crate has a library (`src/lib.rs`), a binary named after the
package (`src/main.rs`), an integration test of the binary (`tests/cli.rs`),
and a benchmark (`benches/benchmarks.rs`). Delete `src/main.rs` and
`tests/cli.rs` for a library-only crate. Edit `crate-template/` to change what
new crates start with.

The toolchain is a pinned nightly in `rust-toolchain.toml`; update the date
deliberately and fix any new lints in the same change.

## After creating a repository from this template

1. Install [rustup](https://rustup.rs/) and `just`, then run `just setup`.
2. Replace `@scmeek` in `.github/CODEOWNERS`.
3. Create your crates and remove the example:

   ```sh
   just create-crate weather-station
   git rm -r crates/example
   cargo update --workspace
   ```

4. Update `description` and `repository` in the root `Cargo.toml`, the
   project name in `crate-template/README.md`, and `LICENSE`.
5. Update or replace this `README.md`, and review `CONTRIBUTING.md`,
   `CODE_OF_CONDUCT.md`, `SECURITY.md`, and `.github/ISSUE_TEMPLATE/`.
6. Releases: release-plz versions each crate independently, tags
   `<crate>-v<version>`, and writes a `CHANGELOG.md` per crate. Crates are not
   published to crates.io (`git_only = true` in `release-plz.toml`). Add a
   `RELEASE_PLZ_TOKEN` secret with Contents and Pull requests read/write access
   so release PRs trigger CI ([details](https://release-plz.dev/docs/github/token)).
7. Docs (optional): `documentation-generate.yml` publishes rustdoc to a
   `gh-pages` branch. Point Settings → Pages at that branch, or delete the workflow.
8. GitHub settings:
   - Pull requests: allow only squash merging, with the PR title as the commit
     message; automatically delete head branches.
   - Default branch ruleset: require a pull request, code owner review, linear
     history, up-to-date branches, and these status checks: **Check
     (ubuntu-latest)**, **Check (macos-latest)**, **Check (windows-latest)**,
     **Validate PR title**, and **Breaking changes marked**.
   - Actions → General: keep the default token read-only and allow GitHub
     Actions to create and approve pull requests.

## Pull requests and releases

PRs are squash-merged, so each PR title becomes the commit on `main` that
release-plz reads, and must follow Conventional Commits (for example
`feat(parser): add streaming mode` or `fix!: change output format`). The **PR
title** workflow checks it, and also the commit message on single-commit PRs,
since GitHub suggests that message instead of the title when squashing.

The same workflow runs `just semver` against the PR's base commit and fails if
a library API breaks while the title lacks `!` (for example `feat!: ...`), so
breaking changes are labeled in the changelog. Run `just semver` locally to
check against `origin/main`. Release-plz also runs these checks when preparing
a release and bumps the major version for breaking changes.
