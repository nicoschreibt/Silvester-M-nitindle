#!/bin/bash
ROOT="/c/Users/HP/menuapp/Silvester-M-nitindle/vis/Silvester-Mönitindle"
UA="SilvesterMenuImages/1.0 (private menu planning)"
mkdir -p "$ROOT/.tmp-f12" "$ROOT/.tmp-f2" "$ROOT/.tmp-f9" "$ROOT/.tmp-f13" "$ROOT/.tmp-f15" "$ROOT/.tmp-f3" "$ROOT/.tmp-f4" "$ROOT/.tmp-f5"

urlenc() { jq -rn --arg s "$1" '$s|@uri' 2>/dev/null || perl -MURI::Escape -e 'print uri_escape($ARGV[0])' 2>/dev/null || echo "$1"; }

ov_search() { # $1 = outdir, $2 = query
  local q; q=$(python3 -c "import urllib.parse,sys;print(urllib.parse.quote(sys.argv[1]))" "$2" 2>/dev/null)
  [ -z "$q" ] && q=$(echo -n "$2" | od -An -tx1 | tr ' ' '%' | tr -d '\n')
  curl -s --max-time 25 -A "$UA" "https://api.openverse.org/v1/images/?q=$q&page_size=14" \
    | grep -o '"url":"[^"]*"' | sed 's/"url":"//;s/"$//' \
    | grep -Ei '\.(jpg|jpeg|png|webp)(\?|$)' >> "$1/ov.txt"
}

wiki_search() { # $1 = outdir, $2 = query
  local q; q=$(echo -n "$2" | od -An -tx1 | tr ' ' '%' | tr -d '\n' | tr '%' '%')
  # od approach gives lowercase hex; build %XX
  q=$(printf '%s' "$2" | od -An -tx1 | tr -s ' ' '\n' | grep -v '^$' | sed 's/^/%/' | tr -d '\n')
  local R
  for i in 1 2 3 4; do
    R=$(curl -s --max-time 25 -A "$UA" "https://commons.wikimedia.org/w/api.php?action=query&format=json&generator=search&gsrsearch=$q&gsrnamespace=6&gsrlimit=12&prop=imageinfo&iiprop=url%7Csize%7Cmime&iiurlwidth=1200")
    if echo "$R" | grep -q '"thumburl"'; then
      echo "$R" | grep -o '"thumburl":"[^"]*"' | sed 's/.*:"//;s/"$//' | sed 's/?.*//' >> "$1/wiki.txt"
      echo "$R" | grep -o '"title":"[^"]*"' | sed 's/"title":"//;s/"$//' >> "$1/wiki_titles.txt"
      echo "$R" | grep -o '"descriptionurl":"[^"]*"' | sed 's/.*:"//;s/"$//' >> "$1/wiki_pages.txt"
      return 0
    fi
    sleep 20
  done
  return 1
}

run_dish() { # $1 = tmpdir name, rest = queries
  local d="$ROOT/.tmp-$1"; shift
  : > "$d/ov.txt"; : > "$d/wiki.txt"; : > "$d/wiki_titles.txt"; : > "$d/wiki_pages.txt"
  for q in "$@"; do
    ov_search "$d" "$q"
    sleep 2
  done
  for q in "$@"; do
    wiki_search "$d" "$q"
    sleep 15
  done
  echo "DONE $d"
}

run_dish f12 "回锅腊肉" "回锅肉" "twice-cooked pork" "twice cooked cured pork sichuan"
run_dish f9 "红烧肉" "hong shao rou" "red braised pork belly chinese"
run_dish f2 "毛氏红烧肉" "Mao style red braised pork" "Hunan Mao braised pork belly"
run_dish f3 "孜然牛肉" "cumin beef" "zi ran niu rou"
run_dish f15 "香脆牛肉片" "crispy beef slices chinese" "crispy fried beef"
run_dish f4 "左宗棠鸡" "General Tso's chicken" "General Tso chicken"
run_dish f5 "麻辣鸡" "mala chicken" "mala ji sichuan chicken"
run_dish f13 "柠檬鸡" "lemon chicken chinese" "Cantonese lemon chicken"
echo "ALL SEARCHES DONE"
