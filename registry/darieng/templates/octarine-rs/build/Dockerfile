FROM ubuntu:24.04

RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      bash build-essential ca-certificates curl git \
      libfontconfig-dev libfreetype-dev libwayland-dev libxkbcommon-dev pkg-config procps \
    && rm -rf /var/lib/apt/lists/*

RUN useradd --create-home --shell /bin/bash coder

USER coder
ENV HOME=/home/coder \
    PATH=/home/coder/.cargo/bin:$PATH \
    CARGO_TARGET_DIR=/home/coder/.cache/octarine-rs/target
WORKDIR /home/coder

RUN curl --proto '=https' --tlsv1.2 -fsSL https://sh.rustup.rs -o /tmp/rustup-init.sh \
    && sh /tmp/rustup-init.sh -y --profile minimal --default-toolchain stable --no-modify-path \
    && rm /tmp/rustup-init.sh
