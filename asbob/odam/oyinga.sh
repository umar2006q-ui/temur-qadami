#!/bin/bash
# g/ dagi model va teksturalarni o'yinga ko'chiradi: oyinga.sh nom...
cd "${OD:-$(dirname "$0")}"; O=/home/user/temur-qadami; T=$(mktemp -d)
for n in "$@"; do cp g/$n.json g/$n.bin $T/; [ -f g/${n}_m.bin ] && cp g/${n}_m.bin $T/; ${PY:-python3} - $n $O <<'P'
import cv2,sys,os; n,o=sys.argv[1:]
for m in(n,n+'_u'): # _u: Ultra uchun 4096 lik
    if os.path.exists(f'g/{m}.png'): [cv2.imwrite(f'{o}/rasm/o_{m}{a}.jpg',cv2.imread(f'g/{m}{a}.png'),[1,93]) for a in('','_n','_o')]
for a in('','_n'): # yuz: rang + ajin (alfa), normal + g'adir-budirlik
    if os.path.exists(f'g/{n}_y{a}.png'): cv2.imwrite(f'{o}/rasm/o_{n}_y{a}.webp',cv2.imread(f'g/{n}_y{a}.png',-1),[64,94])
P
done; cd $O; godot --headless --script asbob/odam/yig.gd -- $T 2>&1 | grep -v "^Godot\|^$" | tail -30; godot --headless --script asbob/odam/kesh.gd -- "$@" 2>&1 | grep -v "^Godot\|^$" | tail -30; rm -r $T # kesh: uchburchaklar tartibi, videokarta nuqtani kam hisoblaydi
