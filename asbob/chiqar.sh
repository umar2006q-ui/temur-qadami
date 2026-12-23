#!/bin/bash
# Yangi versiya: versiya.json ni o'zgartiring, keyin shuni ishga tushiring.
# apk raqami faqat dvijok yoki ruxsatlar o'zgarganda oshadi; qolgan hollarda ilova pck ni o'zi yuklaydi.
# Kalit repoda EMAS: TQ_KALIT papkasida temur-qadami.keystore va parol.txt
set -euo pipefail
cd "$(dirname "$0")/.."; : "${TQ_KALIT:?kalit papkasini ko\'rsating}"
q(){ python3 -c "import json;print(json.load(open('versiya.json'))['$1'])"; }
sed -i "s/^version\/code=.*/version\/code=$(q versiya)/; s/^version\/name=.*/version\/name=\"$(q nomi)\"/" export_presets.cfg
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$TQ_KALIT/temur-qadami.keystore" GODOT_ANDROID_KEYSTORE_RELEASE_USER=temur GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="$(cat "$TQ_KALIT/parol.txt")"
godot --headless --import >/dev/null 2>&1
godot --headless --export-release Android yangilanish/temur-qadami.apk
godot --headless --export-pack Android yangilanish/oyin.pck
rm -f yangilanish/*.idsig
apksigner verify --min-sdk-version 24 yangilanish/temur-qadami.apk
python3 - <<'P'
import json,hashlib
v=json.load(open('versiya.json')); b=open('yangilanish/oyin.pck','rb').read()
v.update(sha256=hashlib.sha256(b).hexdigest(),hajm=len(b)); json.dump(v,open('yangilanish/versiya.json','w'),ensure_ascii=False)
P
[ "$(stat -c%s yangilanish/temur-qadami.apk)" -lt 104857600 ] || { echo 'APK 100 MiB dan katta: GitHub qabul qilmaydi' >&2; exit 1; }
ls -lh yangilanish
