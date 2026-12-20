#!/bin/bash
# Usage: .tmp-find.sh <dish_id> <folder_name> "query1|query2|query3..."
UA="SilvesterMenuImages/1.0 (private menu planning)"
ROOT="/c/Users/HP/menuapp/Silvester-M-nitindle/vis/Silvester-Mönitindle"
ID="$1"; FOLDER="$2"; QUERIES="$3"
TMP="$ROOT/.tmp-$ID"
mkdir -p "$TMP"
MANIFEST="$TMP/manifest.txt"
: > "$MANIFEST"

commons_query() {
  local q="$1" R=""
  for i in 1 2 3; do
    R=$(curl -s --max-time 20 -A "$UA" -G "https://commons.wikimedia.org/w/api.php" \
      --data-urlencode "action=query" --data-urlencode "format=json" \
      --data-urlencode "generator=search" --data-urlencode "gsrsearch=$q" \
      --data-urlencode "gsrnamespace=6" --data-urlencode "gsrlimit=10" \
      --data-urlencode "prop=imageinfo" --data-urlencode "iiprop=url|size|mime" \
      --data-urlencode "iiurlwidth=1200")
    if echo "$R" | grep -q '"thumburl"'; then break; fi
    sleep 2
  done
  echo "$R" | tr '{' '\n' | grep '"thumburl"' | while read -r line; do
    t=$(echo "$line" | grep -o '"title":"[^"]*"' | head -1 | sed 's/"title":"//;s/"$//')
    th=$(echo "$line" | grep -o '"thumburl":"[^"]*"' | sed 's/.*:"//;s/"$//' | sed 's/?utm.*//')
    u=$(echo "$line" | grep -o '"url":"[^"]*"' | sed 's/.*:"//;s/"$//' | sed 's/?utm.*//')
    echo -e "${t}\t${th}\t${u}"
  done
}

bing_query() {
  local q="$1"
  curl -s --max-time 25 -A "$UA" -G "https://www.bing.com/images/search" --data-urlencode "q=$q" \
    | grep -o '"murl":"[^"]*"' | sed 's/"murl":"//;s/"$//' | grep -Ei '\.(jpg|jpeg|png|webp)(\?|$)'
}

IFS='|' read -ra QARR <<< "$QUERIES"
n=0
for q in "${QARR[@]}"; do
  echo "### QUERY: $q"
  while IFS=$'\t' read -r title thumb url; do
    [ -z "$thumb" ] && continue
    n=$((n+1))
    ext="${thumb##*.}"; ext="${ext%%\?*}"
    f="$TMP/c_$(printf '%02d' $n).${ext}"
    echo -e "$f\t$thumb\t$url\t$title" >> "$MANIFEST"
    echo "commons: $title"
  done < <(commons_query "$q")
  while read -r murl; do
    [ -z "$murl" ] && continue
    n=$((n+1))
    ext="${murl##*.}"; ext="${ext%%\?*}"
    case "$ext" in jpg|jpeg|png|webp|JPG|JPEG|PNG|WEBP) ;; *) ext="jpg";; esac
    f="$TMP/b_$(printf '%02d' $n).${ext}"
    echo -e "$f\t$murl\t$murl\t(bing)" >> "$MANIFEST"
    echo "bing: $murl"
  done < <(bing_query "$q")
done

echo "=== DOWNLOADING $n candidates ==="
while IFS=$'\t' read -r f thumb url title; do
  curl -sL --max-time 40 -A "$UA" -o "$f" "$thumb"
done < "$MANIFEST"

echo "=== FILTER ==="
: > "$TMP/kept.txt"
while IFS=$'\t' read -r f thumb url title; do
  [ -f "$f" ] || continue
  sz=$(stat -c%s "$f" 2>/dev/null || echo 0)
  if [ "$sz" -gt 10000 ] && [ "$sz" -lt 8000000 ]; then
    if file "$f" | grep -qiE 'image data|JPEG|PNG|WebP'; then
      echo -e "$f\t$thumb\t$url\t$title\t$sz" >> "$TMP/kept.txt"
      echo "KEPT $f ($sz) $title"
    else
      echo "REJECT(type) $f"; rm -f "$f"
    fi
  else
    echo "REJECT(size) $f ($sz)"; rm -f "$f"
  fi
done < "$MANIFEST"
echo "DONE $ID: $(wc -l < "$TMP/kept.txt") candidates ready in $TMP"
