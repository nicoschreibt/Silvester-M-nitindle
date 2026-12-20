#!/bin/bash
UA="SilvesterMenuImages/1.0 (private menu planning; contact: local)"
ROOT="/c/Users/HP/menuapp/Silvester-M-nitindle/vis/Silvester-Mönitodle"
ROOT="/c/Users/HP/menuapp/Silvester-M-nitindle/vis/Silvester-Mönitindle"
P="$ROOT/.tmp-commons"; rm -rf "$P"; mkdir -p "$P"
POOL="$P/pool.txt"; : > "$POOL"
cq() {
  local q="$1" R="" i
  for i in $(seq 1 6); do
    R=$(curl -s --max-time 25 -A "$UA" -G "https://commons.wikimedia.org/w/api.php" \
      --data-urlencode "action=query" --data-urlencode "format=json" \
      --data-urlencode "generator=search" --data-urlencode "gsrsearch=$q" \
      --data-urlencode "gsrnamespace=6" --data-urlencode "gsrlimit=20" \
      --data-urlencode "prop=imageinfo" --data-urlencode "iiprop=url|size|mime" --data-urlencode "iiurlwidth=1200")
    if echo "$R" | grep -q '"thumburl"'; then break; fi
    if echo "$R" | grep -qi 'too many requests'; then sleep 40; else sleep 20; fi
  done
  echo "$R" | tr '{' '\n' | grep '"thumburl"' | while read -r line; do
    t=$(echo "$line" | grep -o '"title":"[^"]*"' | head -1 | sed 's/"title":"//;s/"$//')
    th=$(echo "$line" | grep -o '"thumburl":"[^"]*"' | sed 's/.*:"//;s/"$//' | sed 's/?utm.*//')
    u=$(echo "$line" | grep -o '"url":"[^"]*"' | sed 's/.*:"//;s/"$//' | sed 's/?utm.*//')
    d=$(echo "$line" | grep -o '"descriptionurl":"[^"]*"' | sed 's/.*:"//;s/"$//')
    echo -e "${q}\t${t}\t${th}\t${u}\t${d}"
  done >> "$POOL"
  echo "### [$q] pool_total=$(wc -l < "$POOL")"
  sleep 30
}
cq "mapo tofu filetype:bitmap"
cq "tofu filetype:bitmap"
cq "braised tofu filetype:bitmap"
cq "tofu skin filetype:bitmap"
cq "mock duck filetype:bitmap"
cq "garlic scapes filetype:bitmap"
cq "garlic scape filetype:bitmap"
cq "stir-fried celery filetype:bitmap"
cq "celery pork filetype:bitmap"
cq "long beans filetype:bitmap"
cq "yardlong beans filetype:bitmap"
cq "bacon filetype:bitmap"
cq "腊肉 filetype:bitmap"
cq "豆腐 filetype:bitmap"
cq "家常豆腐 filetype:bitmap"
echo "COLLECT DONE pool=$(wc -l < "$POOL")"
