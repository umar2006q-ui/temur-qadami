# Temur qadami: ish holati
Ish uzilib qolsa: shu faylni o'qing, `git status` va `git log` bilan solishtiring, birinchi tugamagan bosqichdan davom eting.

- Tarmoq: `main`. Oxirgi chiqarilgan versiya: 0.24 (24.12.2026). Undan oldingi qaytish nuqtasi: 0.23, `234a4dc`.
- Hajm qoidasi: 97 MB dan katta fayl egasining ruxsatisiz chiqmaydi (`asbob/chiqar.sh` tekshiradi). `oyin.pck` hozir 92,2 MB (`rasm/jangchi*` dagi eski askar bo'laklari bo'shatildi, uni faqat hayvonlar ishlatadi).
- APK 97 MB ga sig'maydi: 0.20 APK qoldi, yangi o'rnatgan odam ilova ichida yangilaydi.

## Bosqichlar
1. [x] Temurga boshqa odam harakati o'tishi, ot tizzasi (sinov: `jism`, `mahalla`). Telefonda tasdiqlanishi kutilmoqda.
2. [x] Tiniqlik va kadr boshqaruvi, FPS ko'rsatkichi (`kod/asosiy.gd _moslash`). Telefonda tasdiqlanishi kutilmoqda.
3. [~] Temur, ot va askarlar: ranglar, yuz, mato, temir (`shader/odam.gdshader`, `rasm/o_*`). 0.23 da:
   - yuz atlasning yarmini oladi (~90 px o'rniga ~350 px), teri MakeHuman CC0 fotosuratlaridan, har modelga boshqa (`asbob/odam/yuz_rasm.py`);
   - ko'zni yopib turgan shox parda olindi; jamoa rangi faqat matoga (`bitta.py`, "jamoa rangi");
   - o't tupi 9 yo'g'on o'rniga 26 ingichka barg (`asbob/ot_zich.py`).
   - qoldi: ot va Temur teksturasi, odamlar oyoq kiyimi va qo'li, yuz shakllarining xilma-xilligi.
- [x] Hamrohlar (0.23): har otliqning o'z kechikishi, tezligi, qadami, joyi (`kod/dunyo.gd _saf, xos`, sinov `hamroh`). Dunyoda rasm-askar yo'q; `kod/ustun.gd` endi ishlatilmaydi, o'chirilmagan.
- [x] Sarkarda yaratish va jangda Temur o'rniga boshqarishi (`kod/holat.gd sarkarda_*`, `kod/jang.gd _boshliq`, sinov `sarkarda`).
- [x] Saroy (0.24): yurib kiriladigan 12 xona (`kod/saroy_bino.gd`, `kod/saroy.gd`, `kod/saroy_hud.gd`), suhbat, vaziyatdan hisoblanadigan maslahat (`kod/maslahat.gd`). Reja Klavixo (1404) tavsifiga tayanadi, noma'lum qismi taxminiy va kichraytirilgan. Sinov: `saroy`, `maslahat`.
- [x] Sarkardani bo'shatish, askarning jasorat bilan nomzodgacha ko'tarilishi (`kod/holat.gd jasorat`, `kod/jang.gd _hissa`).
- [x] Ochilish animatsiyasi, yangi bosh menyu (`kod/qarorgoh.gd`, `kod/tamga.gd`), saroy va tugma ovozlari (`asbob/ovoz_saroy.py`).
- [x] Ochiq dunyo ranglari, adirdagi buta va qoya, uzoqdagi ot dumi (soddalashtirilganda uzilib konusga aylanardi: `asbob/odam/bitta.py dum`), tungi osmon.
4. [ ] Harakatlar: burilish, to'xtash, zarba, oyoq sirpanishi; ot o'tlaganda boshi yerga yetmaydi.
5. [ ] Shaharlar va tabiat.
6. [ ] Yorug'lik: soya, chang, kechqurun.
7. [ ] Tugmalar va kamera.
8. [ ] Yakuniy Android sinovi egasining telefonida.

## Ma'lum kamchiliklar
- Haqiqiy telefonda FPS, xotira va qizish o'lchanmagan.
- Ochiq dunyoda bir kadrda ~0,8-1,15 mln uchburchak (0.23 da Samarqand yonida: past grafikada 0,76 dan 0,81 ga, yuqorida 0,96 dan 1,15 mln ga oshdi); eng og'iri yaqin odam va otlar.

- O'zi yurayotgan ot yo'lni to'sgan karvon yonida ba'zan 20 soniyada o'tib ulgurmaydi: `tosiq` sinovining karvon qismi tasodifiy joyda yiqilishi mumkin (0.21 da 50 dan 13, 0.22 da 16). 4-bosqichda tuzatiladi.

## Sinov natijasi (0.24)
To'liq to'plam xatosiz tugadi. Shundan keyin faqat tungi osmon rangi va tundagi deraza rangi o'zgardi, ekranda ko'rildi. Yig'ilgan paketdan ochilish animatsiyasi, menyu, saroy va dunyo ochildi. Saroy 0,46-0,48 mln uchburchak, 120 dan kam chizish; Samarqand yoni 1,03-1,05 mln (0.23 da shu joyda 1,05). Ovozlar yasalgan, quloq bilan eshitilmagan.

## Sinov natijasi (0.23)
To'liq to'plam o'tdi, faqat karvon sinovi bir joyda yiqildi (yuqoridagi ma'lum kamchilik). `tik` sinovida hamrohlar qoyadagi toshlar orasida osilib qolardi: tuzatildi, 8 martadan 8 tasi o'tdi. `jism` sinovida "sakrash" qismi vaqti-vaqti bilan yiqiladi, 0.22 kodida ham (5 dan 1): 4-bosqichda ko'riladi. Temur yiqilganda qo'shin ruhi (12 soniyadan keyin): sarkardasiz 53, sarkarda bilan 82. O't barglari shu to'plamdan keyin qalinlashtirildi (faqat model), keyin paket ichidan dunyo, jang va saroy ko'rildi.

## Sinov natijasi (0.22)
To'liq to'plam o'tdi, faqat yuqoridagi karvon sinovi bir joyda (suchjou) yiqildi. Paket ichidan dunyo, jang va saroy ochildi. Buyruqlar: `asbob/sinov.sh`, `TQ_KALIT=<kalit papkasi> asbob/chiqar.sh`.

## Keyingi qadam
Egasidan 0.24 bo'yicha telefon natijasini (FPS, tiniqlik foizi, telefon modeli) olish, 3-bosqichning qolgani, keyin 4-bosqich.
