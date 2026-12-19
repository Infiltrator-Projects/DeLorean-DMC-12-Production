#!/usr/bin/env bash
set -euo pipefail
root="$HOME/.steam/debian-installation/steamapps/common/SovietRepublic/media_soviet/workshop_wip"
id=900000012
src="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
if [[ ! -f "$src/workshopconfig.ini" ]]; then
  git clone --depth 1 https://github.com/Infiltrator-Projects/DeLorean-DMC-12-Production.git "$tmp/repo"
  src="$tmp/repo"
fi
mkdir -p "$tmp/item"
cp "$src/workshopconfig.ini" "$src/previewimage.png" "$tmp/item/"
for v in dmc12_{1,2,3}_{auto,manual}; do
  for f in script.ini main.nmf lod1.nmf material.mtl; do
    test -s "$src/$v/$f"
  done
  cp -a "$src/$v" "$tmp/item/"
done
sed -i "s/^\$ITEM_ID .*/\$ITEM_ID $id/" "$tmp/item/workshopconfig.ini"
test -d "$root"
if [[ -e "$root/$id" ]]; then
  grep -q 'DeLorean DMC-12' "$root/$id/workshopconfig.ini" || { echo "ID occupied by another item"; exit 1; }
  backup="$(mktemp -d "$HOME/DeLorean-backup.XXXXXX")"
  mv "$root/$id" "$backup/"
fi
mv "$tmp/item" "$root/$id"
echo "Installed $root/$id"
