#!/bin/bash
# pish.sh [namuna] nom... : 4 tadan parallel pishiradi
cd ${ISH:-ish}/bl; M=; R=pish; [ "$1" = namuna ] && { M=namuna; shift; }; [ "$1" = yigish ] && { R=yigish; shift; }
printf '%s\n' "$@" | xargs -P4 -I{} sh -c "OMP_NUM_THREADS=1 timeout 1500 v/bin/python odamlar.py {} $R $M > ../oy/kor/{}.p.log 2>&1; grep -aq tamom ../oy/kor/{}.p.log && echo {} OK || { echo {} XATO; grep -a -A3 Error ../oy/kor/{}.p.log | cut -c1-300 | tail -4; }"
