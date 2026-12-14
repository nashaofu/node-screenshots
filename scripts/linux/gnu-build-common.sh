#!/bin/sh
set -eu

target="$1"

export DEBIAN_FRONTEND=noninteractive
sed -i \
  -e 's|deb.debian.org/debian|archive.debian.org/debian|g' \
  -e 's|security.debian.org/debian-security|archive.debian.org/debian-security|g' \
  /etc/apt/sources.list
printf 'Acquire::Check-Valid-Until "false";\n' > /etc/apt/apt.conf.d/99archive

printf 'deb http://archive.debian.org/debian bullseye-backports main\n' \
  > /etc/apt/sources.list.d/bullseye-backports.list

apt-get update
apt-get install -y --no-install-recommends \
  -t bullseye-backports \
  libpipewire-0.3-dev

apt-get install -y --no-install-recommends \
  build-essential \
  clang \
  curl \
  libclang-dev \
  libdbus-1-dev \
  libegl-dev \
  libgbm-dev \
  libpipewire-0.3-dev \
  libwayland-dev \
  libxcb1-dev \
  libxrandr-dev \
  pkg-config
rm -rf /var/lib/apt/lists/*

curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --default-toolchain stable
. "$HOME/.cargo/env"
rustup target add "$target"

corepack enable
pnpm install --frozen-lockfile
pnpm build --target "$target"
