#!/bin/bash
# Qoidalar va turli taktikalar bilan janglar (ekransiz, parallel)
cd "$(dirname "$0")/.."
bir(){ export XDG_DATA_HOME=$(mktemp -d); timeout 170 godot --headless --fixed-fps 20 --script asbob/sinov.gd -- $1 2>&1 | grep -E " ga |Yo'l |SCRIPT|XATO|Qoida|SHADER" | head -4; rm -rf "$XDG_DATA_HOME"; }
export -f bir
printf '%s\n' "qoida" "uchrashuv" "yol kesh hirot" "yol kesh dehli" "yol kesh bagdod" "yol hojitarxon olmaliq" "turish ilyos 90" "togri ilyos 90" "tepalik ilyos 90" "tepalik_temur ilyos 90" "turish_husayn ilyos 90" "tepalik_temur_hujum ilyos 60" "turish qaroqchi 8" "turish_temur qaroqchi 8" "togri_temur qaroqchi 8" "turish_temur soliqchi 20" "togri soliqchi 30" "turish_temur husayn 45" | xargs -P 4 -I{} bash -c 'bir "{}"'
