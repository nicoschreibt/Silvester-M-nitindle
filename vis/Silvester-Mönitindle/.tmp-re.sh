#!/bin/bash
# Re-extract candidates from saved Brave pages in PAGE ORDER.
# Usage: .tmp-re.sh <dish_id>
UA="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0 Safari/537.36"
ROOT="/c/Users/HP/menuapp/Silvester-M-nitindle/vis/Silvester-Mönitindle"
ID="$1"
SRC="$ROOT/.tmp-$ID"
DST="$ROOT/.tmp-$ID-b"
rm -rf "$DST"; mkdir -p "$DST"
# collect proxy urls in page order across q_1..q_9, dedupe preserving order, keep width>=200
for page in "$SRC"/q_*.html; do
  [ -f "$page" ] || continue
  grep -oE 'https://imgs\.search\.brave\.com/[^" ]+' "$page" | grep -E 'rs:fit:[2-9][0-9]{2,}'
done | awk '!seen[$0]++' | head -16 > "$DST/urls.txt"
echo "urls: $(wc -l < "$DST/urls.txt")"
n=0
while read -r u; do
  n=$((n+1))
  f="$DST/c_$(printf '%02d' $n).jpg"
  echo -e "$f\t$u" >> "$DST/manifest.txt"
  curl -sL --max-time 40 -A "$UA" -H "Referer: https://search.brave.com/" -o "$f" "$u"
done < "$DST/urls.txt"
: > "$DST/kept.txt"
while IFS=$'\t' read -r f u; do
  [ -f "$f" ] || continue
  sz=$(stat -c%s "$f" 2>/dev/null || echo 0)
  if [ "$sz" -gt 10000 ] && [ "$sz" -lt 8000000 ] && file "$f" | grep -qiE 'image data|JPEG|PNG|WebP'; then
    echo -e "$f\t$u\t$sz" >> "$DST/kept.txt"
  else rm -f "$f"; fi
done < "$DST/manifest.txt"
echo "RE $ID: $(wc -l < "$DST/kept.txt") kept"
