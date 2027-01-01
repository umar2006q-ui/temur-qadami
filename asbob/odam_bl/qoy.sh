#!/bin/bash
# qoy3.sh nom... : chiq3 -> tq (model + tekstura), import
cd ${ISH:-ish}/tq; C=$(realpath ../bl/chiq3)
godot --headless --path . --script ../oy/yig3.gd -- $C "$@" 2>&1 | grep -aE " OK | mim |rror"
for n in "$@"; do for f in $C/o_$n.jpg $C/o_${n}_n.jpg $C/o_${n}_o.jpg; do b=$(basename $f); cmp -s $f rasm/$b || { cp $f rasm/$b; rm -f .godot/imported/$b-*; }; done; done
godot --headless --path . --import > ../log/import.log 2>&1; grep -aE "ERROR|SCRIPT" ../log/import.log | head -5
