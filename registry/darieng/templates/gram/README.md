---
display_name: Gram Development
description: Build and test Gram in an Ubuntu Docker workspace with a persistent checkout.
icon: ../../../../.icons/gram.png
verified: false
tags: [gram, rust, docker]
---

# Gram Development

Provision a headless Ubuntu 22.04 Docker workspace for building and testing [Gram](https://codeberg.org/GramEditor/gram). Use the Coder terminal or SSH for Git, builds, and tests; use Coder Desktop File Sync to edit the source with a native editor on your own machine.

## Prerequisites

The Coder provisioner needs access to a Linux Docker daemon on the same architecture (`amd64` or `arm64`). The image and workspace agent use the provisioner's architecture. The provisioner and Docker host need access to the Coder and Terraform registries, Docker Hub, Ubuntu package mirrors, and Rustup. The workspace needs outbound access to Codeberg, Rust distribution servers, crates.io and the Git hosts used by Cargo dependencies, and GitHub for the WASI SDK. Plan for about 16 GB of RAM and enough disk for the Rust toolchain and build artifacts. File Sync requires Coder Desktop and a Coder deployment running v2.20.0 or later.

The Coder deployment must define an external authentication provider with ID `codeberg` that matches `codeberg.org`. Connect your Codeberg account in Coder before starting the workspace.

## Architecture

The Docker image contains Rustup and the native build dependencies from Gram's Ubuntu setup. The container is replaced on stop/start, while a Docker volume at `/home/coder` retains the checkout, Git configuration, toolchains, Cargo cache, and build output. There are no service containers or GUI processes.

The workspace clones the [darieng Gram fork](https://codeberg.org/darieng/gram) into `/home/coder/gram` on first start. Coder's Git credential helper supplies the linked Codeberg credentials for HTTPS Git operations; the template does not pass a token to the clone module. The template does not fetch, pull, compile, or test on subsequent starts. Git commit identity defaults to your Coder profile; set an override in workspace settings if needed. This configures authorship, not Codeberg credentials.

The Zed workspace button opens `/home/coder/gram` over Coder SSH. Connect with Coder Desktop or run `coder config-ssh` locally before using it.

## Build and test

From the workspace terminal, after the clone finishes:

```sh
cd ~/gram
git rev-parse HEAD
cargo --version
mkdir -p "$HOME/.cache/gram"
(cd "$HOME/.cache/gram" && sh "$HOME/gram/script/download-wasi-sdk.sh")
cargo build --locked -p gram
./script/dev.sh test
```

Record the commit printed by `git rev-parse HEAD` to reproduce the same source revision. Rustup reads `rust-toolchain.toml` from that checkout on first use. The upstream SDK script installs its own default version under `$CARGO_TARGET_DIR/wasi-sdk` (25.0 at the time of writing). Gram's test wrapper uses Nextest if already installed; otherwise it runs locked workspace tests with Cargo. If compilation exhausts memory, lower parallelism with `CARGO_BUILD_JOBS`.

## Edit and run the GUI locally

In [Coder Desktop File Sync](https://coder.com/docs/workspaces/desktop/desktop-connect-sync), add a sync from `/home/coder/gram` to a new empty local folder. Open the synced folder with your locally installed Gram. File Sync is bidirectional but excludes `.git`, so run Git commands in the workspace. Linux build artifacts stay outside the synced checkout.

File Sync copies files, not the GUI or the build environment. To test changes to Gram itself through its GUI, build and launch it on your local machine with the [upstream platform instructions](https://gram-editor.com/docs/development). Use a separate local Cargo target directory outside the synced folder to avoid syncing generated artifacts. The workspace does not provide a display server or GPU.
