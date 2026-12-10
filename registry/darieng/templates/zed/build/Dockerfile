FROM ubuntu:24.04

# Zed's script/linux apt dependencies for Ubuntu 24.04, plus workspace bootstrap tools.
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install --yes --no-install-recommends \
    bash build-essential ca-certificates clang cmake curl elfutils gettext-base \
    git jq libasound2-dev libfontconfig-dev libgit2-dev libglib2.0-dev libsqlite3-dev \
    libssl-dev libstdc++-14-dev libva-dev libvulkan1 libwayland-dev libx11-xcb-dev \
    libxkbcommon-x11-dev libzstd-dev lld llvm musl-dev musl-tools openssh-client \
    pipewire pkg-config procps xdg-desktop-portal \
 && rm -rf /var/lib/apt/lists/*

RUN useradd --create-home --shell /bin/bash coder \
 && curl --proto '=https' --tlsv1.2 -fsSL -o /tmp/rustup-init.sh https://sh.rustup.rs \
 && CARGO_HOME=/opt/rustup sh /tmp/rustup-init.sh -y --profile minimal --default-toolchain none --no-modify-path \
 && rm /tmp/rustup-init.sh

# Keep Rustup proxies in the image so mounting the home volume doesn't hide them.
ENV HOME=/home/coder \
    PATH=/home/coder/.cargo/bin:/opt/rustup/bin:${PATH} \
    CARGO_TARGET_DIR=/home/coder/.cache/zed/cargo-target

USER coder
WORKDIR /home/coder
