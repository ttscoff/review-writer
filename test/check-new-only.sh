#!/bin/sh
# Checks the generated favorites outline for the new-only filter.
set -u
here=$(cd "$(dirname "$0")/.." && pwd)
ruby_bin="$HOME/mise/installs/ruby/4.0.2/bin/ruby"
out=$(mktemp)
trap 'rm -f "$out"' EXIT

"$ruby_bin" -x "$here/review-outline" "$here/test/fixtures/new-only.opml" "$out" >/dev/null || { echo "FAIL: review-outline exited non-zero"; exit 1; }

fail=0
check() {
  if grep -q -- "$2" "$out"; then
    echo "ok   $1"
  else
    echo "FAIL $1"
    fail=1
  fi
}

check "toggle button present" 'class="fav-new-toggle"'
check "writing category new count is 1" 'data-cat="writing"[^>]*data-new-count="1"'
check "writing category total is 2" 'data-cat="writing"[^>]*data-total="2"'
check "utilities category new count is 0" 'data-cat="utilities"[^>]*data-new-count="0"'
check "app rows rendered" 'class="fav-app-row"'

if grep -B1 'data-app="alpha"' "$out" | grep -q 'class="fav-app-row" data-new="1"'; then
  echo "ok   newcomer row has data-new=1"
else
  echo "FAIL newcomer row has data-new=1"
  fail=1
fi

if grep -B1 'data-app="beta"' "$out" | grep -q 'class="fav-app-row">' && ! grep -B1 'data-app="beta"' "$out" | grep -q 'data-new='; then
  echo "ok   non-newcomer row omits data-new"
else
  echo "FAIL non-newcomer row omits data-new"
  fail=1
fi

exit $fail
