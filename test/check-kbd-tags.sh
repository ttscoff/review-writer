#!/bin/sh
# Checks that ~/scripts/marked-jekyll renders {% kbd %} tags like Jekyll's
# kbd_tag.rb while leaving inline and fenced code untouched.
set -u
here=$(cd "$(dirname "$0")/.." && pwd)
jekyll="$HOME/scripts/marked-jekyll"
out=$(mktemp)
trap 'rm -f "$out"' EXIT

"$jekyll" < "$here/test/fixtures/kbd-tags.md" > "$out" || { echo "FAIL: marked-jekyll exited non-zero"; exit 1; }

fail=0
present() {
  if grep -qF -- "$2" "$out"; then
    echo "ok   $1"
  else
    echo "FAIL $1"
    fail=1
  fi
}

present "single modifier renders" '<span class="keycombo separated" title="Option"><kbd class="mod symbol">&#8997;</kbd></span>'
present "cmd ? renders" '<span class="keycombo separated" title="Command-?"><kbd class="mod symbol">&#8984;</kbd><span class="keycombo combiner">+</span><kbd class="key symbol">?</kbd></span>'
present "modifiers sort Apple-style" '<span class="keycombo separated" title="Shift-Command-P"><kbd class="mod symbol">&#8679;</kbd><span class="keycombo combiner">+</span><kbd class="mod symbol">&#8984;</kbd><span class="keycombo combiner">+</span><kbd class="key symbol">P</kbd></span>'
present "alternate separator renders" '<span class="keycombo separator">/</span>'
present "hyper percent shorthand renders" '<span class="keycombo separated" title="Hyper (Control+Option+Shift+Command)-S"><kbd class="mod symbol">Hyper</kbd><span class="keycombo combiner">+</span><kbd class="key symbol">S</kbd></span>'
present "click pointer SVG renders" 'class="key-pointer"'
present "inline code is left alone" '`{% kbd cmd-b %}`'
present "fenced code is left alone" '{% kbd ctrl-cmd-] %}'

exit $fail
