#!/bin/sh
# Checks that the _screenshot field becomes the first definition of an app in
# review-traverse (both directions) and a plain, size-limited figure in the
# favorites outline.
set -u
here=$(cd "$(dirname "$0")/.." && pwd)
ruby_bin="$HOME/mise/installs/ruby/4.0.2/bin/ruby"
fixture="$here/test/fixtures/screenshots.opml"
md=$(mktemp)
opml2=$(mktemp)
md2=$(mktemp)
html=$(mktemp)
trap 'rm -f "$md" "$opml2" "$md2" "$html"' EXIT

"$ruby_bin" -x "$here/review-traverse" opml2md "$fixture" "$md" >/dev/null || { echo "FAIL: opml2md exited non-zero"; exit 1; }
"$ruby_bin" -x "$here/review-traverse" md2opml "$md" "$opml2" >/dev/null || { echo "FAIL: md2opml exited non-zero"; exit 1; }
"$ruby_bin" -x "$here/review-traverse" opml2md "$opml2" "$md2" >/dev/null || { echo "FAIL: second opml2md exited non-zero"; exit 1; }
"$ruby_bin" -x "$here/review-outline" "$fixture" "$html" >/dev/null || { echo "FAIL: review-outline exited non-zero"; exit 1; }

fail=0
check() {
  if "$@"; then echo "ok   $DESC"; else echo "FAIL $DESC"; fail=1; fi
}
has() { grep -q -F -- "$2" "$1"; }
lacks() { ! grep -q -F -- "$2" "$1"; }
# $2 appears on an earlier line than $3
before() {
  a=$(grep -n -F -- "$2" "$1" | head -1 | cut -d: -f1)
  b=$(grep -n -F -- "$3" "$1" | head -1 | cut -d: -f1)
  [ -n "$a" ] && [ -n "$b" ] && [ "$a" -lt "$b" ]
}

DESC="app screenshot is a definition"
check has "$md" ': {% img aligncenter /uploads/2026/11/alpha-800.jpg 800 461 "Alpha window" %}'
DESC="app screenshot comes before its prose"
check before "$md" 'alpha-800.jpg' ': Alpha prose paragraph.'
DESC="screenshot on a paragraph node moves to the app's first definition"
check before "$md" 'beta-800.jpg' ': Beta prose paragraph.'
DESC="paragraph text still written once"
[ "$(grep -c -F 'Beta prose paragraph.' "$md")" = 1 ] && echo "ok   $DESC" || { echo "FAIL $DESC"; fail=1; }
DESC="app without screenshot gets none"
check lacks "$md" 'gamma-800'
DESC="md2opml restores _screenshot on the app"
check has "$opml2" '_screenshot="{% img aligncenter /uploads/2026/11/alpha-800.jpg 800 461 &quot;Alpha window&quot; %}"'
DESC="md2opml keeps the screenshot out of the prose"
check lacks "$opml2" 'text="{% img'
DESC="round trip is stable"
check cmp -s "$md" "$md2"

DESC="outline shows a plain img with size and alt"
check has "$html" '<img src="/uploads/2026/11/alpha-800.jpg" width="800" height="461" alt="Alpha window"'
DESC="outline uses the alt text when the tag has one"
check has "$html" 'alt="Beta alt text"'
DESC="outline shows the title as a caption"
check has "$html" '<figcaption>Beta view</figcaption>'
DESC="outline keeps no Liquid img tag"
check lacks "$html" '{% img'
DESC="outline screenshot comes before the prose"
check before "$html" 'alpha-800.jpg' 'Alpha prose paragraph.'
DESC="outline paragraph-level screenshot comes before the prose"
check before "$html" 'beta-800.jpg' 'Beta prose paragraph.'

exit $fail
