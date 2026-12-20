#!/bin/bash
# ddg_collect.sh <tmpdir> <query1> [query2 ...]
UA="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0 Safari/537.36"
TMP="$1"; shift
mkdir -p "$TMP"
: > "$TMP/ddg.txt"
for Q in "$@"; do
  VQD=$(curl -s --max-time 20 -A "$UA" "https://duckduckgo.com/?q=$(python3 -c 1 2>/dev/null; echo -n "$Q" | sed 's/ /+/g')&iax=images&ia=images" \
        | grep -oE 'vqd="[^"]+"' | head -1 | sed 's/vqd="//;s/"$//')
  if [ -z "$VQD" ]; then VQD=$(curl -s --max-time 20 -A "$UA" "https://duckduckgo.com/?q=$Q&iax=images&ia=images" | grep -oE 'vqd="[^"]+"' | head -1 | sed 's/vqd="//;s/"$//'); fi
  sleep 2
  ENC=$(echo -n "$Q" | sed 's/ /%20/g')
  R=$(curl -s --max-time 25 -A "$UA" -H "Referer: https://duckduckgo.com/" "https://duckduckgo.com/i.js?l=us-en&o=json&q=$ENC&vqd=$VQD")
  n=$(echo "$R" | grep -o '"image":"[^"]*"' | sed 's/"image":"//;s/"$//;s/\\u0026/\&/g' | grep -Ei '\.(jpg|jpeg|png|webp)' | tee -a "$TMP/ddg.txt" | wc -l)
  echo "Q=[$Q] vqd=${VQD:0:6}.. imgs=$n"
  sleep 4
done
sort -u "$TMP/ddg.txt" -o "$TMP/ddg.txt"
echo "TOTAL ddg urls: $(wc -l < "$TMP/ddg.txt")"
