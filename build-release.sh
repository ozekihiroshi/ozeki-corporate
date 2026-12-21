#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
output_dir=${1:-"$root/build"}
version=$(sed -n 's/^Version: //p' "$root/style.css" | tr -d '\r')
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
stage=$(mktemp -d /tmp/ozeki-corporate-build.XXXXXXXX)
mkdir "$stage/ozeki-corporate"
for entry in style.css functions.php theme.json readme.txt GETTING-STARTED.md LICENSE inc parts patterns templates styles assets languages; do
  cp -R "$root/$entry" "$stage/ozeki-corporate/"
done
if [[ -f "$root/screenshot.png" ]]; then cp "$root/screenshot.png" "$stage/ozeki-corporate/"; fi
if [[ -n $(find "$stage/ozeki-corporate" -type l -print -quit) ]]; then echo 'Symlinks are not allowed' >&2; exit 1; fi
# Normalize distribution text without changing the working tree.
find "$stage/ozeki-corporate" -type f ! -name '*.png' -exec sed -i 's/\r$//' {} +
mkdir -p "$output_dir"
(cd "$stage" && zip -q -r "ozeki-corporate-$version.zip" ozeki-corporate)
python3 "$root/tests/verify-release.py" "$stage/ozeki-corporate-$version.zip"
( set -C; cat "$stage/ozeki-corporate-$version.zip" > "$output_dir/ozeki-corporate-$version.zip" )
sha256sum "$output_dir/ozeki-corporate-$version.zip"
echo "staging=$stage"
