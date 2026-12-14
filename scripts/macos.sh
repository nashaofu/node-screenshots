#!/usr/bin/env bash
set -euo pipefail

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "This script must run on macOS." >&2
  exit 1
fi

targets=(
  x86_64-apple-darwin
  aarch64-apple-darwin
)

for target in "${targets[@]}"; do
  echo "Building macOS target: $target"
  rustup target add "$target"
  pnpm build --target "$target"
done
