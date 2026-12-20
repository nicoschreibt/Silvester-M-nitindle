#!/bin/bash
# collect.sh <tmpdir> <query1> [query2 ...]
# Queries Commons search API politely (sleep between calls, few retries), appends thumburls+titles.
ROOT="/c/Users/HP/menuapp/Silvester-M-nitindle/vis/Silvester-Mönitindle"
UA="SilvesterMenuImages/1.0 (private menu planning)"
TMP="$1"; shift
mkdir -p "$TMP"
: > "$TMP/urls.txt"; : > "$TMP/titles.txt"
for Q in "$@"; do
  R=""; ok=0
  for i in 1 2 3; do
    R=$(curl -s --max-time 25 -A "$UA" -G "https://commons.wikimedia.org/w/api.php" \
      --data-urlencode "action=query" --data-urlencode "format=json" \
      --data-urlencode "generator=search" --data-urlencode "gsrsearch=$Q" \
      --data-urlencode "gsrnamespace=6" --data-urlencode "gsrlimit=12" \
      --data-urlencode "prop=imageinfo" --data-urlencode "iiprop=url|size|mime" \
      --data-urlencode "iiurlwidth=1200")
    if echo "$R" | grep -q "too many requests"; then sleep 10; continue; fi
    if echo "$R" | grep -q '"thumburl"'; then ok=1; break; fi
    # no results is a valid answer; don't retry endlessly
    if echo "$R" | grep -q '"batchcomplete"'; then ok=1; break; fi
    sleep 6
  done
  n=$(echo "$R" | grep -c '"thumburl"')
  echo "Q=[$Q] thumbs=$n"
  echo "$R" | grep -o '"thumburl":"[^"]*"' | sed 's/.*:"//;s/"$//;s/?utm.*//' >> "$TMP/urls.txt"
  echo "$R" | grep -o '"title":"[^"]*"' | sed 's/"title":"//;s/"$//' >> "$TMP/titles.txt"
  sleep 6
done
sort -u "$TMP/urls.txt" -o "$TMP/urls.txt"
echo "TOTAL unique urls: $(wc -l < "$TMP/urls.txt")"
