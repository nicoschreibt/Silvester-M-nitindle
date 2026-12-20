#!/bin/bash
ROOT="/c/Users/HP/menuapp/Silvester-M-nitindle/vis/Silvester-Mönitindle"
mk() { # <dish> <commons-grep-pattern>
  local d="$1" pat="$2"
  if [ -n "$pat" ] && [ -f "$ROOT/.tmp-$d/urls.txt" ]; then
    grep -iE "$pat" "$ROOT/.tmp-$d/urls.txt" | head -4 > "$ROOT/.tmp-$d/list.txt"
  else
    : > "$ROOT/.tmp-$d/list.txt"
  fi
  head -10 "$ROOT/.tmp-$d/flickr.txt" >> "$ROOT/.tmp-$d/list.txt"
}
{
mk s5 ""
mk s1 "prawn|shrimp"
mk s3 "jellyfish"
mk g12 "eggplant|aubergine|qiezi"
mk g1 "water.convolvulus|kangkung|morning.glory|ong.choy|%E7%A9%BA%E5%BF%83%E8%8F%9C"
mk g6 ""
mk g10 "cabbage"
mk g4 ""
for d in s5 s1 s3 g12 g1 g6 g10 g4; do
  echo "===== $d"
  "$ROOT/.tmp-common/dl.sh" "$ROOT/.tmp-$d" "$ROOT/.tmp-$d/list.txt"
done
} > "$ROOT/.tmp-common/dl.log" 2>&1
echo DONE >> "$ROOT/.tmp-common/dl.log"
