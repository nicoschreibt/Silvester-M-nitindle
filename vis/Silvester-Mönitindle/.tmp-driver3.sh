#!/bin/bash
ROOT="/c/Users/HP/menuapp/Silvester-M-nitindle/vis/Silvester-Mönitindle"
run() {
  local id="$1"; local q="$2"
  echo "########## DISH $id ##########"
  bash "$ROOT/.tmp-find3.sh" "$id" "$q"
  echo
}
run g9 "garlic scapes with bacon|stir-fried garlic scapes|garlic scape bacon|Chinese bacon garlic scapes"
run g13 "celery with minced pork|stir-fried celery pork|celery and pork|minced pork celery"
run g7 "long beans ginger sauce|ginger long beans|stir-fried yardlong beans|long beans with ginger"
run t1 "mock duck|vegetarian duck tofu skin|tofu skin duck|vegetarian roast duck"
run t2 "northern tofu|firm tofu dish|braised firm tofu|northern style tofu"
run t3 "home-style tofu|jiachang tofu|braised tofu|home style tofu"
run t4 "bear's paw tofu|bear paw tofu|tofu bear paw|bears paw tofu"
echo "ALL DISHES DONE"
