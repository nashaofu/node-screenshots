#!/bin/sh
set -eu

apk add --no-cache \
  libgcc libxcb libxrandr dbus-libs pipewire-libs mesa-egl mesa-gbm wayland-libs-client \
  openbox xprop xvfb-run xauth

npm install -g pnpm

xvfb-run --auto-servernum --server-args="-screen 0 1280x720x24" sh -ec '
  openbox &
  trap "kill $! 2>/dev/null || true" EXIT
  if ! timeout 10s sh -c "until xprop -root _NET_CLIENT_LIST_STACKING | grep -Fq \"_NET_CLIENT_LIST_STACKING(WINDOW):\"; do sleep 0.1; done"; then
    echo "Timed out waiting for Openbox to initialize the X11 window list." >&2
    xprop -root _NET_CLIENT_LIST_STACKING >&2 || true
    exit 124
  fi
  echo "Openbox initialized the X11 window list."
  pnpm run test
  echo "Linux musl binding tests passed."
'
