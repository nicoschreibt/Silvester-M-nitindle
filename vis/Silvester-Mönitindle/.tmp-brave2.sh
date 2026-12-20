#!/bin/bash
# Usage: .tmp-brave2.sh <dish_id> "query1|query2|query3"
UA="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0 Safari/537.36"
ROOT="/c/Users/HP/menuapp/Silvester-M-nitindle/vis/Silvester-Mönitindle"
ID="$1"; QUERIES="$2"
TMP="$ROOT/.tmp-$ID"
rm -rf "$TMP"; mkdir -p "$TMP"
MANIFEST="$TMP/manifest.txt"; : > "$MANIFEST"

fetch() {
  local q="$1" page="$2" tries
  for tries in 1 2 3 4 5; do
    curl -s --max-time 30 -A "$UA" -G "https://search.brave.com/images" --data-urlencode "q=$q" --data-urlencode "source=web" -o "$page"
    local cnt=$(grep -oE 'https://imgs\.search\.brave\.com/[^" ]+' "$page" | wc -l)
    if [ "$cnt" -ge 10 ]; then return 0; fi
    sleep 12
  done
  return 1
}

IFS='|' read -ra QARR <<< "$QUERIES"
n=0
qi=0
for q in "${QARR[@]}"; do
  qi=$((qi+1))
  echo "### QUERY $qi: $q"
  page="$TMP/q_$qi.html"
  fetch "$q" "$page"
  grep -oE 'https://imgs\.search\.brave\.com/[^" ]+' "$page" \
    | grep -E 'rs:fit:[2-9][0-9]{2,}' | sort -u | head -9 | while read -r u; do
    [ -z "$u" ] && continue
    n=$((n+1))
    ext="jpg"
    f="$TMP/c_$(printf '%02d' $n).${ext}"
    echo -e "$f\t$u\thttps://search.brave.com/images?q=$(printf '%s' "$q" | sed 's/ /%20/g')" >> "$MANIFEST"
  done
  echo "  candidates so far: $n"
  sleep 6
done

echo "=== DOWNLOADING $(wc -l < "$MANIFEST") candidates ==="
while IFS=$'\t' read -r f u src; do
  curl -sL --max-time 40 -A "$UA" -H "Referer: https://search.brave.com/" -o "$f" "$u"
done < "$MANIFEST"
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
