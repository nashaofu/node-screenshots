#!/usr/bin/env bash
set -euo pipefail

sdk_version="7.0"
archive="ohos-sdk-windows_linux-public.tar.gz"
archive_url="https://repo.huaweicloud.com/harmonyos/os/${sdk_version}-Release/$archive"

download_dir="$(mktemp -d)"
sdk_root="$HOME/.openharmony-sdk/${sdk_version}"

rm -rf "$sdk_root"
mkdir -p "$sdk_root"
curl -fsSL "$archive_url.sha256" -o "$download_dir/$archive.sha256"
checksum=$(<"$download_dir/$archive.sha256")
if [[ "$checksum" =~ ^[[:xdigit:]]{64}[[:space:]]*$ ]]; then
  printf '%s  %s\n' "${checksum:0:64}" "$archive" > "$download_dir/$archive.sha256"
elif [[ ! "$checksum" =~ ^[[:xdigit:]]{64}\ [\ \*]"$archive"$ ]]; then
  echo "Invalid SHA-256 file: $archive_url.sha256" >&2
  exit 1
fi
curl -fL "$archive_url" -o "$download_dir/$archive"
(cd "$download_dir" && sha256sum --check "$archive.sha256")
tar -xzf "$download_dir/$archive" -C "$download_dir" --wildcards 'ohos-sdk/linux/native-linux-x64-*.zip'
unzip -oq "$download_dir"/ohos-sdk/linux/native-linux-x64-*.zip -d "$sdk_root"

export OHOS_SDK_PATH="$sdk_root"

targets=(
  aarch64-unknown-linux-ohos
  x86_64-unknown-linux-ohos
  armv7-unknown-linux-ohos
)

for target in "${targets[@]}"; do
  echo "Building OpenHarmony target: $target"
  rustup target add "$target"
  pnpm build --target "$target"
done

