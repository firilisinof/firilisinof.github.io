#!/usr/bin/env bash
# Compile every page in content/ to HTML in out/ and copy static/ in.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
out="$root/out"

rm -rf "$out"
mkdir -p "$out"

find "$root/content" -name '*.typ' -print0 | while IFS= read -r -d '' src; do
  rel="${src#"$root/content/"}"
  dest="$out/${rel%.typ}.html"
  mkdir -p "$(dirname "$dest")"
  # The path input becomes the canonical URL and og:url in lib/tufte.typ.
  typst compile --features html --format html --root "$root" \
    --input path="/${rel%.typ}.html" "$src" "$dest"
done

cp -R "$root/static/." "$out/"

echo "Built $(find "$out" -name '*.html' | wc -l | tr -d ' ') pages into out/"
