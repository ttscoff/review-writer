#!/bin/sh
# Checks that ~/scripts/marked-jekyll turns {% img %} tags into Markdown images
# under the blog source directory, skips code, and works piped with review-ribbons.
set -u
here=$(cd "$(dirname "$0")/.." && pwd)
jekyll="$HOME/scripts/marked-jekyll"
root="/Users/ttscoff/Sites/dev/bt/source"
out=$(mktemp)
trap 'rm -f "$out"' EXIT

"$here/review-ribbons" < "$here/test/fixtures/img-tags.md" | "$jekyll" > "$out" || { echo "FAIL: pipeline exited non-zero"; exit 1; }

fail=0
present() {
  if grep -qF -- "$2" "$out"; then
    echo "ok   $1"
  else
    echo "FAIL $1"
    fail=1
  fi
}
absent() {
  if grep -qF -- "$2" "$out"; then
    echo "FAIL $1"
    fail=1
  else
    echo "ok   $1"
  fi
}

present "title repeating alt is dropped" "![Bike title]($root/uploads/2023/04/md_to_bike-800.jpg)"
present "title and alt are kept apart" "![Affinity alt]($root/uploads/2024/04/affinity-template-800.jpg \"Affinity title\")"
present "image without title or size gets empty alt" "![]($root/uploads/2014/11/te-touch.jpg)"
present "width and height are dropped" "![]($root/uploads/2014/11/sized.jpg)"
present "tag without a class converts" "![No class title]($root/uploads/2012/10/no-class.jpg)"
present "remote URL is not prefixed" "![Instatim](http://example.com/Instatim.png)"
present "tag split across lines converts" "![Leader Key config]($root/uploads/2025/04/leader-bunch-config.jpg)"
present "brackets in alt are escaped" "![A \\[note\\] title]($root/uploads/2026/01/brackets.jpg)"
present "parentheses in path are encoded" "![]($root/uploads/2026/01/shot%281%29.png)"
present "inline code is left alone" '`{% img /uploads/code-span.jpg %}`'
present "fenced code is left alone" '{% img /uploads/code-fence.jpg %}'
present "tag without a path is left alone" '{% img nopath.png %}'
present "topapp ribbon still renders" 'topapp__count'
absent "classes never reach the output" 'aligncenter'
absent "sizes never reach the output" '800 304'

exit $fail
