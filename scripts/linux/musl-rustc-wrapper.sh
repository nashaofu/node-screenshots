#!/bin/sh
set -eu

rustc="$1"
shift

case " $* " in
  *" --crate-name build_script_build "*|*" --crate-type proc-macro "*)
    set -- "$@" -C target-feature=-crt-static
    ;;
esac

exec "$rustc" "$@"
