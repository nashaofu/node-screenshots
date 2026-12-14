#!/usr/bin/env bash
set -euo pipefail

sudo apt-get update
sudo apt-get install -y \
  libxcb1 libxrandr2 libdbus-1-3 libpipewire-0.3-0t64 libegl1 libgbm1 libwayland-client0 \
  openbox x11-utils xvfb xauth

xvfb-run --auto-servernum --server-args="-screen 0 1280x720x24" bash -e -c '
  openbox &
  trap "kill $!" EXIT
  timeout 10s bash -c "until xprop -root _NET_CLIENT_LIST_STACKING | grep -q =; do sleep 0.1; done"
  pnpm run test
'
