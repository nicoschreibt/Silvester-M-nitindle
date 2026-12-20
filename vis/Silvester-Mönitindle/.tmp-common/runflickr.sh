#!/bin/bash
ROOT="/c/Users/HP/menuapp/Silvester-M-nitindle/vis/Silvester-Mönitindle"
{
"$ROOT/.tmp-common/flickr_collect.sh" "$ROOT/.tmp-s5" "%E5%A2%A8%E9%B1%BC" "cuttlefish" "%E8%BE%A3%E6%A4%92%E7%82%92%E5%A2%A8%E9%B1%BC" "stirfriedcuttlefish" "%E5%A2%A8%E9%B1%BC%E7%89%87"
"$ROOT/.tmp-common/flickr_collect.sh" "$ROOT/.tmp-s1" "%E9%A6%99%E8%BE%A3%E8%99%BE" "spicyprawns" "%E9%A6%99%E8%BE%A3%E5%B0%8F%E9%BE%99%E8%99%BE" "prawnchili"
"$ROOT/.tmp-common/flickr_collect.sh" "$ROOT/.tmp-s3" "%E6%B5%B7%E8%9C%87" "jellyfishsalad" "%E5%87%89%E6%8B%8C%E6%B5%B7%E8%9C%87" "jellyfishchicken"
"$ROOT/.tmp-common/flickr_collect.sh" "$ROOT/.tmp-g12" "%E9%B1%BC%E9%A6%99%E8%8C%84%E5%AD%90" "yuxiangeggplant" "yuxiangqiezi" "%E9%B1%BC%E9%A6%99%E8%8C%84%E5%AD%90%E7%BE%8E%E9%A3%9F"
"$ROOT/.tmp-common/flickr_collect.sh" "$ROOT/.tmp-g1" "%E7%82%92%E7%A9%BA%E5%BF%83%E8%8F%9C" "stirfriedwaterspinach" "kangkung" "%E8%92%9C%E8%92%9C%E7%A9%BA%E5%BF%83%E8%8F%9C"
"$ROOT/.tmp-common/flickr_collect.sh" "$ROOT/.tmp-g6" "%E6%8B%8D%E9%BB%84%E7%93%9C" "%E5%87%89%E6%8B%8C%E9%BB%84%E7%93%9C" "smashedcucumber" "cucumbersalad"
"$ROOT/.tmp-common/flickr_collect.sh" "$ROOT/.tmp-g10" "%E8%8E%B2%E8%8A%B1%E7%99%BD" "%E5%8C%85%E8%8F%9C" "stirfriedcabbage" "handtorncabbage" "%E7%82%99%E8%8E%B2%E8%8A%B1%E7%99%BD"
"$ROOT/.tmp-common/flickr_collect.sh" "$ROOT/.tmp-g4" "%E6%9C%A8%E8%80%B3" "wodear" "blackfungus" "wodearmushroom" "%E5%87%89%E6%8B%8C%E6%9C%A8%E8%80%B3"
} > "$ROOT/.tmp-common/flickr.log" 2>&1
echo DONE >> "$ROOT/.tmp-common/flickr.log"
