#!/bin/bash
# g/ dagi model va teksturalarni o'yinga ko'chiradi: oyinga.sh nom...
cd "$(dirname "$0")"; O=/home/user/temur-qadami; T=$(mktemp -d)
for n in "$@"; do cp g/$n.json g/$n.bin $T/; ${PY:-python3} - $n $O <<'P'
import cv2,sys; n,o=sys.argv[1:]
for a in('','_n','_o'): cv2.imwrite(f'{o}/rasm/o_{n}{a}.jpg',cv2.imread(f'g/{n}{a}.png'),[1,93])
P
done; cd $O; godot --headless --script asbob/odam/yig.gd -- $T 2>&1 | grep -v "^Godot\|^$" | tail -30; godot --headless --script asbob/odam/kesh.gd 2>&1 | grep -v "^Godot\|^$" | tail -30; rm -r $T # kesh: uchburchaklar tartibi, videokarta nuqtani kam hisoblaydi
