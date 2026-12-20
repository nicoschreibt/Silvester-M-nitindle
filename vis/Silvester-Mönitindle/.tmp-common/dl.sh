#!/bin/bash
# dl.sh <tmpdir> <listfile> — download candidates in parallel into <tmpdir>/cand
UA="SilvesterMenuImages/1.0 (private menu planning)"
TMP="$1"; LIST="$2"
mkdir -p "$TMP/cand"
rm -f "$TMP/cand"/*
n=0
dl() {
  local u="$1" i="$2"
  local f="$TMP/cand/$(printf '%02d' "$i").jpg"
  curl -sfL --max-time 30 -A "$UA" -o "$f" "$u" || { rm -f "$f"; return; }
  local sz=$(stat -c%s "$f" 2>/dev/null || echo 0)
  if [ "$sz" -lt 10000 ] || [ "$sz" -gt 8000000 ]; then rm -f "$f"; return; fi
  if ! file -b "$f" | grep -qiE 'image|jpeg|png|webp'; then rm -f "$f"; return; fi
  # remember source url
  echo "$u" > "$f.src"
}
export -f dl; export TMP UA
cat "$LIST" | head -14 | nl -ba | while read i u; do echo "$i $u"; done | xargs -P 6 -L 1 bash -c 'dl "$1" "$0"' 
# renumber sequentially
i=1; for f in $(ls "$TMP/cand" | grep -E '^[0-9]+\.jpg$' | sort); do
  if [ $((10#${f%.jpg})) -ne $i ]; then mv "$TMP/cand/$f" "$TMP/cand/$(printf '%02d' $i).jpg"; [ -f "$TMP/cand/$f.src" ] && mv "$TMP/cand/$f.src" "$TMP/cand/$(printf '%02d' $i).jpg.src"; fi
  i=$((i+1))
done
ls "$TMP/cand" | grep -E '\.jpg$' | while read f; do echo "$f $(stat -c%s "$TMP/cand/$f") $(file -b "$TMP/cand/$f" | cut -c1-40)"; done
