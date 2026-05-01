#!/bin/bash
set -e
SRC="/c/Users/steel_zp9vg2i/OneDrive/Documents/Claude Code Stuff/dc-food-access"
DST="/c/dc-data"
mkdir -p "$DST/raw" "$DST/spatial"

move_and_gz () {
  local src="$1" dst="$2"
  if [ -f "$src" ]; then
    echo "moving $src -> $dst"
    mv "$src" "$dst"
    gzip -9f "$dst/$(basename "$src")"
  fi
}

# move heavy raw -----------------------------------------------------------
[ -d "$SRC/data/raw/prism" ] && {
  echo "moving prism/ ($(du -sh "$SRC/data/raw/prism" | cut -f1))"
  mv "$SRC/data/raw/prism" "$DST/raw/"
}

[ -f "$SRC/data/raw/bbl.csv" ] && move_and_gz "$SRC/data/raw/bbl.csv" "$DST/raw"

[ -f "$SRC/data/raw/usda_food_access_2019.xlsx" ] && {
  echo "moving usda xlsx (already compressed, no re-gzip)"
  mv "$SRC/data/raw/usda_food_access_2019.xlsx" "$DST/raw/"
}

# move heavy spatial -------------------------------------------------------
for f in sr_311_2024 sr_311_2025 impervious_1 impervious_2; do
  [ -f "$SRC/data/spatial/${f}.geojson" ] && \
    move_and_gz "$SRC/data/spatial/${f}.geojson" "$DST/spatial"
done

echo
echo "OneDrive folder size after:"
du -sh "$SRC"
echo "Local store:"
du -sh "$DST"
ls -lah "$DST/raw" "$DST/spatial"
