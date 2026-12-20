#!/bin/bash
# flickr_collect.sh <tmpdir> <tag1> [tag2 ...]   (tags URL-encoded or ascii, comma/space ok)
UA="SilvesterMenuImages/1.0 (private menu planning)"
TMP="$1"; shift
mkdir -p "$TMP"
: > "$TMP/flickr.txt"
for T in "$@"; do
  R=$(curl -s --max-time 20 -A "$UA" "https://www.flickr.com/services/feeds/photos_public.gne?tags=$T&tag_mode=any&format=json&nojsoncallback=1")
  n=$(echo "$R" | grep -o '"m":"[^"]*"' | sed 's/"m":"//;s/"$//;s/\\\//\//g' | sed 's/_m\.jpg/_b.jpg/' >> "$TMP/flickr.txt"; echo "$R" | grep -c '"m":"')
  echo "tag=[$T] got=$n"
  sleep 2
done
sort -u "$TMP/flickr.txt" -o "$TMP/flickr.txt"
echo "TOTAL flickr urls: $(wc -l < "$TMP/flickr.txt")"
