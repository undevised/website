#!/usr/bin/env bash
# Check that every internal link in a built site points at a file.
# Usage: check-links.sh <build directory>
set -euo pipefail

site=https://undevised.com
out=${1:?usage: check-links.sh <build directory>}
out=${out%/}
[ -f "$out/index.html" ] || { echo "No built site in $out" >&2; exit 1; }
failed=0

while IFS='|' read -r page url; do
  path=${url#"$site"}
  path=${path%%[?#]*}
  case $path in
    '' | //* | *:*) continue ;; # same page or external
    /*) target=$out$path ;;
    *) target=${page%/*}/$path ;;
  esac
  printf -v target '%b' "${target//%/\\x}"
  if [ ! -f "$target" ] && [ ! -f "$target/index.html" ]; then
    echo "${page#"$out/"}: broken link $url" >&2
    failed=1
  fi
done < <(
  grep -roE --include='*.html' '<[a-z]+ [^>]*' "$out" |
    sed -nE 's/^([^:]*):.* (href|src)="?([^" ]*).*/\1|\3/p' | sort -u
)

[ "$failed" = 0 ] && echo "Links OK"
exit "$failed"
