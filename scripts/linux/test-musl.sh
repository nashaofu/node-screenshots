#!/bin/sh
set -eu

apk add --no-cache \
  libgcc libxcb libxrandr dbus-libs pipewire-libs mesa-egl mesa-gbm wayland-libs-client \
  openbox xprop xvfb-run xauth

npm install -g pnpm

xvfb-run --auto-servernum --server-args="-screen 0 1280x720x24" sh -ec '
  openbox &
  trap "kill $!" EXIT
  timeout 10s sh -c "until xprop -root _NET_CLIENT_LIST_STACKING | grep -q =; do sleep 0.1; done"
  pnpm run test
'
