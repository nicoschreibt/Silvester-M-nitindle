#!/bin/bash
# Usage: .tmp-find3.sh <dish_id> "query1|query2|query3|query4"
UA="SilvesterMenuImages/1.0 (private menu planning; contact: local)"
ROOT="/c/Users/HP/menuapp/Silvester-M-nitindle/vis/Silvester-Mönitindle"
ID="$1"; QUERIES="$2"
TMP="$ROOT/.tmp-$ID"
rm -rf "$TMP"; mkdir -p "$TMP"
MANIFEST="$TMP/manifest.txt"
: > "$MANIFEST"

commons_query() {
  local q="$1" R="" i
  for i in $(seq 1 8); do
    R=$(curl -s --max-time 25 -A "$UA" -G "https://commons.wikimedia.org/w/api.php" \
      --data-urlencode "action=query" --data-urlencode "format=json" \
      --data-urlencode "generator=search" --data-urlencode "gsrsearch=$q" \
      --data-urlencode "gsrnamespace=6" --data-urlencode "gsrlimit=12" \
      --data-urlencode "prop=imageinfo" --data-urlencode "iiprop=url|size|mime" \
      --data-urlencode "iiurlwidth=1200")
    if echo "$R" | grep -q '"thumburl"'; then break; fi
    if echo "$R" | grep -qi 'too many requests'; then sleep 8; else sleep 5; fi
  done
  echo "$R" | tr '{' '\n' | grep '"thumburl"' | while read -r line; do
    t=$(echo "$line" | grep -o '"title":"[^"]*"' | head -1 | sed 's/"title":"//;s/"$//')
    th=$(echo "$line" | grep -o '"thumburl":"[^"]*"' | sed 's/.*:"//;s/"$//' | sed 's/?utm.*//')
    u=$(echo "$line" | grep -o '"url":"[^"]*"' | sed 's/.*:"//;s/"$//' | sed 's/?utm.*//')
    d=$(echo "$line" | grep -o '"descriptionurl":"[^"]*"' | sed 's/.*:"//;s/"$//')
    echo -e "${t}\t${th}\t${u}\t${d}"
  done
}

IFS='|' read -ra QARR <<< "$QUERIES"
n=0
for q in "${QARR[@]}"; do
  echo "### QUERY: $q"
  while IFS=$'\t' read -r title thumb url desc; do
    [ -z "$thumb" ] && continue
    n=$((n+1))
    ext="${thumb##*.}"; ext="${ext%%\?*}"
    case "$ext" in jpg|jpeg|png|webp|tif|tiff|gif|JPG|JPEG|PNG) ;; *) ext="jpg";; esac
    f="$TMP/c_$(printf '%02d' $n).${ext}"
    echo -e "$f\t$thumb\t$url\t$desc\t$title" >> "$MANIFEST"
    echo "  + $title"
  done < <(commons_query "$q")
  sleep 7
done

echo "=== DOWNLOADING $n candidates ==="
while IFS=$'\t' read -r f thumb url desc title; do
  curl -sL --max-time 40 -A "$UA" -o "$f" "$thumb"
done < "$MANIFEST"

echo "=== FILTER ==="
: > "$TMP/kept.txt"
while IFS=$'\t' read -r f thumb url desc title; do
  [ -f "$f" ] || continue
  sz=$(stat -c%s "$f" 2>/dev/null || echo 0)
  if [ "$sz" -gt 10000 ] && [ "$sz" -lt 8000000 ]; then
    if file "$f" | grep -qiE 'image data|JPEG|PNG|WebP|TIFF|GIF'; then
      echo -e "$f\t$thumb\t$url\t$desc\t$title\t$sz" >> "$TMP/kept.txt"
    else
      rm -f "$f"
    fi
  else
    rm -f "$f"
  fi
done < "$MANIFEST"
echo "DONE $ID: $(wc -l < "$TMP/kept.txt") candidates ready in $TMP"
