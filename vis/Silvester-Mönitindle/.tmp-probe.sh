#!/bin/bash
UA="SilvesterMenuImages/1.0 (private menu planning; contact: local)"
ROOT="/c/Users/HP/menuapp/Silvester-M-nitindle/vis/Silvester-Mönitindle"
OUT="$ROOT/.tmp-probe.txt"; : > "$OUT"
probe() {
  local q="$1" R="" i
  for i in $(seq 1 8); do
    R=$(curl -s --max-time 25 -A "$UA" -G "https://commons.wikimedia.org/w/api.php" \
      --data-urlencode "action=query" --data-urlencode "format=json" \
      --data-urlencode "generator=search" --data-urlencode "gsrsearch=$q" \
      --data-urlencode "gsrnamespace=6" --data-urlencode "gsrlimit=12" \
      --data-urlencode "prop=imageinfo" --data-urlencode "iiprop=url|size|mime" --data-urlencode "iiurlwidth=1200")
    if echo "$R" | grep -q '"thumburl"'; then break; fi
    if echo "$R" | grep -qi 'too many requests'; then sleep 30; else sleep 15; fi
  done
  local cnt=$(echo "$R" | grep -o '"thumburl"' | wc -l)
  echo "### [$q] hits=$cnt" | tee -a "$OUT"
  echo "$R" | grep -o '"title":"[^"]*"' | sed 's/"title":"//;s/"$//' | head -8 | tee -a "$OUT"
  sleep 25
}
probe "garlic scapes bacon filetype:bitmap"
probe "stir-fried garlic scapes filetype:bitmap"
probe "celery with minced pork filetype:bitmap"
probe "long beans with ginger filetype:bitmap"
probe "yardlong beans filetype:bitmap"
probe "mock duck filetype:bitmap"
probe "vegetarian duck filetype:bitmap"
probe "tofu skin filetype:bitmap"
probe "northern tofu filetype:bitmap"
probe "home-style tofu filetype:bitmap"
probe "jiachang tofu filetype:bitmap"
probe "bear's paw tofu filetype:bitmap"
probe "家常豆腐 filetype:bitmap"
probe "素鸭 filetype:bitmap"
probe "熊掌豆腐 filetype:bitmap"
echo "PROBE DONE"
