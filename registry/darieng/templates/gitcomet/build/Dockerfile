FROM ubuntu:24.04

RUN apt-get update \
 && apt-get install --yes --no-install-recommends \
    bash build-essential ca-certificates clang curl fontconfig fonts-dejavu-core \
    git git-lfs libegl1 libfontconfig1-dev libfreetype6-dev libssl-dev libvulkan1 \
    libwayland-client0 libwayland-egl1 libxcb1-dev libxkbcommon-dev \
    libxkbcommon-x11-dev openssh-client pkg-config procps python3 \
 && rm -rf /var/lib/apt/lists/* \
 && git lfs install --system --skip-repo

# Use GitComet's checksum-pinned installer rather than the distro's mold package.
RUN curl --proto '=https' -fsSL -o /tmp/install-mold.py \
    https://raw.githubusercontent.com/Auto-Explore/GitComet/583eece3d4759b7078eecfffbcb767f7b218c04c/scripts/install-mold.py \
 && echo 'a85a900089377e06117d0972674d2bd0f76c6dc775c98e72c5a77a2c49f0cec6  /tmp/install-mold.py' | sha256sum --check \
 && python3 /tmp/install-mold.py --bin-dir /usr/local/bin \
 && rm /tmp/install-mold.py

RUN useradd --create-home --shell /bin/bash coder
USER coder
ENV HOME=/home/coder
ENV PATH=/home/coder/.cargo/bin:/home/coder/.local/bin:${PATH}
# Keep Linux artifacts and CI reports out of the directory synced to the desktop.
ENV CARGO_TARGET_DIR=/home/coder/.cache/gitcomet/target \
    GITCOMET_CI_REPORT_DIR=/home/coder/.cache/gitcomet/ci-reports
WORKDIR /home/coder

RUN curl --proto '=https' --tlsv1.2 -fsSL -o /tmp/rustup-init.sh https://sh.rustup.rs \
 && sh /tmp/rustup-init.sh -y --profile minimal --default-toolchain none --no-modify-path \
 && rm /tmp/rustup-init.sh
