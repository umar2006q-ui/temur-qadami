# Temur qadami: ish holati
Ish uzilib qolsa: shu faylni o'qing, `git status` va `git log` bilan solishtiring, birinchi tugamagan bosqichdan davom eting.

- Tarmoq: `main`. Oxirgi chiqarilgan versiya: 0.42 (31.12.2026; Temurning 7 hayqirig'i qayta yozilgan). Undan oldingi qaytish nuqtasi: 0.41, `e7683ff`.
- Hajm qoidasi (egasi 25.12.2026 da aniqlashtirdi): o'yinning umumiy hajmi muhim emas (1 GB ham mayli), HAR BIR YANGILANISH 97 MB dan oshmasin.
- Yangilanish tizimi (0.32 dan): `yangilanish/oyin.pck` (0.32, 96,76 MB) asos bo'lib qoladi va O'ZGARTIRILMAYDI, `versiya.json` ham (0.31 va eskilar shu orqali 0.32 ga o'tadi). Keyingi versiyalar: `bash asbob/chiqar.sh` -> `yangilanish/q<versiya>.pck`, faqat o'zgargan fayllar (`godot --export-patch`), ro'yxati `qismlar.json`. Telefonda `kod/qismlar.gd` ularni ketma-ket ulaydi; ikki marta ochilmagan oxirgi qism o'zi olib tashlanadi. Versiya raqami har safar aniq 1 ga oshadi. `asosiy.tscn`, `kod/qismlar.gd`, `yuklovchi.gd` ni qism bilan yangilab bo'lmaydi.
- Ehtiyot: `.godot` papkasi yo'qolsa va hamma narsa qayta import qilinsa, o'zgarmagan modellar ham qismga tushib, hajmni oshirishi mumkin. Tayyor qism ichini ko'rib chiqing.
- APK 97 MB ga sig'maydi: 0.20 APK qoldi, yangi o'rnatgan odam ilova ichida yangilaydi.

- **XARITA QULFI (egasining qat'iy talabi, 26.12.2026):** dunyo xaritasi, joylar o'rni, davlat chegaralari, yo'llar, daryo, tog', masshtab va koordinatalar HECH QACHON o'zgarmaydi. Optimallashtirish xaritani o'zgartirishni talab qilsa, qilinmaydi. `asbob/xarita_qulf.gd` hammasini 0.35 dan yozib olingan `asbob/xarita_qulf.json` bilan solishtiradi; `asbob/chiqar.sh` uni o'zi yurgizadi va farq bo'lsa chiqarmaydi. Bu json faqat egasi so'raganda yangilanadi: 0.50 da egasi yangi davlatlar qo'shishni so'radi, eskilari siljimadi (pastda).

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
- [x] Sujet (0.25): `kod/qissa.gd` 23 xil voqea. Ssenariy yo'q: `mumkin()` hozirgi holatdan voqea tanlaydi, `tarif()` matn va tanlovlar, `_ber()` oqibat, `ahd` muddatli va'da. Odami shahar darvozasi oldida turadi (`kod/dunyo.gd _qissalar`), oynalari `kod/solnoma.gd`. Tarixiy izohi `asl` da; rivoyatlar shunday deb belgilangan. Sinov: `qissa`.
- [x] Xarita (0.25): davlat nomlari, sarkardalar yo'li, voqea va manzil belgisi, Siyosat/Boj/Qo'shin ko'rinishi, izohlar, kattalashtirish tugmalari (`kod/xarita.gd`, `shader/xarita.gdshader`).
- [x] 0.26: Temur egarda o'tiradi (`asbob/odam/bitta.py egar`), plash yengga ergashadi, ot yoli va bo'yin egilishi; qilichni qinga solish, yurish, yugurish, sakrash, cho'kish (`asbob/odam/harakat.py`).
- [x] 0.26: kichik xarita (`kod/kichik_xarita.gd`), safarda 5 otliq (`kod/dunyo.gd HAMROH`), bozor (`kod/bozor.gd`), uylar va oilalar (`kod/uy.gd`, `kod/uy_bino.gd`, `kod/oila.gd`; sinov `uy`), sujetga 9 voqea (`kod/qissa.gd`).
- [x] 0.26: 30 FPS qulfi olindi: `kod/asosiy.gd _moslash` endi kadr chegarasini emas, avval model aniqligini, keyin 3D tiniqlikni pasaytiradi (sinov `jism`). Telefonda o'lchanmagan.
- [x] 0.27: aholi hayoti (`kod/aholi.gd`): har odamning uyi, oilasi (`kod/oila.gd`), dalasi, dini (`kod/din.gd`); ko'chalar tarmog'i bo'ylab yuradi (AStar2D), ibodat, bozor xaridorlari, oshiq o'ynagan bolalar, to'y, tungi qorovul, suhbat (`kod/dunyo.gd _aholi_oyna`). Mahalla ibodatxonalari `asbob/ibodat.py`. Sinov: `aholi`.
- [x] 0.27: Ipak yo'li (`kod/karvon.gd`): 26 karvon haqiqiy yo'lda yuradi, ombor va narxga ta'sir qiladi, talanadi; xaritada "Karvonlar" ko'rinishi; o'z molini jo'natish. Yangi mol: don. Sinov: `karvon`.
- [x] 0.27: sujetga 7 voqea: talon, hosil, suv, ibodat, yorliq, uzoq, vabo (jami 40 xil, sababi dunyo holatida).
- [x] 0.27: harakat almashishi silliq (`kod/jangchilar.gd silliq`): Temur, aholi, saroy odamlari. Sajda harakati yo'q: ibodatda tik turish va o'tirish bor, xolos.
- [x] 0.28 (5-bosqich, 1-qism): ko'cha buyumlari (`asbob/tabiat.py` -> `model/buyum0..5`, `chiroq`; joylashuvi `kod/mahalla.gd _buyumlar, _quduqlar`, ro'yxati `j.by`, uylar ro'yxati `j.uy` ga aralashmaydi). Faqat 85 m ichida chiziladi. Tunda eng yaqin ikki fonus chindan yoritadi.
- [x] 0.28: yangi buta va qirrali xarsang modellari (`qala.py`, `daraxt.py`, `manzara.py` dan KEYIN `tabiat.py` ishlatilsin, aks holda eskisi qaytadi). `rasm/tosh0..2.jpg` endi ishlatilmaydi, o'chirilmagan.
- [x] 0.28: yuzalar: qoya choki va bo'rtmasi, qor cheti, kuz ranglari, bosilgan tuproq rangi, soyadagi devor yorug'ligi, rasta matosi (`shader/dunyo_yer, daraxt, bino`).
- [x] 0.29 (5-bosqich, 2-qism): qal'a ichi. `asbob/ichkari.py` (`qala.py`, `shimol.py`, `tabiat.py` dan KEYIN ishlatilsin) devor ichidagi uylarni topadi, yopiq darvoza taxtasini modeldan oladi, eshik, deraza, rasta, hovuz, daraxt joylarini `malumot/ichkari.json` ga, to'siqlarni `tosiq.json` ga yozadi. Darvoza (`kod/dunyo.gd ochiqmi`): o'z va do'st shahrida ochiq, dushmannikida yopiq. Ichida odamlar yuradi (`kod/aholi.gd _ichkilar`). Tosh ko'cha `shader/dunyo_yer.gdshader` da. Sinov: `darvoza <joy>`.
- [x] 0.29: daryo bo'yi: aylanadigan chigir, qayiq, kir yuviladigan joy (`kod/mahalla.gd _daryo`), qamish (`kod/dunyo.gd` daraxt turi 10), mayda toshli nam qirg'oq, sayoz suv.
- [x] 0.30: Temur yuzi, toji va plashi (`asbob/odam/temur_xom.py`, `bitta.py`), ot yeldirishi (`asbob/yeldir.py`, `malumot/yurish.json`), etak va plash ot tanasiga kirmaydi (`asbob/odam/rig.py`, `harakat.py`).
- [x] 0.30: ovozlar jonli yozuvlardan (`asbob/ovoz_tabiiy.py`, manba va litsenziyalar `litsenziya.txt`); ketma-ket bir xil ovoz chiqmaydi, umumiy balandlik cheklangan (`kod/ovoz.gd`).
- [x] 0.30: eshikdan kirish-chiqish uzluksiz (`kod/ostona.gd`, `shader/ostona.gdshader`, eshik o'rinlari `kod/mahalla.gd ESHIK`), qal'a ichidagi uylarga ham kiriladi. Eshigi yerga botadigan yoki suvga qaragan 40 ga yaqin uy (1977 dan) qurilmaydi. Sinov: `uy`, `mahalla`.
- [x] 0.30: jang daftari (`kod/holat.gd daftar*`): nomzod va sarkardaning har jangi, o'zi va guruhi yiqitgani; jang natijasida eng ko'p yiqitganlar. Sinov: `sarkarda`, `maslahat`.
- [x] 0.30: saroyda xos mahram, kanizaklar, oshpaz va oshxona, tabib (malham), munajjim, bosh kotib (`kod/saroy.gd`, `kod/maslahat.gd`); shaharda darvozabon, mirshab, jarchi, qalandar (`kod/aholi.gd _ichkilar`). Fuqarolar bo'yog'ida pushti rang yo'q (`shader/odam.gdshader`). Sinov: `saroy`, `aholi`.
- [x] 0.30: qamaldagi shahar maydoni: tosh yo'l (`shader/yer.gdshader devor`), rasta oldida odamlar, askar yaqinlashsa qochadi (`kod/qamal.gd _xalq`).
- [x] 0.31: egasi bergan musiqa, ikkalasi 45-soniyadan (`asbob/ovoz.py`, `ovoz/dasht.ogg`, `ovoz/yurish.ogg`). `kod/ovoz.gd fonlar`: "dasht" jang va safar, "yurish" menyu, saroy, reja, g'alaba; mag'lubiyat va tunda eski sokin kuy. Uzun musiqa oxirigacha chalinadi, xarita ochilganda uzilmaydi. Sinov: `musiqa`.
- [x] 0.31: joy bo'shatildi, sifat o'zgarmagan: `dunyo_r, otov, mayda` rasmlari va `malumot/*.json` siqiq holda (`kod/siqiq.gd json`, `asbob/siq.py`); `ovoz/jang.ogg`, `ovoz/nogora.ogg`, `rasm/tosh0, tosh2` repoda bor, paketga kirmaydi.
- [x] `asbob/asl_import.gd`: `.godot` yo'qolib qayta import qilingan kompyuterda chiqarishdan OLDIN ishlating, aks holda o'zgarmagan modellar qismga tushib uni ~70 MB qiladi (0.40 da 220 fayl o'rniga 15).
- [x] 0.32: yengil yangilanish (`kod/qismlar.gd`, `kod/yangilash.gd`, `kirish.tscn`, `asbob/chiqar.sh`). Sinov: `qoida` va paket bilan qo'lda (pastda).
- [x] 0.40 (katta yangilanish, 1-bosqich): garnizon `kod/holat.gd posbon, talafot` (1000 otliq + 500 piyoda, saqlov ko'chishi `olcham` 3), raqib kuchi `zor()`, uzoq qamal `qamal_qil` (oynasi `kod/dunyo.gd _qamal_oyna`), sarkarda qo'shini `tuman`, 12 tarixiy + 18 yangi sarkarda, taxt vorislari `VORIS`, himoyaga o'zi yetib borish `_yordam`. Jangda o'yinchi buyrug'i `Guruh.amr`: yangisigacha kuchda. Plash: qo'l-oyoq kapsulalari va minishda yonga yig'ilish (`kod/mato.gd _yetakla, _tegma`). Musiqa faqat `dasht`, `yurish`. Sinov: `qoida` (`_garnizon`), `itoat`, `asbob/plash.gd`.
- [x] 0.41 jang: nayzachi va qalqonchi (`H.TURLAR`, `Guruh.xil`), saflar (`Guruh.saf`, halqa va qalqon devor), Temur jangda otdan tushadi (`kod/jang.gd _temur_piyoda`), `kod/yuz.gd` lab-sinxron va hissiyot (saroyda ulangan). Sinov: `piyoda`, `yuz`. Temurning ovozi: VoiceStudio (OmniVoice, notijorat litsenziya), to'rtta namuna egasiga yuborilgan, tanlovi kutilmoqda.
- [x] 0.41 (2-bosqich): sahnalar `kod/sahna.gd`, `kod/sahnalar.gd` (27 ta; lab `kod/yuz.gd`), Temur holati `kod/shaxs.gd` va oynasi `kod/temur_oyna.gd`, boblar `kod/boblar.gd`, maxsus o'yinlar `kod/mashq.gd`, zirh `asbob/odam/zirh_ol.gd -> zirh.py -> zirh_yig.gd` (`model/odam/zirh.res`, `jch.zirh`), boshliqlar yuzi `shader/odam.gdshader yuzlar`, ovozlar `asbob/temur_ovoz.py` (OmniVoice, NOTIJORAT litsenziya: o'yin pullik bo'lsa almashtirilsin), so'ng `asbob/lab.py`; saroy hovlisi `kod/saroy_bino.gd _gulzor`. Sinov: `shaxs`, `istehkom`, `mashq <tur>`, `bob <nom>`. Telefonda tekshirilmagan.
4. [x] Harakatlar (0.33). (O'tlash 0.25 da tuzatildi: tumshuq bo'yinga emas, boshga bog'landi, `asbob/odam/bitta.py`.)
   - Temurning plashi: `kod/mato.gd` (7 x 8 nuqta, og'irlik, shamol, gavda, oyoq, ot va to'n etagiga tegish, ishqalanish), chizilishi `shader/odam.gdshader` (`plash`, `mato_bor`). Suyaklar joyini mato.gd `holat()`, `suyak()` shader bilan BIR XIL hisoblaydi: shaderdagi harakat tanlovi o'zgarsa, ikkalasi birga o'zgarsin. Askarlar plashi eski usulda (harakat teksturasidan). O'tirganda, minayotganda, yiqilganda fizika o'chadi. 0.21-0.32 da bu fizika yo'q edi.
   - Tuyoq: `asbob/tuyoq.py` (`yeldir.py` dan KEYIN) oyoq yerda turgan paytni aniq bir tekis qiladi, `malumot/yurish.json` ga `*2` kalitlar yozadi. Orqa o'ng oyoq chap oyoqning bo'g'imlari bilan yurardi: `harakat.py OYOQ` har oyoqqa o'zinikini beradi. Qadam sanog'i kliplardan o'lchangan: `kod/jangchilar.gd qadam, odam`.
   - Faqat harakatni yangilash: `KLIP=<papka>` bilan `rig.py`, keyin `asbob/odam/klip.gd` modelga yozadi (mesh va rasmga tegmaydi).
   - Burilish: `jch.boyin` (ot bo'yni, chavandoz gavdasi), to'xtash: `toxta`, `ottoxta` kliplari, zarba: `otzarba`, `otzarba2`, `otzarba3`; Temurda zarba navbati (`tnavbat`) va tig' tekkanda 0,07 s ushlanish (`tushla`).
   - Sinov: `harakat`.
- [x] 0.35: grafika darajalari va xotira (`kod/asosiy.gd`, `kod/siqiq.gd`). Pastdagi "Grafika darajalari" va "O'zgarishlar (0.35)" ga qarang. Sinov: `sozlama`.
5. [ ] Shaharlar va tabiat.
6. [ ] Yorug'lik: soya, chang, kechqurun.
7. [ ] Tugmalar va kamera.
8. [ ] Yakuniy Android sinovi egasining telefonida.

## Ma'lum kamchiliklar
- Haqiqiy telefonda FPS, xotira va qizish o'lchanmagan.
- Ochiq dunyoda bir kadrda ~0,8-1,15 mln uchburchak (0.23 da Samarqand yonida: past grafikada 0,76 dan 0,81 ga, yuqorida 0,96 dan 1,15 mln ga oshdi); eng og'iri yaqin odam va otlar.

- O'zi yurayotgan ot karvon yonidagi uy va daraxt orasida tiqilib qolishi 0.25 da tuzatildi (`_berkdan_chiq`: 1 m li ikkinchi izlash, `qisil`). Ikki uy orasidagi juda tor joyda hali ham qolib ketishi mumkin.

## Tezlik qoidalari (0.34)
Tezlashtirish rasmni ham, o'yinni ham o'zgartirmaydi. Biror narsani kamaytirish (tiniqlik, soya, odam, daraxt, masofa) faqat egasidan so'rab qilinadi.
- Ko'rinmaydigan askar `kod/jangchilar.gd boshla(kam)` da ajraladi: ekranga chizilmaydi, soyasi qoladi. Yangi olomon shu yo'ldan o'tsin.
- Og'ir qurilish asosiy ipda qilinmaydi: `kod/motor.gd` orqa ipida (pastda "Dunyo motori").
- Daraxt katagi `PackedFloat32Array` bo'lib tayyor turadi (`kod/dunyo.gd _katak_yarat`, `_daraxt`): yuzlab `set_instance_transform` o'rniga bitta `buffer`.
- `shader/ot.gdshaderinc`: ko'rinmaydigan o't erta to'xtaydi. `bor` ning ko'paytirish tartibi o'zgarmasin: yaxlitlash farqidan ingichka barg siljiydi.
- Odam modeli yig'ilgach `asbob/odam/kesh.gd` yursin (`oyinga.sh` o'zi chaqiradi): har nuqta kamroq marta hisoblanadi.
- Isbot tartibi: eski va yangi kod bir xil urug' bilan yuritiladi, holat satrlari va rasm piksellari solishtiriladi, vaqt navbatma-navbat kamida 2 martadan o'lchanadi.

## Grafika darajalari (0.35)
| | Tejamkor (0) | O'rta (1) | Yuqori (2) |
|---|---|---|---|
| 3D tiniqligi, eng ko'pi (1080p ga nisbatan) | 75% | 90% | 100% |
| Tekstura | yarim o'lcham | to'liq | to'liq |
| Soya xaritasi, masofasi | 1024, 60% | loyiha sozlamasi, 100% | loyiha sozlamasi, 100% |
| MSAA, nur yog'dusi | yo'q | bor | bor |
| Yaqin o't, daraxt radiusi, ko'rinish masofasi | eng kam | o'rtacha | to'liq |
| Bozor xaridorlari | 12 | 18 | 26 |
| Yomg'ir tomchisi | 550 | 1100 | 1100 |
| Dunyo ochilganda boshqa sahna teksturalari | chiqariladi | chiqariladi | saqlanadi |
| Eng past kadr maqsadi | 30 (ulgurmasa) | 60 | 60 |

- Askar, uy, shahar, hayvon turlari va soni daraja bilan O'ZGARMAYDI (bozordagi xaridorlar sonidan tashqari, u oldin ham shunday edi).
- Avto (`H.s.avto`): yangi o'rnatilganda yoqiq. `daraja(xotira, videokarta nomi)` tanlaydi, `_moslash` haqiqiy tezlikka qarab har sahnada ko'pi bilan bir pog'ona pasaytiradi. Eski saqlovda o'chiq: o'yinchi tanlagani qoladi.
- Batareyani tejash (`H.s.tejash`): hamma darajada 30 kadr.
- Yangi sozlama kaliti `kod/holat.gd` da ikki joyga yoziladi: `YANGI` va `yangi_oyin()` ro'yxati.
- Katta tekstura faqat `Siqiq.rasm()` orqali olinsin: `preload` qilinsa, xotirada doim qoladi va Tejamkorda kichraymaydi.

## O'zgarishlar (0.35)
- `kod/jang.gd _exit_tree`: askar va guruh bir-birini ushlab turardi, har jangdan keyin ~211 obyekt (~0,34 MB) xotirada qolardi. Endi qolmaydi.
- `kod/yer.gd`, `kod/xarita.gd`, `kod/kichik_xarita.gd`, `kod/saroy_bino.gd`: osmon rasmlari va dunyo xaritasi (siqilmagan, jami 75 MB) endi doim emas, kerak bo'lganda yuklanadi.
- `kod/siqiq.gd`: `yarim` (Tejamkor teksturasi tayyor ikkinchi mipdan, qayta siqilmaydi), `tozala()`.
- `kod/asosiy.gd`: `daraja()`, `telefon()`, avto pasayish, Tejamkorda tekis 30, soya xaritasi o'lchami.
- `kod/qarorgoh.gd`: Sozlamalarda "Avto" va "Batareyani tejash (30 FPS)".
- `asbob/sinov.gd`: `sozlama` sinovi; `mahalla` dagi suruv tekshiruvi chegara masofasida (4 m) edi, 3 m ga olindi.

## 3D modellarni qayta yasash (0.36 dan)
Egasining talabi (26.12.2026): sifati yetmagan modellar noldan yasaladi, o'yin tizimlari, joylar va tarixiy mazmun saqlanadi; ikki pog'onali grafika (Yuqori va Ultra). Uch chiqarishga bo'lindi.

**1-qism, 0.36: me'morchilik, qamal, buyumlar (bajarildi)**
- `asbob/usta.py` (qismlar to'plami), `asbob/meros.py` (modellar), `asbob/qatlam.py` (24 qatlamli material: `rasm/bino.jpg`, `rasm/bino_n.jpg`, 1024x1024 har biri). Eski `asbob/qala.py, tabiat.py, ibodat.py` faqat joylashuv va o'lchamni beradi; ulardan KEYIN `meros.py` yursin, aks holda eski modellar qaytadi.
- Buyruq: `MESHOPT=<libmeshoptimizer.so> python3 asbob/meros.py [nom ...]` (bpy moduli kerak: burchak soyalari). MESHOPT berilmasa o'rta modellar ~40% og'irroq chiqadi.
- Har binoda uch daraja: yaqin, `_orta`, `_uzoq`. Yaqin modelning soyasini `_orta` tushiradi. Buyumlarda ikki daraja.
- To'siqlar (`malumot/tosiq.json`, `ichkari.json`) o'zgarmagan: yangi modellar eski o'rniga aniq tushadi.
- Uchburchak soni, 0.35 -> 0.36 (yaqin/o'rta/uzoq): Samarqand turidagi shahar 25,7 ming -> 118/37/4,3 ming; qal'a 8,4 -> 63/21/2,2; hovli 1,6-3,9 -> 7-25/2,8-5/0,2; mahalla masjidi 1,2 -> 11,5/3; rasta 0,6 -> 6,4/1,3.
- Uzoqdagi odam va ot: `asbob/odam/uzoq.gd` va `uzoq.py`. 0.35 gacha 24 m dan uzoqdagi odamlarning ko'pi boshsiz, 64 m dan uzoqdagi ot tanasiz edi (soddalashtirgich mayda bo'lakni tashlab yuborgan). Endi har bo'lak o'z ulushi bilan yengillashadi. Yaqin modellari o'zgarmagan.

**Tabiat (qilinmagan):** qoya va xarsanglar, daraxtlar, butalar; shimoliy yog'och shahar (`rus`, `rqishloq*`, `qamalr_*`, `asbob/shimol.py`) hali eski modellarda va o'rta darajasi yo'q.
**Odamlar (yuzlar 0.38 da bajarildi, qolgani qilinmagan):** dubulg'a va bosh kiyimlar silliqligi, zirh halqalari, mo'yna va pat chetlari, qo'l va poyabzal, ot anjomlari. Qurol modellari ham shu qismda ko'riladi.

**Ultra darajasi (`H.s.grafika` 3).** Avto uni faqat Adreno 740+, Immortalis G720+, Xclipse 940+ va kamida 7 GB xotirada tanlaydi (`kod/asosiy.gd daraja`), sig'masa `_moslash` o'zi Yuqoriga tushiradi. S20 Ultra Avto da Ultra olmaydi, qo'lda tanlash mumkin.
| | Yuqori (2) | Ultra (3) |
|---|---|---|
| 3D tiniqligi, eng ko'pi | 1080p | 1440p |
| MSAA / qiya tekstura tiniqligi | 2x / loyiha sozlamasi | 4x / 16x |
| Soya xaritasi, masofasi, cheti | 2048, 100% | 4096, 135%, yumshoqroq |
| Burchak soyasi (SSAO) | yo'q | bor |
| Yaqin o't, zarralar | 100% | 150%, 160% |
| Batafsil bino masofasi | 105 m | 168 m |
| Ko'rinish masofasi (uzoq shaharlar) | 620 m | 900 m |
| Bozor xaridorlari | 26 | 32 |

Ekran aksi (SSR), global yorug'lik (SDFGI, VoxelGI) va hajmli tuman Godot Compatibility chizgichida yo'q. Chizgichni Vulkan ga o'tkazish yangi APK talab qiladi: egasidan so'raladi.

**O'lchov (serverda, telefonda emas; 0.35 -> 0.36).** Chizish buyrug'i, uchburchak, videoxotira:
| Sahna | Yuqori 0.35 | Yuqori 0.36 | Ultra 0.36 |
|---|---|---|---|
| Dunyo, Samarqand | 161, 898 ming, 265 MB | 176, 1294 ming, 353 MB | 194, 1451 ming, 355 MB |
| Dunyo, Xonbaliq | 109, 845 ming | 111, 1128 ming | 112, 1328 ming |
| Jang, Ilyos | 92, 579 ming | 91, 685 ming | 91, 848 ming |
| Jang, Samarqand | 117, 793 ming | 117, 872 ming | 115, 998 ming |

**Tuzatish (0.37 da topildi):** yuqoridagi uchburchak sonlari oshirib ko'rsatilgan. Nusxasi 0 ta MultiMesh chizilmaydi, lekin Godot hisoblagichi uni bir marta sanaydi. Bo'shlari yashirib o'lchanganda 0.36 Yuqori: Samarqand 200 m 782 ming, Xonbaliq 90 m 691 ming, Moskva 15 m 587 ming.

Tejamkor, Samarqand: 696 -> 990 ming uchburchak, 149 -> 213 MB. Bu oshish batafsil modellar va butun odamlar hisobiga; kuchsiz telefonda FPS pasayishi mumkin.

## Yuzlar va mimika (0.38)
Egasining 26.12.2026 dagi ikki hujjati (odamlar va yuz mimikasi; tabiat) bo'yicha tartib: avval yuzlar va lab-sinxron, keyin odamlar va otlar, keyin tabiat. 0.38 da birinchi bosqichning yarmi chiqdi.

**Bajarildi**
- Temurning boshi noldan: `temur_bosh.py` (zich bosh, ko'z, tish, til, kiprik), `temur_teri.py` (2048 yuz teksturasi, ajin balandligi alfada), `bitta.py` (soch, soqol, qosh tuklari), Ultra uchun kiyim 4096 (`rasm/o_temur_u*`), yuz 2048 (Yuqorida yarmi, `kod/siqiq.gd rasm(nom, yarmi)`).
- Mimika: 28 kanal (`mimika.py KANAL`), siljishlar model ichidagi rasmda (`mim`, `mn`, `mk`, `kozy` metalari), hisob `shader/odam.gdshader` da, faqat eng yaqin modelda (LOD0). Mimikali nuqta belgisi: CUSTOM0.x + 128. `kesh.gd` bu nuqtalarni boshida saqlaydi.
- Hech kim boshqarmayotgan yuz: `oz()` ko'z qisadi, nigohini yuritadi, nafas oladi, zarbada zo'riqadi, yiqilganda ko'zini yumadi.
- Yana 20 kishi: `odam_mim.py <nom>` (mimika, namuna rasmidan yuz rangi, soqol va mo'ylov tolalari), `yuz_rasm.py` (yuz teksturasi), `bitta.py` (bosh kiyim cheti `rig.py qirq` bilan silliq qirqiladi).
- Ko'z yumilishi har yuz uchun o'lchanadi (`mimika.py kanallar`): old tomondan nur tushirilib, tirqishning har joyida qovoq pastkisiga tegadigan eng kichik kuch olinadi. Kiprik va qovoq chizig'i ham modelning haqiqiy chetidan (`mimika.py cheti`).
- Shu tartibda yurgiziladi: `temur_bosh.py`, `temur_teri.py`, `temur_xom.py` (Temur) yoki `odam_mim.py <nom>` (boshqalar), keyin `bitta.py <nom>`, `oyinga.sh <nom>`.
- `odam` shaderida 7 ta material teksturasi bor (0-6 birliklar): Compatibility chizgichida yana qo'shishda ehtiyot bo'ling.

**Qolgan (keyingi yangilanish)**
- Yuzni boshqaradigan `kod/yuz.gd`: `mv` (kanal kuchlari), `mx` (odamning `xos` soni), `mb` (bosh burilishi) shaderda TAYYOR, lekin hali hech kim yozmaydi. 10 hissiyot, tinglovchi javobi, nigoh suhbatdoshga.
- Lab-sinxron: 271 yozuvning tovush vaqtlari majburiy moslash bilan topiladi (sinab ko'rildi: 17 yozuvda tanish xatosi 13%, b/p/m da ovoz kuchi 0,29, unlida 0,70), o'yinga hali ULANMAGAN. Ovozi yo'q gaplar uchun matn uzunligidan vaqtlash kerak bo'ladi.
- ElevenLabs bepul chegarasi tugagan, taxminan 2027-yil 21-yanvarda yangilanadi: ungacha yangi ovoz yozib bo'lmaydi.

## Dunyo motori (0.37)
Xarita ma'lumotini faqat o'qiydi. Hammasi `kod/motor.gd` da, sinovi `motor`.
- **Bo'laklar.** Dunyo 512 m li mintaqalarga bo'lingan. Yaqinlashgan mintaqaning shaharcha va qishloqlari orqa ipda oldindan quriladi, uzoqlashgani (yana 1,5 mintaqa narida) xotiradan chiqadi. Hammasi urug'dan quriladi: qaytganda aynan o'zi chiqadi. Daraxtlar 64 m li kataklarda, shu orqa ipda 4 tadan tayyorlanadi. Shahar modeli bir chaqiriqda bittadan qo'yiladi. Yer to'ri oldingidek: markazga qarab yiriklashadigan halqalar, choksiz.
- **Orqa ip qoidasi.** Bitta navbat, bir vaqtda bitta ish (`ber(muhimligi, kalit, hisob, qabul)`). `hisob` orqa ipda, faqat o'qiydi; `qabul` asosiy ipda. Asosiy ip `katak`, `kat_b`, `joylar` ro'yxatini faqat `motor.bosh()` bo'lganda o'zgartiradi. Darrov kerak bo'lsa `motor.kut()`.
- **Ko'rish masofasi** (`H.s.korish`, 0,7 / 1 / 1,35 / 1,7): daraxt, uy, shahar modeli, odam va to'da qayergacha chiziladi. **Hisob masofasi** (`H.s.hisob`, 0,6 / 1 / 1,6): kim to'liq yashaydi. Ikkalasi Sozlamalarda alohida. "O'rta" 0.36 dagidek.
- **Uch pog'onali hisob.** Yaqinda: hammasi har kadrda. O'rtada: o'ylashi 2-4 kadrda bir, joylashuvi 1/30-1/15 soniyada bir (`Motor.oraliq`, siljishi 2 pikseldan oshmaydi), orada tayyor yozuvi qayta chiziladi (`kod/jangchilar.gd yozuv, qayta`); sanoq boshi ko'chsa yozuv bekor qilinmaydi, siljitiladi. Uzoqda: to'da yarim soniyada bir marta, o'tgan vaqtiga yarasha yuradi; jangi zarbalab, yaqindagi ehtimol bilan davom etadi. 0.36 da 700 m dan uzoqlashsangiz begona jang qatnashchilari o'chib ketardi, endi jang oxirigacha boradi.
- **Holat saqlanadi.** Joydan chiqib 3 o'yin soati ichida qaytsangiz, odamlar qoldirgan holida (`kod/aholi.gd xotira`, oxirgi 4 joy).
- **Tuzatilgan xato.** Uzoq daraxtlar uchun joy (1100 dona) zich o'rmonda to'lib, ortiqchasi tasodifiy tashlab yuborilardi (Chunsin yonida keraklisi 4219). Joy kengaytirildi (4300), to'lsa eng uzoqdagisi tushib qoladi.
- **Telefonga moslash.** Avto grafika bilan birga hisob masofasini ham tanlaydi (`protsessor()`: yadro soni va chastotasi). Android 10+ harorat darajasi (`_harorat`): 3 dan 60 kadr va tiniqlik 85%, 4 dan 30 kadr; sovisa qaytadi. Haqiqiy telefonda tekshirilmagan.
- **Sinab ko'rilib, olinmadi: to'siq ortini yashirish.** Devor va uylar ufqi orqa ipda hisoblangan namuna yozildi. Yashiringan ulush kadrning 4-11% i, burchakdan chiqqan odam esa kechikib ko'rinardi.

**O'lchov (0.36 -> 0.37), server, Yuqori, dunyo skriptining kadrga vaqti, yonma-yon, yadrolar almashtirilib 2 juftdan.** Telefonda o'lchanmagan.

| Yo'l (10 s, 13 m/s) | o'rtacha, ms | p99, ms | eng uzun, ms | 8 ms dan og'ir kadr (600 dan) |
|---|---|---|---|---|
| qaroqchi -> samarqand | 3,67-4,08 -> 3,17-3,53 | 5,5-6,4 -> 4,2-5,4 | 10,7-11,4 -> 5,2-6,0 | 1 -> 0 |
| kesh -> hirot | 6,79-7,07 -> 6,12-6,38 | 8,9-9,6 -> 7,7-9,1 | 10,2-12,1 -> 8,5-9,9 | 40-60 -> 2-24 |
| xonbaliq -> datun | 5,07-5,17 -> 4,48-4,57 | 7,7-8,0 -> 6,9-7,2 | 9,2-9,8 -> 7,7-7,8 | 3-6 -> 0 |

- Dunyo ochilishi (tekstura ochilgandan keyingi qismi): 2,7-3,0 -> 1,5-1,6 s.
- Mintaqalararo safar 2,4 km (60 m/s, ot tezligidan ~5 barobar): kech qurilgan joy va shahar yo'q. 21 km safarda tayyor joylar 79 -> 26 ta. Xotira: qisqa yo'lda 6-9 MB ko'proq (ko'proq joy oldindan tayyor), 21 km dan keyin 207 -> 204 MB.
- 550 m/s da (o'yinda bunday tezlik yo'q) shahar modellari 0.36 dagidan ko'proq kechikadi: bir chaqiriqda bittadan qo'yiladi.
- Uchburchak (haqiqiy, bo'sh MultiMesh siz): Samarqand 200 m 782 -> 784 ming, Chunsin 658 -> 674 (qaytgan daraxtlar), Moskva 15 m 598 -> 602. Videokarta yuki kamaymagan: 0.37 protsessor va qotishlar haqida.
- Tejab chizilgan kadr to'liq hisoblangani bilan solishtirildi (Kesh, Samarqand, Xonbaliq): o'rtacha siljish 0,07-0,15 piksel. Farq faqat 230 m dan narida, kadr chetida (30 600 dan 51 ta, 3 kadrgacha kechikish).
- Uzoqdagi jang (zarbalab hisob) 400 jangda yaqindagisi bilan: g'alaba 89,5% va 91%, omon qolgani 17,5 va 17,8, davomi 22,6 va 22,4 s.

## Tekshirildi, o'zgartirish kerak bo'lmadi (0.35)
Chizish buyrug'i 53-161 (juda kam), shu sababli HLOD foyda bermaydi. LOD, MultiMesh, ETC2 siqish, 64 m bo'lakli dunyo, fonda yuklash, shaderni oldindan qizdirish, navbatlab o'ylaydigan askarlar oldin ham bor edi. 30 000 kishilik jangda skript kadrga o'rtacha 3,8-6,0 ms (serverda, o'lchagich bilan), fizika 0,8 ms dan kam.

## Qolgan og'ir joylar
- Haqiqiy telefonda FPS, qizish va batareya hali o'lchanmagan: hamma son serverdan.
- Uchburchak: dunyoda Yuqori 0,85-0,90 mln, Tejamkor 0,64-0,70 mln. Eng ko'pi yaqin odam va otlar, keyin yaqin o't. Kamaytirish ko'rinishga ta'sir qiladi: egasidan so'raladi.
- Balandlik xaritasi va uning nusxasi ~46 MB operativ xotira (`kod/olam.gd yer_yukla`): har kadr kerak.
- Dunyo birinchi ochilishi serverda ~4 soniya, ko'pi teksturani ochishga ketadi.
- Videokartani nomidan tanish taxminiy; xatosini `_moslash` tuzatadi, lekin faqat pastga.

## Tezlik tekshiruvi (0.39)
Egasi S20 Ultra 5G da ~20 FPS deb aytdi (o'zining taxmini, o'lchanmagan). Hamma son pastda serverdan (4 yadro, videokartasiz llvmpipe): uchburchak va buyruq soni ishonchli, videokarta vaqti emas.

**Hisoblagich xatosi (0.37 da yozilgan, 0.38 da yana unutilgan):** bo'sh (0 nusxali) MultiMesh chizilmaydi (Godot 4.8 `rasterizer_scene_gles3.cpp`: `instance_count == 0` bo'lsa o'tkaziladi), lekin statistika uni bir nusxa deb sanaydi. Samarqand darvozasi 230 m, Yuqori, bitta muzlatilgan kadr: ko'rsatilgan 1 468 163 uchburchak, haqiqiysi 653 232; buyruq ikkalasida 256. 0.38 dagi "1,45 -> 1,49 mln" ham shishgan. 0.39 dan `kod/jangchilar.gd tugat` bo'shlarini yashiradi: hisoblagich endi haqiqiy sonni ko'rsatadi, saralanadigan obyekt 838 -> 573. Rasm: vaqt va shader soati muzlatilganda 0 piksel farq (>2/255), shovqin ham 0. Skript vaqti farqsiz (chizmasdan o'lchangan, 5 sahna, navbatma-navbat 2 juft, farq shovqin ichida). Telefonda tezligi o'lchanmagan.

**Skript vaqti (0.38, chizmasdan, bir kadr):** yugurish 3,0 ms, yon kamera 2,1, jang 5,8, qamal 8,6, bozor 4,5. Profil: qamalda `jang.gd _askarlar` 75% (`jangchilar.chiz` 1,8 ms, askar o'ylashi 0,7, urushi 0,5, qolgani yuzlab askar uchun mayda hisoblar); dunyoda `dunyo.gd _chiz` 60-80% (`aholi.chiz` 1,2-2,7 ms, `jangchilar.chiz` 0,8-0,9). `chiz` dagi vaqtinchalik massivlarni olib tashlash bir odamga 0,3 mks (kadrga ~0,1 ms) beradi: arzimaydi, qilinmadi.

**Tekshirilib, qilinmaganlar:**
- Odam va ot uchun oraliq model (Godot `generate_lods`, 50%): 3-5 m da ko'rinadi (ot ko'kragidagi shokilalar yo'qoladi, yol shakli o'zgaradi). Rad.
- Ko'rinmaydigan odamlar soyasi: kadrga 9-13 kishi (~13 ming uchburchak). Arzimaydi.
- O't soyasi: o't umuman soya tashlamaydi. Oldingi "+268 ming" o'lchovi xato edi: yer guruhini yashirganda unda turgan quyosh ham o'chib, butun soya yo'qolgan.
- Teksturalar allaqachon siqilgan va mipmapli (`kod/siqiq.gd`).
- `project.godot` sozlamalari (chizish oqimi, Jolt fizikasi) qism orqali yetib bormaydi: dvijok ularni qism ulanishidan oldin o'qiydi. Faqat yangi APK bilan.
- Yer guruhlari (server, Yuqori, Samarqand darvozasi, soya bilan, shishgan hisoblagich bilan): odam va otlar 0,62 mln, uylar 0,39, o't va yer 0,50, relyef 0,06. Soya hammasi bo'lib ~17%.

**Sinov tugmasi (`kod/olchov.gd`, Sozlamalar):** yangi dunyoda (har telefonda bir xil: Samarqand darvozasidan 230 m, 95-kun, 10:00, 14 otliq, 6 kamonchi) kamera qimirlamay turadi; o'zi moslashuv o'chiriladi, kadr chegarasi va V-Sync olinadi. 4 s isinish, keyin 7 sinov, har biri 1,5 s kutish va 6,5 s o'lchash: hozirgi, yarim tiniqlik, soyasiz, o'tsiz, odamlarsiz, shahar uylarisiz, 3D chizilmasa. Jadval: FPS, kadr, sekin 5%, skript, chizish (protsessor), videokarta (Android'da bo'lmasa "-"), uchburchak, buyruq va bitta xulosa. Sinov paytida `H.sinov` saqlovni to'sadi; yopilganda dunyo daraxtdan olinadi, `H.s` aynan eski lug'at qaytadi, tiniqlik, `Jangchilar.lod`, kadr chegarasi, V-Sync qaytadi. Serverda oxirigacha yurgizildi (`sinov_t`): saqlov fayli yozilmadi, holat teng, qarorgohga qaytdi.

## Sinov natijasi (0.39)
Qism `q40.pck` 134 076 bayt (o'zgargan 4 skript, yangi `kod/olchov.gd`, `versiya.json` va oldingi commitdagi `malumot/lab.json` 45 KB: lab-sinxron tahlili, hali hech kim o'qimaydi). Xarita qulfi: 191 joy, 72 davlat, 272 yo'l, 193 qishloq, 10716 uy, farq 0.
To'liq to'plam: 16 yo'ldan 16 tasi yetdi, 29 jang va qamal oxirigacha bordi, darvoza 8 dan 8, to'siq 6 dan 6. Uch jangda yutqazildi (`turish qaroqchi`, `turish_temur husayn`, `tepalik_temur_hujum ilyos`): natija tasodifga bog'liq: qayta yurgizilganda toza 0.38 `tepalik_temur_hujum` ni yutqazdi, 0.39 yutdi, `turish qaroqchi` da aksincha; `turish_temur husayn` (45 ga 240) ikkalasida yutqazildi.
`uy` sinovida eski tasodifiy holatlar chiqdi: eshik oldida odam turib qolsa chiqish tugmasi chiqmaydi (odamlar `randf` bilan yuradi), uydagi odam bir joyda (-4,35; 2,42) to'siq ichiga kiradi, dunyoga qaytmay bozor oynasi xato beradi. Ikki bir xil nusxada navbatma-navbat 30 tadan: toza 0.38 kodida 2 marta, faqat `jangchilar.gd` o'zgarishi bilan ham 2 marta. Hammasi bo'lib yangi kodda 39 tadan 6, toza 0.38 da 59 tadan 2. `jangchilar.gd` faqat chizishga tegadi, tasodifiy son olmaydi. "To'siq ichida" 0.38 kodida ham chiqdi: oldin yozilmagan, tuzatish kerak (sinov xatosimi yoki o'yindami, aniqlanmagan).
Sinov tugmasi serverda oxirigacha yurgizildi (yuqorida). Telefonda hech narsa o'lchanmagan.

## Sinov natijasi (0.38)
To'liq to'plam: 16 yo'ldan 16 tasi, darvoza, to'siq, jang va qamallar joyida. Ikki eski tasodifiy holat chiqdi: `uy` (eshikda chiqish tugmasi; teng sharoitda 0.37 da 5 tadan 1, 0.38 da 7 tadan 1 marta) va `jism` sakrash balandligi. Xarita qulfi: farq 0.
21 yuzning hammasi ko'zi ochiq va yumuq holda rasmda ko'rildi; o'yin shaderida ko'z qisish 90 kadrlik ketma-ketlikda tekshirildi. Uchburchak (yaqin model): Temur 45 303, boshqalar 14 400-23 700. Samarqand yonida Yuqori darajada: uchburchak 1,45 -> 1,49 mln (0.39: hisoblagich xatosi bilan shishgan, haqiqiysi ~0,65 mln), chizish buyrug'i 323 -> 336, videoxotira 540 -> 580 MB (0.37 -> 0.38). Telefonda hech narsa o'lchanmagan. Lab-sinxron o'yinda YO'Q.

## Sinov natijasi (0.37)
To'liq to'plam yakuniy kodda: 16 yo'ldan 16 tasi, darvoza, to'siq, jang va qamallar joyida. Bitta qator chiqdi, "karvon tunamadi": to'da yo'lovchini quvib, tunayotgan karvonga ~107 m yaqinlashsa karvon qochadi (o'yinning o'z qoidasi). Teng sharoitda 0.36 kodida ham, 0.37 da ham 94 tadan 6 marta. Sinovda endi qaroqchisiz tekshiriladi: 20 dan 20. `jism` dagi eski "sakrash" holati: urug' bilan 0.36 da 16 tadan 4, 0.37 da 16 tadan 3 marta.
Yangi `motor` sinovi: indeks, yuklash va chiqarish, qaytganda aynan o'zi, orqa ip navbati, uzoqdagi jang, ikki masofaning mustaqilligi, yozuvni siljitish. Rasm (odamsiz) 0.36 bilan: Samarqand 56, Moskva 0, qaroqchi yo'li (Ultra) 0, Buxoro ichi (Ultra) 63 piksel farq; Chunsin 0,72% (qaytgan daraxtlar). Xarita qulfi: 191 joy, 72 davlat, 272 yo'l, 193 qishloq, 10716 uy, farq 0. Telefonda hech narsa o'lchanmagan (FPS, qizish, batareya).

## Sinov natijasi (0.36)
To'liq to'plam: 16 yo'l, darvoza, to'siq, jang va qamallar joyida. "karvondan o'ta olmadi" (Suchjou) bir marta chiqdi, qayta ikki yurishda chiqmadi: avvaldan bor tasodifiy holat. O'rta modellar ixchamlangach `sozlama, mahalla, uy, yuklash, darvoza, tosiq, qamal` qayta o'tdi. Telefonda FPS o'lchanmagan.

## Sinov natijasi (0.35)
To'liq to'plam: yo'llar 16 dan 16, janglar va qamallar joyida. Bitta qator chiqdi, "suruv hurkmadi": sinovning o'zi chegarada edi (0.34 kodida ham 20 dan 2). To'plam ketgandan keyin `kod/asosiy.gd` da ikki joy (bir sahnada bir pog'ona, tozalash faqat dunyoda) o'zgardi; `sozlama`, `yuklash`, `jism` qayta o'tdi.
Yuqori daraja 0.34 bilan bir xil: 5 sahnada 0 piksel farq (telefondagi siqilgan teksturalar bilan), holat izlari teng (Samarqand, Ilyos jangi). Uch aylanish (dunyo, xarita, uy, jang, saroy, qarorgoh): obyekt va xotira o'smadi.
Videoxotira, serverda, siqilgan teksturalar bilan (0.34 -> 0.35), yolg'iz ochilganda: Tejamkor dunyo 272 -> 149 MB, jang 224 -> 101, saroy 252 -> 119, menyu 142 -> 106. O'rta va Yuqori dunyo 273 -> 265, menyu 142 -> 106. Ketma-ket o'ynaganda teksturalarning eng ko'pi: Tejamkor 265 -> 124 MB, O'rta 268 -> 235, Yuqori 268 -> 267. Ochilish vaqti deyarli o'zgarmadi.

## Sinov natijasi (0.34)
To'liq to'plam yakuniy skriptlarda: yo'llar 16 dan 16, janglar va qamallar joyida; "karvondan o'ta olmadi" bir marta chiqdi, 2 marta qayta yurgizilganda takrorlanmadi (tasodifiy, oldin ham bo'lgan). To'plam ketayotganda faqat o't shaderi o'zgardi (hisob tartibi), u rasm bilan tekshirildi.
Bir xillik: 0.33 bilan holat izlari teng (dunyo: Samarqand, Buxoro, Xonbaliq; jang: Ilyos, Qozon, Samarqand, Kesh), 378 joyning uylari, ko'chalari va odamlari teng. O't shaderi 4 sahnada 0 bayt farq. Butun rasm (960x432) 7 sahnada 0-43 piksel farq qiladi: modelda aynan ustma-ust yotgan uchburchaklarning chizilish tartibi, ko'zga ko'rinmaydi.
Skript vaqti serverda, kadrga (0.33 -> 0.34): Samarqand yoni 5,6 -> 4,8 ms, Kesh 6,8 -> 5,9, jang 2,7 -> 2,4; Samarqandga chopib borishda eng uzun kadr (birinchisidan tashqari) 27 -> 10 ms, p99 8,7 -> 6,6. Videokarta: odam va ot modellarida hisoblanadigan nuqta ~40-50% kam (Temur 40%, uzoqdagi eng yengil model 20%), o't nuqtalarining ~25% i erta to'xtaydi (sanab chiqilgan, telefonda o'lchanmagan).

## Sinov natijasi (0.33)
Qism 6,45 MB (23 fayl). To'liq to'plam: yo'llar 16 dan 16, janglar va qamallar joyida. "Karvondan o'ta olmadi" bir marta chiqdi, 3 marta qayta yurgizilganda takrorlanmadi (tasodifiy, 0.29 da ham bo'lgan). To'plam boshlangach faqat `kod/mato.gd` o'zgardi (bukilishga qarshilik, sag'riga qaytish); shundan keyin `harakat`, `jism`, `ot`, `tosiq suchjou` qayta o'tdi. Taqlid: 0.32 yangilanishni topdi, yukladi, qayta ochilganda 0.33; paketdan menyu, dunyo, uy ko'rildi.
Oyoq sirpanishi (o'rtacha tezlik farqi): ot 50-80% dan 0-4% ga (faqat yo'rtishdan chopishga o'tish lahzasida 24% gacha), odam oddiy yurish va yugurishda 0-6%, yurishdan yugurishga o'tishda 15% gacha. Plash hisobi serverda kadrga ~0,25 ms. Telefonda o'lchanmagan.

## Sinov natijasi (0.32)
Yig'ilgan paketlar bilan ilova ochilishi taqlid qilindi (serverda, telefonda emas): asosdan 33 -> 34 va birdan 34+35 yuklash, yangi kod, ovoz va o'zgargan rasm ulanishi, buzuq hash rad etilishi, chala fayl, ochilmaydigan yangilanishdan uchinchi ochilishda qaytish. Kod va bitta ovoz o'zgarsa qism 0,04 MB, bitta rasm o'zgarsa 0,43 MB.

## Sinov natijasi (0.31)
Musiqa, saroy, uy, mahalla, qoida, `jism`, darvoza va janglar o'tdi; to'liq to'plam yurgizilmagan (faqat ovoz va fayl o'qish o'zgardi). Jangda musiqa boshqa ovozlardan ~5 dB past (yozib olib o'lchandi, tinglanmagan).

## Sinov natijasi (0.30)
To'liq to'plam: yo'llar 16 dan 16, qamal va janglar joyida. Bitta haqiqiy xato topildi va tuzatildi: uydagi odam manzilsiz qolsa skript xatosi (`kod/aholi.gd`). To'rt satr bir martadan chiqdi va qayta yurgizilganda takrorlanmadi (tasodifiy): "devordan sakrab", "sakrash balandligi", "karvondan o'ta olmadi", "bozor bo'sh". Yangi tekshiruv: qamalda shaharlik askardan qochadi. Ovozlar tinglanmagan, faqat tovush taniydigan dastur bilan tekshirilgan. Telefonda FPS o'lchanmagan.

## Sinov natijasi (0.29)
To'liq to'plam yakuniy kodda: yo'llar 15 dan 15, qamal va janglar joyida, skript xatosi yo'q. Uch satr bir martadan chiqdi va qayta yurgizilganda takrorlanmadi (tasodifiy): "hamrohlar baravar", "karvon tunamadi", "suruv hurkmadi". Avvalgi yurgizishlarda "karvondan o'ta olmadi" (7 dan 1), "vazir kelmadi" (4 dan 1) va `jism` dagi eski "sakrash balandligi" chiqqan. Yangi `darvoza` sinovi topib tuzattirganlari: yeldirgan ot yopiq darvozadan o'tib ketardi; hamrohlar devor tashqarisida qolardi (`_darvozadan`); devorsiz o'rda yonida skript xatosi. Samarqand ichi: uchburchak 0,92 dan 0,94 mln ga, chizish 100 dan 137 ga; daryo bo'yi 0,92-1,03 mln (o'zgarish 2% gacha). Telefonda FPS o'lchanmagan.

## Sinov natijasi (0.28)
To'liq to'plam o'tdi: yo'llar 15 dan 15, qamal va janglar joyida. Bitta xato: `hamroh` da "Temurni takrorlash" 4,0% (chegara 3%); ikki marta qayta yurgizilganda 0,1%, 0.27 kodida 0-1,2%: tasodifiy. Yangi tekshiruv (`mahalla`): buyum suvda, havoda yoki katta yo'lda turmasin; suvga tushganlari topilib tuzatildi. `tosiq moskva` da hamroh Temurga 0,8 m dan yaqin kelgan kadrlar 0-2 (1656 dan), 0.27 da 0: devor yonidagi buyumlar yo'lni toraytirgan. Uchburchak va chizish soni 0.27 bilan deyarli teng. Telefonda FPS o'lchanmagan.

## Sinov natijasi (0.27)
To'liq to'plamda yo'llar 15 dan 15, qamallar va qoidalar o'tdi, ikki xato chiqdi. (1) Uyi yo'q, bozori bor yagona joyda (Issiqko'l) xaridorning uyi topilmasdi: tuzatildi, 378 joy qayta ko'rildi. (2) `jism` da ot haqiqiy karvonga taqalib qolardi: sinov bo'sh yo'lga ko'chirildi. `jism` dagi "sakrash" qismi hali ham ba'zan yiqiladi, 0.26 kodida ham shunday. Aholi hisobi serverda kadrga ~1,1 dan ~2,1 ms ga oshdi (72 o'rniga 125 kishi). Telefonda o'lchanmagan.

## Sinov natijasi (0.26)
To'liq to'plam (yangi `uy` sinovi bilan) xatosiz tugadi, karvon sinovi 14 dan 14. To'plam boshlangach faqat ot modelining bo'yin vaznlari yumshatildi, ekranda ko'rildi. Yig'ilgan paketdan menyu, saroy, dunyo, uy va uydan dunyoga qaytish ochildi. `oyin.pck` 92,4 MB, APK sig'madi (0.20 APK qoldi). Telefonda FPS o'lchanmagan.

## Sinov natijasi (0.25)
To'liq to'plam xatosiz tugadi. Undan keyin faqat bitta narsa o'zgardi: hamrohlar kutayotgan voqea odamiga joy beradi (`kod/dunyo.gd`); shundan so'ng `hamroh`, `qissa`, `tosiq samarqand` qayta o'tdi. Karvon sinovi 14 dan 14. Yig'ilgan paketdan menyu, saroy va dunyo ochildi. Ot tumshug'i o'tlaganda yerdan ~0,2 m (oldin 1,25 m). Telefonda o'lchanmagan.

## 0.56 (versiya 57)
- Qamaldan qaytishda yuklanish ~64% da qotardi: `_qamal_davom` oynasi yuklanish tugamasdan pauza qo'yardi, `kod/yuklash.gd` ham to'xtardi. Endi yuklanish ekrani pauzada ham ishlaydi (`kod/asosiy.gd _och_sekin`). Sinov: `yuklash`.
- O'chirilgan `dunyo_k` ga murojaat; juda kichik garnizonda bo'sh guruh (`kod/jang.gd _qoshinlar, _himoyachilar`). Sinov: `binolar`.

## 0.55 (versiya 56)
- Jang tezligi: askarlar yurishi va chizishga tayyorlanishi orqa ipda (`kod/jang.gd _yur_hamma, _orqaga, _ipga, kut`). Ish faqat `RenderingServer.frame_pre_draw` da boshlanadi, tugma yoki keyingi kadr kelganda kutib olinadi; orqa ip `H.s` ga tegmasin (bo'lmasa o'yin yopilib qoladi). Serverda skript 6,0-6,5 ms dan 3,1 ms ga tushdi. Telefonda o'lchanmagan.
- Ob-havo: `H.havo(p)` joy va kunga qarab yomg'ir yoki qum bo'roni; dunyo, jang, kamon masofasi, ot, odamlar (`kod/aholi.gd _uyqu`).
- Qamalda qo'chqor (`asbob/taran.py`, `kod/qamal.gd _taran_yur`), "O'q yomg'iri" (`kod/jang.gd salvo*`), jangni qayta ko'rish (`kod/takror.gd`), 4 kamera (`H.KAM`), yutuqlar (`kod/shaxs.gd yutuqlar`).
- Xarita ko'rinishi (`kod/xarita.gd`, `shader/xarita.gdshader`); joylar, chegara va yo'llar o'zgarmagan. Kunduzgi yorug'lik (`kod/yer.gd vaqt_qoy`).
- 30 g'oya ro'yxati to'liq tekshirildi: yo'q bo'lgani faqat yuqoridagilar edi.

## 0.54 (versiya 55)
- Shahar uslublari: `kod/dunyo.gd` `USLUB`, `uslub(k)`; modellari `asbob/obida.py` (model/obida_*.glb). Qamalda ham shu uslub (`kod/qamal.gd` `olka`).
- Binolar (`kod/binolar.gd`): garnizon >= 60 bo'lsa 3 ta, >= 30 bo'lsa 2 ta. G'alaba `tugadi()` bo'lganda. Guruhlar devorning narigi tomoniga `qm.yollar()` bilan, ochilgan joy orqali boradi; yo'l ochilgach devor oldida to'xtamaydi.
- Olov: `asbob/olov_bl.py` (o'z gaz hisobi + Blender Cycles) -> rasm/olov.png, `Yer.alanga()`. Devor qulashi: `asbob/parcha_bl.py` (Blender qattiq jismlari) -> model/parcha.glb + malumot/parcha.json, `shader/parcha.gdshader`, bitta chizish. `PREMUL_ALPHA_FACTOR` bu renderda ishlamaydi.
- Sinov: `binolar`. Jami 113.

## 0.53 (versiya 54)
- Qish: ko'chada odam ikki barobar kam, varrak va dala ishi yo'q, mo'rilardan tutun (`kod/mahalla.gd` MORI, `tuta`), ko'cha gulxanida isinish (`kod/aholi.gd` `_isin`).
- Saroy so'rovlari (`kod/sorov.gd`, holatda `sorov`): himoya, bino, ta'mirlash, yengillik, askar, nikoh, yurish. Oynasi `kod/davlat.gd` `sorov`/`sorovlar`, dunyoda `_chopar` ko'rsatadi. Himoyaga javob berilmasa, eng kuchli bo'sh sarkarda ertasiga o'zi boradi; boshqalari 3 kunda eskiradi.
- Dushman: otliq ulushi qal'ada 0.3, kamonchisi kamroq, `zor()` 1.3 barobargacha; Temur yerlariga hujumning uchdan biri bekor bo'ladi.
- Jang: 4 buyruq va Taktika joystik yonida (`kod/hud.gd`).
- Sinov: `qish`, `ruxsat`. Jami 112.

## 0.52
- Qamal kunlari: `kod/topshiriq.gd` (och: karvon, suv: suv boshi, otish: manjaniq himoyasi), natijasi `holat.gd qamal_ishi`, hamladagi foydasi `jang.gd _qamal_foydasi`.
- Taktikalar: `kod/taktika.gd` (saf, pona, yarimoy, soxta, charx), oynasi `jang.gd taktika_oyna`; buyruq tugmasi uzoq bosilsa ham ochiladi.
- Otish tutuni: `kod/tutun.gd`, bitta MultiMesh, soni grafikaga qarab.
- Interfeys: 40 taklifdan hokimdan (31) boshqasi. Xarita kartasi, qidiruv, filtrlar; Davlatim: shaharlar, xabarlar; `kod/tugma_sozla.gd` tugma tartibi; `Ui.k` yozuv, `Ui.ajrat` rang.
- Tiqilish: ot tor eshikli hovlidan o'zi chiqadi (`dunyo.gd _berkdan_chiq`, 0,6 m katak), saroy va uydagi odamlar jihozda qotmaydi (`saroy.gd _odam_yur`, `tiq`).
- Sinovlar: hovli, interfeys, taktika x5, topshiriq x3.

## 0.51: ikki rejim, o'yin ichidagi sozlama, yengil O'rta grafika

- **Rejim**: `H.s.rejim` "hikoya" | "ochiq", saqlov alohida (`user://rejim_*.json`). Voqealar bir martadan, yengilgan hikoya qarorgohlari yo'qoladi (`H.yoqolgan`).
- **Ekranlar** (`kod/asosiy.gd`): dunyo saqlab turiladi (`dunyo_k`, xotirasi >= 7 GB telefonda), qaytish yuklanishsiz; xarita ochiq ekran ustida (`ostki`, `yop_xarita`). "Davlatim" oynasi `kod/davlat.gd`, sozlama `kod/sozlama.gd`, `sozlandi()` grafikani darrov almashtiradi.
- **O'rta grafika**: shaderlar `#ifdef YENGIL` (`Siqiq.soda`), 0,75 tiniqlik, 1536 soya. Serverda (llvmpipe) kadr ikki barobar yengil; telefonda FPS hali tasdiqlanmagan.
- **Saroy**: suhbat oynasi past, yuz ochiq, eshik tirqishi yopildi; Sarkardalar: bo'sh / yurishda. Xaritada sarkarda yo'lning qayerida ekani ko'rinadi.
- **Sinov (1 daqiqa)**: skript vaqti chizishsiz o'lchanadi, har sinov o'z yonidagi holat bilan solishtiriladi.

## 0.50: xarita to'ldirildi (egasi so'ragan, 01.01.2027)

- 191 -> 290 joy, 72 -> 120 davlat, 272 -> 512 yo'l, 193 -> 277 qishloq. Dunyo chegarasi o'zgarmagan (26-121 sharqiy uzunlik, 28-60 shimoliy kenglik).
- `asbob/joylar.py` (ro'yxat) -> `asbob/joy_qosh.py` (mavjud xaritaga faqat qo'shadi; `dunyo.py` hammasini qaytadan hisoblaydi, uni ishlatmang). Eski joy, yo'l, davlat va qishloqlarda farq 0. Yangi yo'l kirgan eski shaharlar chetida 10716 uydan 87 tasi olingan.
- `joylar.json` `eski`: [eski joylar soni, eski yo'llar soni, eski qishloqlar]: qishloq generatori shunga qarab eskilarini aynan qaytaradi.
- `viloyat.png`: joy raqami endi ikki bayt (r past, g yuqori), `shader/xarita.gdshader`.
- `asbob/xarita_qulf.json` yangi holat bilan yangilandi; qulf yana kuchda.
- Hukmdori aniq bilinmaganlarga umumiy unvon yozilgan ("Hamid beyi"). Askar soni va boj o'yin uchun tanlangan.

## 0.49: ot modeli, dum, plash, piyoda yurish

- **Ot**: `asbob/odam/ot_yangi.py` (kirish: 0.48 dagi `ot.res`, qayta ishlangan modelga ikkinchi marta qo'llanmaydi). Tartib: `ot_ol.gd -- ol` -> `ot_yangi.py` -> `ot_ol.gd -- yoz`. Suyaklar o'zgarmagan, `suyak.bin` bir xil chiqadi. Uchburchak: 21936/3098/830/615 -> 23636/3562/806/603.
- **Dum**: `shader/odam.gdshader` da (suyak 3): egilish ildizdan uchga o'sadi, tezlik va burilishga bog'liq.
- **Plash dog'i**: suratga bosilgan soya edi; `asbob/odam/plash_toza.py` (oddiy va Ultra surat).
- **Piyoda**: `_piyoda_yur` da gavda qiyalikka qarab engashadi. Yurish/yugurish kliplari avval ham bor edi, lekin otdan tushish 0.48 gacha ishlamagani uchun ko'rinmasdi.

## 0.48: telefondagi xatolar, tugmalar, Ultra tezligi, otni kuchaytirish

- **Otdan tushish**: `kod/hud.gd` `ot_tugma()` ni chaqiradi, u faqat `jang.gd` da bor edi; endi `dunyo.gd` da ham bor. Jangda tez ketayotganda bosilsa ot o'zi to'xtaydi (`tushadi`).
- **Plash**: GLES reliz yig'ilishida `ImageTexture.get_image()` float ma'lumotni 8 bitga tushiradi, shuning uchun suyaklar telefonda noto'g'ri o'qilardi. Endi suyaklar `malumot/suyak.bin` dan (`asbob/suyak.gd`; model o'zgarsa qayta yurgizing, `asbob/plash.gd` mosligini tekshiradi). Qoida: o'yin ichida `get_image()` ishlatilmaydi.
- **Xarobalar** (6 ta) ko'rinishi `qala` modelidan (`dunyo.gd bino()`); `qolip()` va xarita o'zgarmagan.
- **Toj/dubulg'a**: `shader/odam.gdshader` da bosh shakliga moslangan (`bosh_k`).
- **Ultra**: `asosiy.gd _sifat()`. Ulgurmasa tartib: uzoqdagilar 60% -> MSAA 4x dan 2x, SSAO yo'q, soya 4096 dan 2048, filtr (`Yer.yengil`, dastur yopilguncha) -> tiniqlik 60% gacha -> 35 FPS dan past bo'lsa 50% gacha. O'rta shahar modelining masofasi ham `lod` ga qaraydi.
  Serverda (llvmpipe) yengillatish ~6% beradi, lekin u telefon videokartasini aks ettirmaydi: haqiqiy foyda telefonda o'lchanmagan.
- **Tugmalar**: `hud.gd _yoy()`: hamma ekranda asosiy tugma atrofida yoy; buyruqlar (`AMR`) pastda. Sinov `tugma`: haqiqiy bosish, ustma-ustlik, 4 xil ekran eni.
- **Otni kuchaytirish**: `Shaxs.ot_chidam()`, `qurol.ot_kuch` (chegarasiz, narxi 120 + 60 x daraja).

## 0.47: jang fizikasi
- `kod/latta.gd`: yaqinda (32 m) halok bo'lganning gavdasi 16 nuqtali Verlet fizikasi bilan yiqiladi, suyaklari 24 x 56 teksturada shaderga boradi (`INSTANCE_CUSTOM.w = 2 + o'rin`). Bir vaqtda 2-6 tasi hisoblanadi (grafikaga qarab), qolganlari tayyor harakat bilan yiqiladi. Yotib qolgani hisoblanmaydi.
- Sinov: `asbob/latta_sinov.gd` (rasm yo'li berilsa, kadrlarni chizadi).
- Tirik qolgani zarbadan silkinadi (`turt`), uchgani chalqancha yiqiladi, o'q haqiqiy shaklda.
- Ochiq dunyo: qiyalikka qarab sakraganda sakrash bekor bo'lmaydi (`_balandlik`); `jism` sinovi endi tasodifga bog'liq emas.
- Oti bilan birga yiqilgan chavandoz, Temurning o'zi va yiqilib yana turadiganlar hali tayyor harakatda.

## 0.46: binolar va qarorgoh
- `asbob/naqsh.py`: girih, islimiy, turkman guli (o'zini tekshiradi: `python3 asbob/naqsh.py`). `asbob/qatlam.py` (loy, paxsa, g'isht, koshin, gumbaz, o'yma, kigiz, bannoiy, gilam) va `asbob/saroy.py` (koshin, yog'och) shundan foydalanadi.
- `asbob/meros.py`: yangi o'tov, `lager` (chodir, nayzalar, qozon, tug'lar), darvoza panellari, har uyning tusi va eshik bo'yog'i. O'rni, o'lchami va to'siqlari o'zgarmagan. Hamma model birga 0.45 dan og'ir emas.
- Qarorgoh va sahnalar o'tovi `Yer.bino_mat()` bilan chiziladi, `rasm/otov.jpg` endi ishlatilmaydi.

## 0.45: 20 personaj va sovutlar
Hammasi Blenderda noldan yasaldi (`asbob/odam_bl`). O'rtacha uchburchak 4 darajada: 19142, 2612, 584, 149 (0.44 da 19413, 2694, 600, 154). Oddiy odamlar kiyimi endi o'sha davr bo'yoqlaridan tanlanadi (`shader/odam.gdshader`). Sinov etik tagi yerga tegishini ham tekshiradi.

## Sinov natijasi (0.24)
To'liq to'plam xatosiz tugadi. Shundan keyin faqat tungi osmon rangi va tundagi deraza rangi o'zgardi, ekranda ko'rildi. Yig'ilgan paketdan ochilish animatsiyasi, menyu, saroy va dunyo ochildi. Saroy 0,46-0,48 mln uchburchak, 120 dan kam chizish; Samarqand yoni 1,03-1,05 mln (0.23 da shu joyda 1,05). Ovozlar yasalgan, quloq bilan eshitilmagan.

## Sinov natijasi (0.23)
To'liq to'plam o'tdi, faqat karvon sinovi bir joyda yiqildi (yuqoridagi ma'lum kamchilik). `tik` sinovida hamrohlar qoyadagi toshlar orasida osilib qolardi: tuzatildi, 8 martadan 8 tasi o'tdi. `jism` sinovida "sakrash" qismi vaqti-vaqti bilan yiqiladi, 0.22 kodida ham (5 dan 1): 4-bosqichda ko'riladi. Temur yiqilganda qo'shin ruhi (12 soniyadan keyin): sarkardasiz 53, sarkarda bilan 82. O't barglari shu to'plamdan keyin qalinlashtirildi (faqat model), keyin paket ichidan dunyo, jang va saroy ko'rildi.

## Sinov natijasi (0.22)
To'liq to'plam o'tdi, faqat yuqoridagi karvon sinovi bir joyda (suchjou) yiqildi. Paket ichidan dunyo, jang va saroy ochildi. Buyruqlar: `asbob/sinov.sh`, `TQ_KALIT=<kalit papkasi> asbob/chiqar.sh`.

## Keyingi qadam
Egasidan Sozlamalar -> "Sinov (1 daqiqa)" jadvalining rasmini olish (S20 Ultra 5G). Keyingi tezlashtirish o'sha sonlarga qarab: 3D chizilmaganda ham sekin bo'lsa skript (qamal `_askarlar`, dunyo `aholi.chiz`), bo'lmasa eng katta yengillik bergan qatlam. Keyin: yuz boshqaruvchisi va lab-sinxron ("Yuzlar va mimika" bo'limi), so'ng odamlar, kiyim va otlar, so'ng tabiat va shimoliy shaharlar. Undan keyin eski rejadagi 6-bosqich (yorug'lik), 7 (HUD va kamera), 8 (telefon sinovi).
