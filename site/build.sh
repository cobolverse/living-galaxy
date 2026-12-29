#!/bin/sh
# Lay the site out in $1: the page, its modules, this repository's COBOL and the engine's.
set -eu
cd "$(dirname "$0")/.."
out=${1:-_site}
rm -rf "$out"; mkdir -p "$out/vendor/cob3d/vendor"
cp -r site/index.html site/style.css site/fonts app cob "$out"/
if [ -f site/card.jpg ]; then cp site/card.jpg "$out"/; fi
cp -r vendor/cob3d/src vendor/cob3d/cobol "$out/vendor/cob3d/"
cp -r vendor/cob3d/vendor/cobgl "$out/vendor/cob3d/vendor/"
touch "$out/.nojekyll"
echo "built $out"
