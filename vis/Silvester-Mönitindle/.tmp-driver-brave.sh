#!/bin/bash
ROOT="/c/Users/HP/menuapp/Silvester-M-nitindle/vis/Silvester-Mönitindle"
run() {
  echo "########## DISH $1 ##########"
  bash "$ROOT/.tmp-brave.sh" "$1" "$2"
  echo
}
run g9 "腊肉炒蒜薹|garlic scapes stir-fried with Chinese bacon|腊肉 蒜薹 炒"
run g13 "烂肉西芹|celery stir-fried minced pork 西芹肉末|西芹炒肉末 烂肉"
run g7 "姜汁豇豆|long beans ginger sauce 姜汁豇豆|豇豆 姜汁 做法"
run t1 "素鸭 豆腐皮|vegetarian mock duck tofu skin|素鸭 素烧鸭"
run t2 "北方豆腐|northern style tofu 北方豆腐|北方 豆腐 块"
run t3 "家常豆腐|home-style tofu jiachang doufu 家常豆腐|家常豆腐 麻辣"
run t4 "熊掌豆腐|bear's paw tofu 熊掌豆腐|熊掌 豆腐 名菜"
echo "ALL DONE"
