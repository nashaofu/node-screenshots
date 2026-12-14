#!/bin/sh
set -eu

# Use the container's native GCC instead of the N-API CLI's cross linker.
export CARGO_TARGET_AARCH64_UNKNOWN_LINUX_MUSL_LINKER=gcc

sh /build/scripts/linux/musl-build-common.sh aarch64-unknown-linux-musl
