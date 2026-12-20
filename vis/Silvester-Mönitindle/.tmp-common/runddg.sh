#!/bin/bash
ROOT="/c/Users/HP/menuapp/Silvester-M-nitindle/vis/Silvester-Mönitodle/vis/Silvester-Mönitindle"
ROOT="/c/Users/HP/menuapp/Silvester-M-nitindle/vis/Silvester-Mönitindle"
{
"$ROOT/.tmp-common/ddg_collect.sh" "$ROOT/.tmp-s5" "辣椒炒墨鱼" "stir fried cuttlefish with peppers" "爆炒墨鱼片 辣椒" "墨鱼 炒 青椒"
"$ROOT/.tmp-common/ddg_collect.sh" "$ROOT/.tmp-s1" "香辣虾" "spicy prawns chinese dish" "香辣虾 美食" "fried prawns hot spicy sauce"
"$ROOT/.tmp-common/ddg_collect.sh" "$ROOT/.tmp-s3" "凉拌鸡丝海蜇" "jellyfish salad shredded chicken" "海蜇 凉拌 鸡丝"
"$ROOT/.tmp-common/ddg_collect.sh" "$ROOT/.tmp-g12" "鱼香茄子" "yuxiang eggplant" "鱼香茄子 美食"
"$ROOT/.tmp-common/ddg_collect.sh" "$ROOT/.tmp-g1" "炒空心菜" "stir fried water spinach garlic" "蒜蓉空心菜"
"$ROOT/.tmp-common/ddg_collect.sh" "$ROOT/.tmp-g6" "凉拌黄瓜" "拍黄瓜" "smashed cucumber salad chinese"
"$ROOT/.tmp-common/ddg_collect.sh" "$ROOT/.tmp-g10" "炙莲花白" "干煸莲花白" "chili cabbage stir fry" "手撕包菜 辣椒"
"$ROOT/.tmp-common/ddg_collect.sh" "$ROOT/.tmp-g4" "凉拌木耳" "wood ear mushroom salad" "木耳 凉拌 沙拉"
} > "$ROOT/.tmp-common/ddg.log" 2>&1
echo DONE >> "$ROOT/.tmp-common/ddg.log"
