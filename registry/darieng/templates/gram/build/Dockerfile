FROM ubuntu:22.04

# Gram's script/linux.sh apt dependencies for Ubuntu 22.04, plus bootstrap tools.
RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      build-essential \
      ca-certificates \
      clang \
      cmake \
      curl \
      elfutils \
      gettext-base \
      git \
      jq \
      libfontconfig-dev \
      libsqlite3-dev \
      libssl-dev \
      libstdc++-12-dev \
      libvulkan1 \
      libwayland-dev \
      libx11-xcb-dev \
      libxkbcommon-x11-dev \
      libzstd-dev \
      mold \
      musl-dev \
      musl-tools \
      pkg-config \
      xz-utils \
    && rm -rf /var/lib/apt/lists/*

RUN useradd --create-home --shell /bin/bash coder \
    && curl --proto '=https' --tlsv1.2 -fsSL https://sh.rustup.rs -o /tmp/rustup-init.sh \
    && CARGO_HOME=/opt/rustup sh /tmp/rustup-init.sh -y --default-toolchain none --no-modify-path \
    && rm /tmp/rustup-init.sh

# Keep the proxies in the image and the toolchains, crate cache, and build output in the volume.
ENV HOME=/home/coder \
    PATH=/home/coder/.cargo/bin:/opt/rustup/bin:$PATH \
    CARGO_TARGET_DIR=/home/coder/.cache/gram/target \
    CC=clang \
    CXX=clang++ \
    CC_x86_64_unknown_linux_musl=musl-gcc

USER coder
WORKDIR /home/coder
