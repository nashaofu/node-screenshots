#!/bin/sh
set -eu

echo "Updating package lists and installing dependencies..."
apt-get update
apt-get install -y --no-install-recommends \
  curl \
  build-essential \
  pkg-config \
  libclang-dev \
  libxcb1-dev \
  libxrandr-dev \
  libdbus-1-dev \
  libegl-dev \
  libgbm-dev \
  libpipewire-0.3-dev \
  libwayland-dev

echo "Installing rust..."
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
. "$HOME/.cargo/env"

rustup target add loongarch64-unknown-linux-gnu

export CARGO_TARGET_LOONGARCH64_UNKNOWN_LINUX_GNU_LINKER=gcc

corepack enable
pnpm install --frozen-lockfile
pnpm build --target loongarch64-unknown-linux-gnu
