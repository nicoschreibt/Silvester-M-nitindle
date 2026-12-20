#!/bin/bash
ROOT="/c/Users/HP/menuapp/Silvester-M-nitindle/vis/Silvester-Mönitindle"
run() { echo "########## DISH $1 ##########"; bash "$ROOT/.tmp-brave2.sh" "$1" "$2"; echo; }
run t1 "素鸭 豆腐皮|vegetarian mock duck tofu skin 素鸭|素烧鸭 豆腐皮"
run t2 "北方豆腐|northern style tofu 北方豆腐|北方豆腐 家常"
run t3 "家常豆腐|home-style tofu 家常豆腐 jiachang|家常豆腐 麻辣"
run t4 "熊掌豆腐|bear's paw tofu 熊掌豆腐|熊掌豆腐 名菜"
echo "ALL DONE"
