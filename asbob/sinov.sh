#!/bin/bash
# Qoidalar va turli taktikalar bilan janglar (ekransiz, parallel)
cd "$(dirname "$0")/.."
bir(){ export XDG_DATA_HOME=$(mktemp -d); timeout 170 godot --headless --fixed-fps 20 --script asbob/sinov.gd -- $1 2>&1 | grep -E " ga |Yo'l |SCRIPT|XATO|Qoida|SHADER" | head -4; rm -rf "$XDG_DATA_HOME"; }
export -f bir
printf '%s\n' "qoida" "uchrashuv" "yol kesh hirot" "yol kesh dehli" "yol kesh bagdod" "yol hojitarxon olmaliq" "turish ilyos 90" "togri ilyos 90" "tepalik ilyos 90" "tepalik_temur ilyos 90" "turish_husayn ilyos 90" "tepalik_temur_hujum ilyos 60" "turish qaroqchi 8" "turish_temur qaroqchi 8" "togri_temur qaroqchi 8" "turish_temur soliqchi 20" "togri soliqchi 30" "turish_temur husayn 45" "qamal_darvoza_temur husayn 90 0 0" "qamal_darvoza sarahs 90 0 0" "qamal_narvon sarahs 90 0 6" "qamal_narvon_temur termiz 90 2 4" "qamal_manjaniq_hujum buxoro 100 3 0" "qamal_manjaniq_temur_hujum hirot 135 3 0" "avto ilyos 90" "avto_tepa soliqchi 30" "avto_husayn ilyos 90" "avto_qamal hirot 135 3 0" "avto_qamal sarahs 90 0 6" "qamal_darvoza samarqand 60 0 0" "qamal_narvon_temur dehli 40 1 2" | xargs -P 4 -I{} bash -c 'bir "{}"'
