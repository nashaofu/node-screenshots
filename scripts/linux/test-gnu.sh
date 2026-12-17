#!/usr/bin/env bash
set -euo pipefail

sudo apt-get update
sudo apt-get install -y \
  libxcb1 libxrandr2 libdbus-1-3 libpipewire-0.3-0t64 libegl1 libgbm1 libwayland-client0 \
  openbox x11-utils xvfb xauth

xvfb-run --auto-servernum --server-args="-screen 0 1280x720x24" bash -e -c '
  openbox &
  trap "kill $! 2>/dev/null || true" EXIT
  if ! timeout 10s bash -c "until xprop -root _NET_CLIENT_LIST_STACKING | grep -Fq \"_NET_CLIENT_LIST_STACKING(WINDOW):\"; do sleep 0.1; done"; then
    echo "Timed out waiting for Openbox to initialize the X11 window list." >&2
    xprop -root _NET_CLIENT_LIST_STACKING >&2 || true
    exit 124
  fi
  echo "Openbox initialized the X11 window list."
  pnpm run test
  echo "Linux GNU binding tests passed."
'
