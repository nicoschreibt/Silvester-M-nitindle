#!/bin/bash
ROOT="/c/Users/HP/menuapp/Silvester-M-nitindle/vis/Silvester-Mönitindle"
UA="SilvesterMenuImages/1.0 (private menu planning)"
enc() { printf '%s' "$1" | od -An -tx1 | tr -s ' ' '\n' | grep -v '^$' | sed 's/^/%/' | tr -d '\n'; }
wpq() { local host="$1" out="$2" q; q=$(enc "$3")
  curl -s --max-time 25 -A "$UA" "https://$host/w/api.php?action=query&format=json&generator=search&gsrsearch=$q&gsrnamespace=0&gsrlimit=12&prop=pageimages&piprop=thumbnail%7Coriginal&pithumbsize=1000" \
  | grep -o '"source":"[^"]*"' | sed 's/"source":"//;s/"$//;s/?.*//' | grep -E 'upload.wikimedia.org|thumb.wikimedia.org' | grep -Ei '\.(jpg|jpeg|png)$' >> "$out"
}
run3() { local d="$ROOT/.tmp-$1"; shift
  for q in "$@"; do
    wpq zh.wikipedia.org "$d/wp_direct.txt" "$q"; sleep 3
    wpq en.wikipedia.org "$d/wp_direct.txt" "$q"; sleep 3
  done
  echo "DONE3 $d"
}
run3 f2 "毛氏红烧肉" "毛家红烧肉" "毛氏红烧肉做法" "Hunan Mao braised pork" "Mao's red braised pork"
run3 f3 "孜然牛肉" "孜然牛肉片" "爆炒牛肉 孜然" "cumin beef stir fry" "zi ran niu rou"
run3 f15 "香脆牛肉片" "香酥牛肉" "酥炸牛肉" "crispy beef slices chinese" "deep fried crispy beef"
run3 f4 "左宗棠鸡" "左宗棠鸡做法" "General Tso's chicken" "General Tso chicken"
run3 f5 "麻辣鸡" "辣子鸡丁" "辣子鸡" "mala chicken" "laziji"
run3 f13 "柠檬鸡" "港式柠檬鸡" "脆皮柠檬鸡" "lemon chicken" "Cantonese lemon chicken"
echo "ALL WP3 DONE"
