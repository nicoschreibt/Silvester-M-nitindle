#!/bin/bash
ROOT="/c/Users/HP/menuapp/Silvester-M-nitindle/vis/Silvester-Mönitodle"
ROOT="/c/Users/HP/menuapp/Silvester-M-nitindle/vis/Silvester-Mönitindle"
run() {
  local id="$1"; local q="$2"
  echo "########## DISH $id ##########"
  bash "$ROOT/.tmp-find2.sh" "$id" "$q"
  echo
}
run g9 "腊肉炒蒜薹|garlic scapes bacon|garlic scape stir fry|腊肉 蒜薹|stir-fried garlic scapes|garlic shoots Chinese bacon"
run g13 "烂肉西芹|celery minced pork|西芹炒肉末|celery pork stir fry|stir-fried celery with pork|celery ground pork Chinese"
run g7 "姜汁豇豆|long beans ginger|豇豆 姜汁|stir-fried long beans|yardlong beans ginger|green beans ginger sauce"
run t1 "素鸭|mock duck|vegetarian duck tofu skin|tofu skin duck|素烧鸭|mock duck vegetarian"
run t2 "北方豆腐|northern tofu|firm tofu braised|北方 豆腐|northern style tofu|tofu northern Chinese"
run t3 "家常豆腐|jiachang tofu|home-style tofu|家常 豆腐|home style tofu|tofu home style Chinese"
run t4 "熊掌豆腐|bear's paw tofu|bear paw tofu|熊掌 豆腐|tofu bear's paw|bears-paw tofu"
echo "ALL DISHES DONE"
