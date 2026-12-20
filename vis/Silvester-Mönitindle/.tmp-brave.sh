#!/bin/bash
# Usage: .tmp-brave.sh <dish_id> "query1|query2|query3"
UA="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0 Safari/537.36"
ROOT="/c/Users/HP/menuapp/Silvester-M-nitindle/vis/Silvester-Mönitindle"
ID="$1"; QUERIES="$2"
TMP="$ROOT/.tmp-$ID"
rm -rf "$TMP"; mkdir -p "$TMP"
MANIFEST="$TMP/manifest.txt"; : > "$MANIFEST"

brave_query() {
  local q="$1" page="$2"
  curl -s --max-time 30 -A "$UA" -G "https://search.brave.com/images" --data-urlencode "q=$q" --data-urlencode "source=web" -o "$page"
  # extract proxy urls, keep those with fit width >= 200 (skip 32px favicons), dedupe
  grep -oE 'https://imgs\.search\.brave\.com/[^" ]+' "$page" \
    | grep -E 'rs:fit:[2-9][0-9]{2,}' \
    | sort -u
}

IFS='|' read -ra QARR <<< "$QUERIES"
n=0
for q in "${QARR[@]}"; do
  echo "### QUERY: $q"
  page="$TMP/q_$n.html"
  brave_query "$q" "$page" | head -10 | while read -r u; do
    [ -z "$u" ] && continue
    n=$((n+1))
    ext="${u##*.}"; case "$ext" in jpg|jpeg|png|webp|JPG|JPEG|PNG|WEBP) ;; *) ext="jpg";; esac
    f="$TMP/c_$(printf '%02d' $n).${ext}"
    echo -e "$f\t$u\thttps://search.brave.com/images?q=$(printf '%s' "$q" | sed 's/ /%20/g')" >> "$MANIFEST"
  done
  echo "  candidates so far: $n"
  sleep 2
done

echo "=== DOWNLOADING $(wc -l < "$MANIFEST") candidates ==="
while IFS=$'\t' read -r f u src; do
  curl -sL --max-time 40 -A "$UA" -H "Referer: https://search.brave.com/" -o "$f" "$u"
done < "$MANIFEST"

echo "=== FILTER ==="
: > "$TMP/kept.txt"
while IFS=$'\t' read -r f u src; do
  [ -f "$f" ] || continue
  sz=$(stat -c%s "$f" 2>/dev/null || echo 0)
  if [ "$sz" -gt 10000 ] && [ "$sz" -lt 8000000 ]; then
    if file "$f" | grep -qiE 'image data|JPEG|PNG|WebP'; then
      echo -e "$f\t$u\t$src\t$sz" >> "$TMP/kept.txt"
    else rm -f "$f"; fi
  else rm -f "$f"; fi
done < "$MANIFEST"
echo "DONE $ID: $(wc -l < "$TMP/kept.txt") candidates ready"
