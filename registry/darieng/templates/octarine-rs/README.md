---
display_name: Octarine RS Development
description: Build and test octarine-rs in a headless Ubuntu Docker workspace with a persistent checkout.
icon: ../../../../.icons/octarine-rs.svg
verified: false
tags: [docker, linux, rust]
---

# Octarine RS Development

Build and test the private `octarine-rs` Rust workspace in a headless Ubuntu 24.04 Docker container. Use the Coder terminal or SSH for builds and tests, or open the checkout in Zed over SSH.

## Prerequisites

- A Coder provisioner with access to a Linux Docker daemon on the **same architecture** (`amd64` or `arm64`). The image and agent both match the provisioner. Allow enough memory and Docker storage for GPUI builds.
- Network access to the Terraform and Coder registries, Docker Hub, Ubuntu package mirrors, Rustup and the Rust distribution servers, GitHub, and crates.io.
- A Coder GitHub External Auth provider with ID `github` configured for `github.com`. Link a GitHub account that can access `DGovender/octarine-rs` before starting the workspace.
- For the Zed launcher, install Zed locally and connect with Coder Desktop or run `coder config-ssh` locally.

## Architecture

The provisioner builds an Ubuntu 24.04 image with stable Rust from Rustup and the native development libraries for GPUI's Wayland backend. The locked Linux dependency graph requires Rust 1.92 or later. The container runs as the unprivileged `coder` user and is recreated on restart. Its `/home/coder` Docker volume preserves the checkout, Rust toolchains, and Cargo cache; build artifacts go in `~/.cache/octarine-rs/target` rather than the checkout. Deleting the workspace removes its volume.

Git Clone checks out `main` over HTTPS into `~/octarine-rs` on first start and leaves an existing checkout alone. Coder's Git credential helper handles authentication; the template does not inject a GitHub token or SSH key. Git Config sets commit authorship from your Coder profile by default. Nothing compiles or runs the project on startup. No application secrets, sidecars, or open application ports are needed.

## Build and test

From the workspace terminal after Git Clone finishes:

```sh
cd ~/octarine-rs
rustc --version
cargo build --locked --workspace
cargo test --locked --workspace
```

For a faster check that skips GPUI compilation, run `cargo test --locked -p core -p cli`. The workspace test command compiles the GUI crate but does not launch the desktop app.

## Test the GUI locally

With [Coder Desktop File Sync](https://coder.com/docs/workspaces/desktop/desktop-connect-sync), sync `/home/coder/octarine-rs` to a **new, empty local folder**. File Sync is bidirectional but excludes `.git`; run Git commands in the workspace. Sync the checkout only, not personal notes or reference-product data.

From the synced folder, use your **local** Rust toolchain and native GPUI dependencies to run `cargo run --locked -p app`. Set `CARGO_TARGET_DIR` to an absolute path outside the synced folder before building locally. On Linux, the app needs a Wayland session and working graphics drivers. File Sync transfers source files, not windows or running processes; the workspace provides neither a display server nor a GPU.
