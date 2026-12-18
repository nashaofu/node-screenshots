#!/bin/sh
set -eu

target="$1"

apk add --no-cache \
  build-base \
  clang \
  clang-dev \
  curl \
  dbus-dev \
  libgcc \
  libxcb \
  libxcb-dev \
  libxrandr-dev \
  mesa-dev \
  pipewire-dev \
  pkgconf \
  wayland-dev \
  wayland-libs-client

curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --default-toolchain stable
. "$HOME/.cargo/env"

corepack enable
pnpm install --frozen-lockfile

# Let host build scripts load libclang.so when N-API passes --target.
export RUSTC_WRAPPER=/build/scripts/linux/musl-rustc-wrapper.sh

pnpm build --target "$target"
