#!/bin/bash
ROOT="/c/Users/HP/menuapp/Silvester-M-nitindle/vis/Silvester-Mönitindle"
UA="SilvesterMenuImages/1.0 (private menu planning)"

enc() { printf '%s' "$1" | od -An -tx1 | tr -s ' ' '\n' | grep -v '^$' | sed 's/^/%/' | tr -d '\n'; }

wp_search() { # $1=host $2=outdir $3=query
  local q; q=$(enc "$3")
  local R
  for i in 1 2 3 4 5 6; do
    R=$(curl -s --max-time 25 -A "$UA" "https://$1/w/api.php?action=query&format=json&generator=search&gsrsearch=$q&gsrnamespace=0&gsrlimit=10&prop=pageimages&piprop=thumbnail%7Coriginal&pithumbsize=1200")
    if echo "$R" | grep -q '"thumbnail"'; then
      echo "$R" | grep -o '"source":"[^"]*"' | sed 's/"source":"//;s/"$//' | sed 's/?.*//' | grep -Ei 'upload.wikimedia.org' >> "$2/wp_$1.txt"
      echo "$R" | grep -o '"title":"[^"]*"' | sed 's/"title":"//;s/"$//' >> "$2/wp_${1}_titles.txt"
      return 0
    fi
    sleep 10
  done
  return 1
}

run2() { # $1=tmpdir, rest=queries
  local d="$ROOT/.tmp-$1"; shift
  for q in "$@"; do
    wp_search "zh.wikipedia.org" "$d" "$q"; sleep 4
    wp_search "en.wikipedia.org" "$d" "$q"; sleep 4
  done
  echo "DONE2 $d"
}

run2 f2 "毛氏红烧肉" "毛家红烧肉" "Mao's braised pork" "Hunan red braised pork"
run2 f3 "孜然牛肉" "cumin beef" "孜然羊肉 牛肉"
run2 f15 "香脆牛肉片" "香酥牛肉" "crispy beef slices" "炸牛肉片"
run2 f4 "左宗棠鸡" "General Tso's chicken" "左宗棠鸡做法"
run2 f5 "麻辣鸡" "辣子鸡" "mala chicken" "Sichuan spicy chicken"
run2 f13 "柠檬鸡" "lemon chicken" "港式柠檬鸡"
echo "ALL WP SEARCHES DONE"
