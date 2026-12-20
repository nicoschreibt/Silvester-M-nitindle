#!/bin/bash
ROOT="/c/Users/HP/menuapp/Silvester-M-nitindle/vis/Silvester-Mönitindle"
{
"$ROOT/.tmp-common/collect.sh" "$ROOT/.tmp-s5" "stir fried cuttlefish chili" "cuttlefish with peppers" "fried cuttlefish chinese" "墨鱼 辣椒" "爆炒墨鱼"
"$ROOT/.tmp-common/collect.sh" "$ROOT/.tmp-s1" "spicy prawns chinese" "香辣虾" "fried shrimp with chili" "spicy shrimp dish" "garlic chili prawns"
"$ROOT/.tmp-common/collect.sh" "$ROOT/.tmp-s3" "jellyfish salad" "jellyfish chicken salad" "sea jelly salad" "凉拌海蜇" "shredded chicken jellyfish"
"$ROOT/.tmp-common/collect.sh" "$ROOT/.tmp-g12" "Yuxiang eggplant" "yuxiang qiezi" "fish fragrant eggplant" "鱼香茄子" "braised eggplant chinese"
"$ROOT/.tmp-common/collect.sh" "$ROOT/.tmp-g1" "stir fried water spinach" "ong choy garlic" "water spinach dish" "空心菜" "stir fried ong choy"
"$ROOT/.tmp-common/collect.sh" "$ROOT/.tmp-g6" "smashed cucumber salad" "拍黄瓜" "凉拌黄瓜" "chinese cucumber salad" "cucumber garlic salad"
"$ROOT/.tmp-common/collect.sh" "$ROOT/.tmp-g10" "stir fried cabbage chili" "chinese cabbage stir fry" "hand torn cabbage" "炝莲花白" "chili cabbage"
"$ROOT/.tmp-common/collect.sh" "$ROOT/.tmp-g4" "wood ear mushroom salad" "black fungus salad" "凉拌木耳" "wood ear salad" "black mushroom salad chinese"
} > "$ROOT/.tmp-common/collect.log" 2>&1
echo DONE >> "$ROOT/.tmp-common/collect.log"
