#!/bin/bash
# Yangi versiya: versiya.json ni o'zgartiring (versiya har safar 1 ga oshadi), keyin shuni ishga tushiring.
# bash asbob/chiqar.sh       : odatdagi yangilanish. yangilanish/q<versiya>.pck: faqat o'zgargan va yangi fayllar, telefonda to'liq o'yin ustiga ulanadi (kod/qismlar.gd)
# bash asbob/chiqar.sh asos  : to'liq oyin.pck va APK. Faqat 0.31 va undan eski ilovalar shuni yuklaydi. Chiqqan oyin.pck va q*.pck keyin O'ZGARTIRILMAYDI: keyingi qismlar ularga tayanadi
# apk raqami faqat dvijok yoki ruxsatlar o'zgarganda oshadi; qolgan hollarda ilova pck ni o'zi yuklaydi.
# Kalit repoda EMAS: TQ_KALIT papkasida temur-qadami.keystore va parol.txt
set -euo pipefail
cd "$(dirname "$0")/.."; : "${TQ_KALIT:?kalit papkasini ko\'rsating}"
q(){ python3 -c "import json;print(json.load(open('versiya.json'))['$1'])"; }
sed -i "s/^version\/code=.*/version\/code=$(q versiya)/; s/^version\/name=.*/version\/name=\"$(q nomi)\"/" export_presets.cfg
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$TQ_KALIT/temur-qadami.keystore" GODOT_ANDROID_KEYSTORE_RELEASE_USER=temur GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="$(cat "$TQ_KALIT/parol.txt")"
godot --headless --import >/dev/null 2>&1
# xarita daxlsiz: joylar, chegaralar, yo'llar yoki relyef o'zgargan bo'lsa chiqarilmaydi
godot --headless --script asbob/xarita_qulf.gd
# GitHub 100 MiB dan katta faylni olmaydi: eski (32-bit) telefonlar uchun APK alohida
python3 asbob/siq.py
if [ "${1:-qism}" != asos ]; then
  v=$(q versiya); Q=yangilanish/q$v.pck; rm -f "$Q"
  oldin=$(python3 - <<'P'
import json
v=json.load(open('versiya.json'))['versiya']; a=json.load(open('yangilanish/versiya.json'))['versiya']; L=[q['v'] for q in json.load(open('yangilanish/qismlar.json'))['qismlar'] if q['v']<v]
assert [a]+L==list(range(a,v)),f'versiya uzluksiz oshishi kerak: asos {a}, qismlar {L}, yangisi {v}'
print(','.join(['yangilanish/oyin.pck']+[f'yangilanish/q{n}.pck' for n in L]))
P
)
  godot --headless --export-patch Android "$Q" --patches "$oldin"
  rm -rf siqiq
  # egasining qoidasi: har yangilanish 97 MB dan oshmaydi
  [ "$(stat -c %s "$Q")" -le 97000000 ] || { echo "$Q 97 MB dan katta: avval egasidan ruxsat oling" >&2; exit 1; }
  python3 - "$Q" <<'P'
import json,hashlib,sys
v=json.load(open('versiya.json')); b=open(sys.argv[1],'rb').read(); f='yangilanish/qismlar.json'; L=[q for q in json.load(open(f))['qismlar'] if q['v']<v['versiya']]
json.dump({**v,'qismlar':L+[dict(v=v['versiya'],hajm=len(b),sha256=hashlib.sha256(b).hexdigest())]},open(f,'w'),ensure_ascii=False)
P
  ls -l yangilanish; exit 0
fi
godot --headless --export-release Android yangilanish/temur-qadami.apk
godot --headless --export-release Android32 yangilanish/temur-qadami-32bit.apk
godot --headless --export-pack Android yangilanish/oyin.pck
rm -rf siqiq yangilanish/*.idsig
# teksturalar APK ichida siqilmagan holda turadi: siqib qayta imzolaymiz (~20 MB kam), aks holda 100 MiB dan oshadi
siq(){ local t; t=$(mktemp -d); python3 - "$1" "$t/a.apk" <<'P'
import sys,zipfile
with zipfile.ZipFile(sys.argv[1]) as a, zipfile.ZipFile(sys.argv[2],'w') as b:
    for i in a.infolist():
        if i.filename.startswith('META-INF/') and i.filename.endswith(('.SF','.RSA','.MF')): continue
        n=zipfile.ZipInfo(i.filename,(1980,1,1,0,0,0)); n.external_attr=i.external_attr
        n.compress_type=zipfile.ZIP_DEFLATED if i.filename.endswith(('.ctex','.scn','.res','.bin','.json')) else i.compress_type; b.writestr(n,a.read(i),compresslevel=9)
P
zipalign -p -f 4 "$t/a.apk" "$t/b.apk"
apksigner sign --ks "$TQ_KALIT/temur-qadami.keystore" --ks-key-alias temur --ks-pass "file:$TQ_KALIT/parol.txt" --min-sdk-version 24 --out "$1" "$t/b.apk"; rm -r "$t"; }
for a in yangilanish/*.apk; do siq "$a"; done; rm -f yangilanish/*.idsig
for a in yangilanish/*.apk; do apksigner verify --min-sdk-version 24 "$a"; done
python3 - <<'P'
import json,hashlib
v=json.load(open('versiya.json')); b=open('yangilanish/oyin.pck','rb').read()
json.dump({**v,'qismlar':[]},open('yangilanish/qismlar.json','w'),ensure_ascii=False)
v.update(sha256=hashlib.sha256(b).hexdigest(),hajm=len(b)); json.dump(v,open('yangilanish/versiya.json','w'),ensure_ascii=False)
P
# APK sig'masa eskisi qoladi: yangi o'rnatgan odam ilova ichida shu pck ni yuklab oladi
for a in yangilanish/*.apk; do [ "$(stat -c %s "$a")" -le 97000000 ] || { echo "$a sig'madi: eskisi qoldi"; git checkout -- "$a"; }; done
# egasining qoidasi: 97 MB dan katta yangilanish ruxsatsiz chiqmaydi
[ "$(stat -c %s yangilanish/oyin.pck)" -le 97000000 ] || { echo 'oyin.pck 97 MB dan katta: avval egasidan ruxsat oling' >&2; exit 1; }
ls -lh yangilanish
