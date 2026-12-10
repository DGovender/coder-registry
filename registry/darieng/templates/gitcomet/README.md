---
display_name: GitComet
description: Build and test GitComet in a Linux Docker workspace with a persistent home volume.
icon: ../../../../.icons/gitcomet.png
verified: false
tags: [docker, linux, rust, git]
---

# GitComet

Build and test [GitComet](https://github.com/Auto-Explore/GitComet) in an Ubuntu Docker workspace. Use Coder Desktop File Sync to bring source edits to your machine for local builds and GUI testing. The workspace does not run a desktop or expose a GUI app.

## Prerequisites

- A Coder provisioner with access to a Linux Docker daemon on the same architecture (`amd64` or `arm64`). GitComet's x86-64 builds require an `x86-64-v3` CPU. Allow enough memory and Docker storage for Rust builds and test artifacts.
- Network access to pull the base image and install Ubuntu packages, reach GitHub and Git LFS, and download the Rust toolchain and Cargo dependencies. The public upstream clone does not require GitHub authentication.
- For local GUI testing, a machine with Coder Desktop, a Coder deployment running v2.20.0 or later, and either a native GitComet installation or the [upstream build prerequisites](https://github.com/Auto-Explore/GitComet/blob/dev/CONTRIBUTING.md#getting-started) for your local OS.

## Architecture

The provisioner builds an Ubuntu 24.04 image with Rustup, Clang, Git LFS, native development libraries, and GitComet's pinned mold 3.0.0 linker. The container runs as the unprivileged `coder` user and is recreated on workspace starts. A Docker volume mounted at `/home/coder` preserves the checkout, toolchains, Cargo cache, and build outputs across stops and starts. Deleting the workspace removes its volume.

The Git Clone module checks out upstream `dev` into `~/gitcomet` with submodules, including the syntax test fixtures. It skips the clone when the checkout already exists. Git Config defaults to the workspace owner's Coder profile. Nothing compiles or runs GitComet on startup. To contribute, keep `origin` pointed at upstream and add your fork as a separate HTTPS remote. Authenticate with GitHub before pushing to the fork; the template does not configure push credentials.

## Build and test on Linux

Open a workspace terminal, connect with `coder ssh`, or use the Zed button to open `~/gitcomet` in your local Zed over Coder SSH. The button requires Coder Desktop or `coder config-ssh`; it does not launch GitComet. Run `rustup install` from the checkout to install the toolchain and components selected by `rust-toolchain.toml`. Linux build outputs and test reports are stored under `~/.cache/gitcomet` rather than in the source directory.

```bash
cd ~/gitcomet
rustup install
rustup show active-toolchain
mold --version
cargo build --locked

# Smoke-test the CLI without a display.
cargo run --locked -p gitcomet --no-default-features --features gix -- --help
```

Run the upstream test harness. The submodule command is also useful after switching branches or updating the checkout.

```bash
cd ~/gitcomet
git lfs version
git submodule update --init fixtures/syntax_test
python3 scripts/ci/install-nextest.py --bin-dir "$HOME/.local/bin"
python3 scripts/ci/run.py compile --context workspace
python3 scripts/ci/run.py test --context workspace
python3 scripts/ci/run.py doc --context workspace
```

Use `--context app` instead of `--context workspace` for a focused headless run. This covers Linux build and automated test work, not interactive rendering or every upstream CI lane.

## Test the GUI locally

1. Start the workspace and wait for Git Clone to finish. In [Coder Desktop File Sync](https://coder.com/docs/workspaces/desktop/desktop-connect-sync), add `/home/coder/gitcomet` as the remote path and choose a new, empty local directory. Do not select an existing local clone.
2. Work on source files in that synced folder. To try your changes in the GUI, build the synced source with your **local** toolchain and dependencies. From the synced directory, run `cargo run --locked -p gitcomet --bin gitcomet -- /path/to/local-test-repo`, replacing the last argument with the path to a separate local Git checkout. Keep local Cargo output outside the synced directory by setting `CARGO_TARGET_DIR` to an absolute path elsewhere before building.
3. Use that separate local checkout as the repository GitComet opens. File Sync excludes `.git`, so the synced source folder itself is not a Git working copy. Run Git commands for the project, including commits and pushes, in the workspace checkout.

File Sync transfers files, not windows, processes, or Git history. The workspace's Linux binary is not a substitute for a build targeting your local OS, and a prebuilt local GitComet only exercises the version installed on your machine.
