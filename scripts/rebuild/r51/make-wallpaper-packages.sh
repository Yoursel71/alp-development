#!/bin/bash
# WALLPAPERS-01 (round 51, cosmetic): builds KDE wallpaper packages (metadata.json + contents/images/3840x2160.jpg + screenshot) from the artwork of
# 2026-11-13/14 in ~/alpbahOS-wallpapers into branding/alpbahos-brand/wallpaper-extra/<Id>/. Plasma scales the one image to any screen size.
# The sources are generated art: static scenes drawn by make_wallpapers*.py (GPL-3.0-or-later like the project) and four images made with an
# image-generation tool (marked "AI" in the description). Usage: make-wallpaper-packages.sh        (needs ImageMagick)
set -euo pipefail
SRC=${WALLPAPER_SRC:-$HOME/alpbahOS-wallpapers}
OUT=$(cd "$(dirname "$0")/../../.." && pwd)/branding/alpbahos-brand/wallpaper-extra
rm -rf "$OUT"; mkdir -p "$OUT"
# id|source file|display name|description|author note
while IFS='|' read -r ID FILE NAME DESC AI; do
  [ -f "$SRC/$FILE" ] || { echo "missing $SRC/$FILE"; exit 1; }
  D=$OUT/$ID; mkdir -p "$D/contents/images"
  magick "$SRC/$FILE" -resize 3840x2160! -strip -interlace Plane -quality 88 "$D/contents/images/3840x2160.jpg"
  magick "$SRC/$FILE" -resize 400x250^ -gravity center -extent 400x250 -strip -quality 85 "$D/contents/screenshot.jpg"
  python3 - "$D/metadata.json" "$ID" "$NAME" "$DESC" "$AI" <<'PY'
import json, sys
p, i, n, d, ai = sys.argv[1:6]
json.dump({"KPlugin": {"Authors": [{"Name": "alpbahOS"}], "Description": d + (" (yapay zekâ ile üretildi)" if ai == "AI" else ""),
           "Id": i, "License": "GPL-3.0-or-later", "Name": n}}, open(p, "w"), ensure_ascii=False, indent=4)
PY
done <<'LIST'
alpbahOS-Topo|07-topo.png|alpbahOS Topo|Kabartma haritası: lacivert zeminde camgöbeği yükselti çizgileri, tepe noktası turuncu|
alpbahOS-Gol|10-gol.png|alpbahOS Göl|Yıldızlı gece, kuzey ışığı ve gölde yansıma|
alpbahOS-Daglar|02-daglar.png|alpbahOS Dağlar|Katmanlı dağ siluetleri, uzakta ışıltılı bir güneş|
alpbahOS-Minimal|03-minimal-koyu.png|alpbahOS Minimal|Siyaha yakın zemin, parlayan dağ işareti|
alpbahOS-Aurora|05-aurora.png|alpbahOS Aurora|Yumuşak camgöbeği ve lacivert ışık lekeleri|
alpbahOS-Akis|09-akis.png|alpbahOS Akış|Bir akış alanını izleyen ince çizgiler, ortada logo|
alpbahOS-Acik|06-acik.png|alpbahOS Açık|Açık zeminli sürüm, lacivert dağlar|
alpbahOS-AlpGecesi|ai/ai-01-4k.png|alpbahOS Alp Gecesi|Karlı dağlar, vadide sis, kuzey ışıkları|AI
alpbahOS-YansiyanDag|ai/ai-04-4k.png|alpbahOS Yansıyan Dağ|Mavi saatte dağ, gölde kod ışığına dönüşen yansıma|AI
alpbahOS-DijitalDag|ai/ai-02-4k.png|alpbahOS Dijital Dağ|Işıklı çizgilerden oluşan dağ, solda ikonlara boş alan|AI
LIST
du -sh "$OUT" | cut -f1; ls "$OUT" | tr '\n' ' '; echo
