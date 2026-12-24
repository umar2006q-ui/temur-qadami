# Temur qadami: ish holati
Ish uzilib qolsa: shu faylni o'qing, `git status` va `git log` bilan solishtiring, birinchi tugamagan bosqichdan davom eting.

- Tarmoq: `main`. Oxirgi chiqarilgan versiya: 0.22 (24.12.2026). Undan oldingi qaytish nuqtasi: 0.21, `636e44e`.
- Hajm qoidasi: 97 MB dan katta fayl egasining ruxsatisiz chiqmaydi (`asbob/chiqar.sh` tekshiradi). `oyin.pck` hozir ~94 MB.
- APK 97 MB ga sig'maydi: 0.20 APK qoldi, yangi o'rnatgan odam ilova ichida yangilaydi.

## Bosqichlar
1. [x] Temurga boshqa odam harakati o'tishi, ot tizzasi (sinov: `jism`, `mahalla`). Telefonda tasdiqlanishi kutilmoqda.
2. [x] Tiniqlik va kadr boshqaruvi, FPS ko'rsatkichi (`kod/asosiy.gd _moslash`). Telefonda tasdiqlanishi kutilmoqda.
3. [ ] Temur, ot va askarlar: ranglar, yuz, mato, temir (`shader/odam.gdshader`, `rasm/o_*`).
4. [ ] Harakatlar: burilish, to'xtash, zarba, oyoq sirpanishi; ot o'tlaganda boshi yerga yetmaydi.
5. [ ] Shaharlar va tabiat.
6. [ ] Yorug'lik: soya, chang, kechqurun.
7. [ ] Tugmalar va kamera.
8. [ ] Yakuniy Android sinovi egasining telefonida.

## Ma'lum kamchiliklar
- Haqiqiy telefonda FPS, xotira va qizish o'lchanmagan.
- Ochiq dunyoda bir kadrda ~0,8-1 mln uchburchak; eng og'iri yaqin odam va otlar.

- O'zi yurayotgan ot yo'lni to'sgan karvon yonida ba'zan 20 soniyada o'tib ulgurmaydi: `tosiq` sinovining karvon qismi tasodifiy joyda yiqilishi mumkin (0.21 da 50 dan 13, 0.22 da 16). 4-bosqichda tuzatiladi.

## Sinov natijasi (0.22)
To'liq to'plam o'tdi, faqat yuqoridagi karvon sinovi bir joyda (suchjou) yiqildi. Paket ichidan dunyo, jang va saroy ochildi. Buyruqlar: `asbob/sinov.sh`, `TQ_KALIT=<kalit papkasi> asbob/chiqar.sh`.

## Keyingi qadam
Egasidan 0.22 bo'yicha telefon natijasini (FPS, tiniqlik foizi) olish, keyin 3-bosqich.
