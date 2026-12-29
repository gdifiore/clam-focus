#!/bin/bash
set -euo pipefail
stage=$(mktemp -d)
trap 'rm -rf -- "$stage"' EXIT
export HOME="$stage/home with spaces"
mkdir -p "$HOME/Downloads"
make install PREFIX=/usr DESTDIR="$stage"
(
  cd "$stage"
  export PATH="$stage/usr/bin:$PATH"
  clam-focus --list > targets
  grep -Fxq "$(printf '%q' "$HOME/Downloads")" targets
  clam-focus.sh --list > /dev/null
  status=0
  clam-focus --invalid 2>/dev/null || status=$?
  test "$status" = 2
  test -s usr/share/man/man1/clam-focus.sh.1
)
make uninstall PREFIX=/usr DESTDIR="$stage"
test -z "$(find "$stage/usr" ! -type d -print -quit)"
