#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd -- "${SCRIPT_DIR}/../.." && pwd)"

declare -Ar targets=(
  [x86_64-unknown-linux-gnu]="node:20-bullseye linux/amd64"
  [aarch64-unknown-linux-gnu]="node:20-bullseye linux/arm64"
  [x86_64-unknown-linux-musl]="node:20-alpine linux/amd64"
  [aarch64-unknown-linux-musl]="node:20-alpine linux/arm64"
  [loongarch64-unknown-linux-gnu]="ghcr.io/loong64/node:20-trixie linux/loong64"
)

# Validate every target before starting Docker.
for target in "$@"; do
  if [[ -z ${target} || -z ${targets["${target}"]:-} ]]; then
    printf 'Unsupported Linux target: %s\n' "${target}" >&2
    exit 1
  fi
done

for target in "$@"; do
  read -r image platform <<<"${targets["${target}"]}"

  printf '\n\033[1;36m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m\n'
  printf '\033[1;36m🔨 Building %-42s\033[0m\n' "${target}"
  printf '\033[1;36m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m\n'

  docker run --rm \
    --platform "${platform}" \
    --volume "${ROOT_DIR}:/build" \
    --workdir /build \
    "${image}" \
    sh "/build/scripts/linux/${target}.sh"

  printf '\n\033[1;32m✅ Build succeeded: %s\033[0m\n\n' "${target}"
done
