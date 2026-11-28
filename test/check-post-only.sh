#!/bin/sh
# Checks that paragraphs marked {:.post-only} stay out of the favorites outline.
set -u
here=$(cd "$(dirname "$0")/.." && pwd)
ruby_bin="$HOME/mise/installs/ruby/4.0.2/bin/ruby"
out=$(mktemp)
trap 'rm -f "$out"' EXIT

"$ruby_bin" -x "$here/review-outline" "$here/test/fixtures/post-only.opml" "$out" >/dev/null || { echo "FAIL: review-outline exited non-zero"; exit 1; }

fail=0
present() {
  if grep -q -- "$2" "$out"; then
    echo "ok   $1"
  else
    echo "FAIL $1"
    fail=1
  fi
}
absent() {
  if grep -q -- "$2" "$out"; then
    echo "FAIL $1"
    fail=1
  else
    echo "ok   $1"
  fi
}

present "section intro paragraph kept" 'Visible section intro'
absent "marked section blockquote removed" 'Long form only quote'
present "app paragraph kept" 'Visible app paragraph'
absent "marked app blockquote removed" 'Post only app note'
absent "marked child text removed" 'Post only child text'
present "combined-class paragraph text kept" 'Visible combined paragraph'
absent "post-only with other classes removed" 'Post only combined note'
present "underscore-spelled paragraph text kept" 'Visible underscore paragraph'
absent "post_only spelling removed" 'Post only underscore note'
absent "marker text never rendered" 'post-only'
absent "underscore marker text never rendered" 'post_only'

exit $fail
