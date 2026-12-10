---
display_name: Zed Development
description: Build and test Zed in a headless Ubuntu Docker workspace with a persistent checkout.
icon: ../../../../.icons/zed-editor.png
verified: false
tags: [zed, rust, docker]
---

# Zed Development

Build and test [Zed](https://github.com/zed-industries/zed) in a headless Ubuntu 24.04 Docker workspace. Use the Coder terminal or SSH for Linux builds and tests, and Coder Desktop File Sync to test changes in a native GUI on your machine.

## Prerequisites

- A Coder provisioner with access to a Linux Docker daemon on the same architecture (`arm64` or `amd64`). Both the image and the Coder agent match the provisioner's architecture.
- Network access to the Coder and Terraform registries, Docker Hub, Ubuntu mirrors, GitHub, Rustup and Rust distribution servers, crates.io, and any Git hosts used by Cargo dependencies. The public Zed clone requires no GitHub OAuth or other Git credentials.
- Enough memory and persistent storage for the Rust toolchain, Cargo cache, and build artifacts. For File Sync, use Coder Desktop with a Coder deployment running v2.20.0 or later.

## Architecture

The image installs the Ubuntu 24.04 packages from upstream's [`script/linux`](https://github.com/zed-industries/zed/blob/main/script/linux), including Clang, LLD, the C++ toolchain, and the Linux graphics and audio libraries, plus workspace tools and Rustup. Rustup's launchers are in the image; the build setup below installs the toolchain selected by the checkout's `rust-toolchain.toml`.

The container runs as the unprivileged `coder` user and is replaced on stop/start. A Docker volume at `/home/coder` retains the checkout, Git configuration, toolchains, Cargo cache, and build outputs. The Git Clone module checks out upstream `main` into `/home/coder/zed` on first start and skips an existing checkout. Branches that exist only in another local checkout are not included. Git Config defaults commit authorship to your Coder profile; it does not configure push credentials. Add your own fork as a separate remote and authenticate before pushing if needed.

The workspace does not start sidecars, compile or test Zed on startup, or provide a desktop session. The **Zed** workspace button opens the checkout over SSH in an already-installed local Zed. [Configure Coder SSH](https://coder.com/docs/workspaces/workspace-access/zed) with Coder Desktop or `coder config-ssh` before using it. The button does not launch a build of the workspace source.

## Build and test on Linux

After the clone finishes, run these commands in the workspace terminal:

```sh
cd ~/zed
git rev-parse HEAD
rustup toolchain install
rustup show active-toolchain
cargo build --locked -p zed -p cli
cargo test --locked -p gpui --lib
```

Record the commit SHA to reproduce the same checkout. Cargo output stays in `~/.cache/zed/cargo-target`, outside the synced source. If compilation exhausts memory, lower parallelism with `CARGO_BUILD_JOBS`.

### Optional: WASI and broader tests

For extension grammar work or CI-style testing, install the checkout's version of the external [WASI SDK](https://zed.dev/docs/extensions/developing-extensions). Its installer uses `./target/wasi-sdk` relative to the working directory, not `CARGO_TARGET_DIR`, so run it from the cache directory:

```sh
mkdir -p "$HOME/.cache/zed"
(cd "$HOME/.cache/zed" && bash "$HOME/zed/script/download-wasi-sdk")
export WASI_SDK_PATH="$HOME/.cache/zed/target/wasi-sdk"
```

Upstream's [Linux development guide](https://zed.dev/docs/development/linux) documents `cargo test --workspace`. For CI-style coverage, separately install Node.js 24 and Cargo Nextest, set up PostgreSQL 15 for collaboration tests, and consult the [upstream workflow](https://github.com/zed-industries/zed/blob/main/.github/workflows/run_tests.yml) for the test environment. From `~/zed`, the CI-style commands are:

```sh
cargo nextest run --locked --workspace --no-fail-fast --no-tests=warn
cargo test --locked --workspace --doc --no-fail-fast
```

## Test the GUI locally

1. In [Coder Desktop File Sync](https://coder.com/docs/workspaces/desktop/desktop-connect-sync), sync `/home/coder/zed` to a **new, empty local directory**, not an existing clone. Sync is bidirectional but excludes `.git`; use the workspace checkout for Git commands.
2. Build and run the synced source on your machine using the upstream [Linux](https://zed.dev/docs/development/linux), [macOS](https://zed.dev/docs/development/macos), or [Windows](https://zed.dev/docs/development/windows) prerequisites. Set your local `CARGO_TARGET_DIR` to an absolute path outside the synced directory. Run `cargo run --locked -p zed --bin zed` from the synced source to exercise your changes.
3. On Linux, use a Wayland or X11 session and a working [Vulkan driver](https://zed.dev/docs/linux#vulkan). File Sync transfers source files, not the GUI or toolchain. An installed release of Zed won't exercise your changes, and the container's Linux binary isn't a substitute for a native build.
