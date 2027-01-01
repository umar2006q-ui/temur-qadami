"""1360-yillar joylari -> malumot/joylar.json. Ishga tushirish: python3 asbob/joylar.py
Manba: Iranica va Vikipediya maqolalari (Sufid, Kart, Sarbadar, Muzaffarid, Jalayirid, White Horde, Moghulistan, Mamluk, Eretna, Karaman, Ottoman, Aq/Qara Qoyunlu, Georgia, Trebizond, Yuan, Köke Temür, Ming Yuzhen, Zhang Shicheng, Phagmodrupa, Guge), koordinatalar haqiqiy.
Askar soni va boj o'yin uchun tanlangan, tarixiy raqam emas. tur: shahar, qala, orda (o'tovlar), xaroba"""
import json
# kalit: nom, uzunlik, kenglik, davlat, tur, askar, boj, izoh
J='''kesh|Kesh|66.83|39.06|temur|shahar|0|4|Barloslar yurti, uyingiz. Qarorgohingiz shu yerda.
samarqand|Samarqand|66.97|39.65|mogul|shahar|150|12|Movarounnahrning yuragi. Hozir mo'g'ul noiblari qo'lida.
buxoro|Buxoro|64.42|39.77|buxoro|shahar|90|9|Shaharni sadrlar va ulamolar boshqaradi.
termiz|Termiz|67.28|37.25|termiz|qala|45|5|Sayyidlar shahri, Amudaryo kechuvi shu yerda.
hisor|Hisor|68.55|38.52|hisor|qala|50|4|Tog' og'zidagi mustahkam qal'a.
xuttalon|Xuttalon|69.6|37.75|xuttalon|qala|65|5|Amir Kayxusrav yurti, otlari mashhur.
badaxshon|Badaxshon|70.58|37.12|badaxshon|qala|70|6|Tog' shohlari o'zini Iskandar avlodi deydi. La'l konlari bor.
xojand|Xo'jand|69.62|40.28|jaloyir|qala|80|7|Sirdaryo bo'yidagi qal'a, jaloyir amirlari qo'lida.
toshkent|Toshkent|69.24|41.3|mogul|shahar|85|7|Dashtga ochilgan darvoza. Mo'g'ullar shu yerdan o'tadi.
andijon|Andijon|72.34|40.78|mogul|qala|70|6|Farg'ona vodiysining sharqiy qal'asi.
balx|Balx|66.9|36.76|husayn|qala|0|8|Amir Husayn tiklayotgan qadimiy qal'a.
andxud|Andxud|65.12|36.95|apardi|qala|35|3|Cho'l chetidagi savdo shaharchasi.
shibirgon|Shibirg'on|65.75|36.67|apardi|qala|55|4|Apardi amirlari qal'asi.
kobul|Kobul|69.17|34.53|husayn2|qala|75|7|Hindiston yo'lidagi tog' shahri, Husayn odamlari qo'lida.
gazna|G'azna|68.42|33.55|husayn2|qala|45|3|Bir vaqtlar poytaxt edi, hozir kichik qal'a.
qandahor|Qandahor|65.7|31.61|kart|qala|70|6|Hirot bilan Hind orasidagi darvoza.
hirot|Hirot|62.2|34.35|kart|shahar|170|13|Kartlar poytaxti. Malik Muizziddin Husayn devorlarini baland qilgan.
sarahs|Saraxs|61.15|36.53|kart|qala|40|3|Cho'l yo'lidagi to'xtash joyi.
marv|Marv|62.17|37.66|jovun|xaroba|25|2|1221-yilda mo'g'ullar vayron qilgan ulug' shahar. Xarobalarida qaroqchilar ham yashirinadi.
tus|Tus|59.5|36.48|jovun|qala|75|6|Jovun-i Qurbon mo'g'ullari markazi.
kalot|Kalot|59.75|37.0|jovun|qala|60|3|Tabiiy qoya qal'a. Tarixda olish eng qiyin joylardan biri.
nishopur|Nishopur|58.8|36.21|sarbador|shahar|80|7|Feruza konlari shahri.
sabzavor|Sabzavor|57.68|36.21|sarbador|qala|110|7|Sarbadorlar poytaxti. Shoh yo'q, xalq qurollangan.
astrobod|Astrobod|54.43|36.84|vali|qala|80|6|Amir Vali poytaxti, Kaspiy bo'yida.
domgon|Domg'on|54.35|36.17|vali|qala|40|3|Amir Vali sarbadorlardan tortib olgan.
sari|Sari|53.06|36.57|mozandaron|qala|60|5|Mozandaron o'rmonlari orasida.
ray|Ray|51.45|35.59|jaloiriy|qala|50|4|Mo'g'uldan keyin kichrayib qolgan qadimiy shahar.
sultoniya|Sultoniya|48.8|36.43|jaloiriy|shahar|90|8|Elxoniylar qurgan ulkan gumbazli shahar.
hamadon|Hamadon|48.52|34.8|jaloiriy|qala|60|5|Eron tog'laridagi savdo shahri.
tabriz|Tabriz|46.3|38.07|jaloiriy|shahar|180|15|Shayx Uvays Jaloyiriy poytaxti, eng boy bozorlardan biri.
bagdod|Bag'dod|44.6|33.31|jaloiriy|shahar|160|14|Dajla bo'yidagi qadimiy xalifalar shahri.
shamaxi|Shamaxi|48.64|40.63|shirvon|shahar|90|8|Shirvonshoh Kovus poytaxti, ipagi mashhur.
boku|Boku|49.84|40.37|shirvon|qala|55|5|Dengiz bo'yidagi qal'a.
darband|Darband|48.29|42.06|shirvon|qala|70|5|Temir darvoza: Kavkaz bilan dengiz orasidagi devor.
isfahon|Isfahon|51.67|32.65|muzaffar|shahar|150|13|Shoh Mahmud Muzaffariy shahri.
yazd|Yazd|54.37|31.9|muzaffar|shahar|80|7|Cho'l o'rtasidagi to'quvchilar shahri.
sheroz|Sheroz|52.53|29.6|muzaffar|shahar|160|13|Shoh Shujo poytaxti. Hofiz Sheroziy shu yerda yashaydi.
kirmon|Kirmon|57.08|30.28|muzaffar|qala|90|7|Janubiy yo'llar qal'asi.
zaranj|Zaranj|61.86|30.96|seyiston|qala|65|5|Seyiston maliklari. Temur yoshligida shu yerda yaralangan deyishadi.
hurmuz|Hurmuz|56.6|28.6|hurmuz|qala|70|10|Hind dengizi savdosi darvozasi.
urganch|Urganch|59.15|42.32|xorazm|shahar|170|13|Husayn So'fi poytaxti, dashtdagi eng boy shahar.
kat|Kat|60.75|41.69|xorazm|qala|65|5|Xorazmning eski poytaxti.
xeva|Xeva|60.36|41.38|xorazm|qala|50|4|Qizilqum chetidagi qal'a.
signoq|Sig'noq|66.95|44.16|oqorda|shahar|140|9|Oq O'rda xonlari poytaxti.
savron|Savron|67.77|43.52|oqorda|qala|60|4|Baland devorli dasht qal'asi.
yassi|Yassi|68.27|43.3|oqorda|shahar|45|5|Xoja Ahmad Yassaviy qabri shu yerda.
otror|O'tror|68.3|42.85|oqorda|qala|75|6|Mo'g'ul bosqini 1219-yilda shu yerdan boshlangan.
sayram|Sayram|69.76|42.3|mogul|qala|50|4|Tog' etagidagi eski shahar.
taroz|Taroz|71.37|42.9|mogul|xaroba|30|2|Talas bo'yidagi tashlandiq shahar.
issiqkol|Issiqko'l|77.2|42.35|mogul|orda|80|4|Ko'l bo'yidagi yaylov va qal'acha.
olmaliq|Olmaliq|80.4|44.1|mogul|orda|180|10|Mo'g'uliston xoni o'rdasi.
qashqar|Qashqar|75.99|39.47|duglat|shahar|120|9|Dug'lot amirlari shahri.
yorkand|Yorkand|77.24|38.42|duglat|qala|70|6|Taklamakon chetidagi voha.
oqsu|Oqsu|80.26|41.17|duglat|qala|65|4|Tyanshan etagidagi qal'a.
xotan|Xo'tan|79.93|37.11|duglat|shahar|75|7|Nefrit va ipak shahri.
saroychiq|Saroychiq|51.7|47.45|oltin|shahar|110|8|Yoyiq daryosi bo'yida, xonlar dafn etiladigan joy.
hojitarxon|Hojitarxon|48.0|46.45|oltin|shahar|130|10|Edil quyilishidagi savdo shahri.
saroy|Saroy|47.4|47.3|oltin|shahar|180|14|Oltin O'rda poytaxti. Hozir taxt uchun kurash ketyapti.
dasht|Ulug' tog' o'rdasi|67.0|47.4|oqorda|orda|90|4|Dashti Qipchoqning yozgi yaylovi.
kashmir|Srinagar|74.8|34.12|kashmir|shahar|110|9|Kashmir sultoni Shihobiddin shahri.
lohur|Lohur|74.32|31.55|dehli|shahar|130|10|Dehli sultonligining shimoliy darvozasi.
multon|Mo'lton|71.47|30.2|dehli|shahar|140|11|Hind daryosi vodiysidagi katta shahar.
dehli|Dehli|77.21|28.65|dehli|shahar|200|20|Feruzshoh Tug'luq poytaxti: boylik va fillar.
tiflis|Tiflis|44.8|41.72|gurjiston|shahar|120|9|Gurjiston poytaxti. Tog'lar orasidagi mustahkam shahar, Temur unga bir necha marta yurish qilgan.
kutaisi|Kutaisi|42.7|42.25|gurjiston|qala|65|5|G'arbiy Gurjiston qal'asi, o'rmonli tog'lar ortida.
trabzon|Trabzon|39.72|40.95|trabzon|shahar|80|9|Qora dengiz bo'yidagi kichik imperiya poytaxti, ipak yo'lining bandargohi.
erzurum|Erzurum|41.27|39.9|eretna|qala|60|5|Baland sovuq yaylovdagi qal'a, Anatoliya darvozasi.
arzinjon|Arzinjon|39.49|39.74|eretna|qala|65|6|Frot boshidagi shahar, gazlamasi mashhur.
sivas|Sivas|37.02|39.75|eretna|shahar|120|10|Eretna beyligi markazi. 1400-yilda Temur shu qal'ani olgan.
qaysariya|Qaysariya|35.48|38.73|eretna|shahar|90|8|Erjiyas tog'i etagidagi savdo shahri.
arjish|Arjish|43.35|39.03|qoraqoyunli|qala|75|5|Van ko'li bo'yida, Qora Qo'yunli turkmanlari qarorgohi.
mosul|Mosul|43.13|36.34|qoraqoyunli|shahar|100|9|Dajla bo'yidagi shahar, turkmanlar uni Jaloyiriylardan talashadi.
boyburt|Boyburt|40.22|40.26|oqqoyunli|qala|60|4|Oq Qo'yunli turkmanlari qal'asi. Keyin ular Temur tomonida bo'ladi.
mordin|Mordin|40.73|37.31|artuqiy|qala|100|7|Baland qoya ustidagi qal'a. Olish juda qiyin.
omid|Omid|40.23|37.91|artuqiy|shahar|90|7|Qora tosh devorli shahar, Dajla bo'yida.
ruho|Ruho|38.79|37.16|misr|qala|60|5|Frot ortidagi chegara shahri.
tikrit|Tikrit|43.68|34.6|jaloiriy|qala|65|4|Dajla ustidagi tik qoya qal'a. Temur uni 1393-yilda qamal qilgan.
hilla|Hilla|44.43|32.48|jaloiriy|shahar|60|6|Qadimiy Bobil yonidagi xurmozor shahar.
basra|Basra|47.75|30.42|jaloiriy|shahar|70|8|Xurmozorlar orasidagi bandargoh, Hind dengiziga yo'l.
elbiston|Elbiston|37.19|38.2|zulqadir|qala|80|5|Zulqadir turkmanlari markazi, Misr bilan Anatoliya orasida.
sis|Sis|35.81|37.45|kilikiya|qala|70|6|Kilikiya arman qirolligining so'nggi poytaxti.
halab|Halab|37.16|36.2|misr|shahar|170|14|Tepalik ustidagi ulkan qal'a. Temur 1400-yilda shu yerda Shom qo'shinini yengan.
hims|Hims|36.72|34.73|misr|qala|75|6|Shom yo'lining o'rtasidagi qal'a.
tarobulus|Tarobulus|35.88|34.42|misr|qala|80|8|O'rta yer dengizi bandargohi.
dimashq|Dimashq|36.3|33.51|misr|shahar|180|17|Shomning yuragi, bog'lar va ustalar shahri.
tadmur|Tadmur|38.27|34.55|arab|xaroba|40|3|Cho'l o'rtasidagi qadimiy ustunli shahar xarobasi, badaviy arablar makoni.
rahba|Rahba|40.42|35.03|misr|qala|55|4|Frot bo'yidagi chegara qal'asi.
quddus|Quddus|35.23|31.78|misr|shahar|80|7|Uch din uchun muqaddas shahar.
karak|Karak|35.7|31.18|misr|qala|85|5|O'lik dengiz ustidagi salibchilar qurgan qal'a.
gazza|G'azza|34.45|31.5|misr|qala|55|5|Misr bilan Shom orasidagi darvoza.
qohira|Qohira|31.24|30.05|misr|shahar|200|20|Misr sultoni poytaxti. O'sha davrning eng katta shaharlaridan biri, yonida ehromlar.
iskandariya|Iskandariya|29.95|31.15|misr|shahar|120|13|Dengiz savdosi bandargohi. 1365-yilda salibchilar talagan.
dimyot|Dimyot|31.8|31.38|misr|qala|60|6|Nil quyilishidagi bandargoh qal'a.
konya|Konya|32.49|37.87|qaramon|shahar|120|9|Saljuqiylarning eski poytaxti, Jaloliddin Rumiy qabri shu yerda.
larende|Larende|33.22|37.18|qaramon|qala|70|5|Qaramon beylari markazi.
anqara|Anqara|32.86|39.93|usmonli|qala|90|7|Tepalikdagi qal'a. 1402-yilda Temur bilan Boyazid jangi shu yaqinda bo'lgan.
bursa|Bursa|29.06|40.17|usmonli|shahar|160|13|Usmonlilar poytaxti, Uludog' etagidagi ipak shahri.
adirna|Adirna|26.6|41.68|usmonli|shahar|110|9|Bo'g'oz ortidagi, Usmonlilar yaqinda olgan shahar.
kostantiniya|Kostantiniya|28.9|41.05|vizantiya|shahar|190|18|Vizantiya poytaxti. Devorlarini ming yil davomida kam qo'shin buzib kirgan.
kutohiya|Kutohiya|29.98|39.42|germiyon|qala|85|6|Germiyon beylari markazi.
ayosuluq|Ayosuluq|27.4|37.95|oydin|qala|75|7|Egey dengizi bo'yidagi Oydin beyligi shahri.
izmir|Izmir|27.18|38.43|ritsar|qala|90|8|Dengiz bo'yidagi ritsarlar qal'asi. Temur 1402-yilda uni ikki haftada olgan.
kastamonu|Kastamonu|33.78|41.38|jandar|qala|75|6|Jandar beyligi, mis konlari bor.
kafa|Kafa|35.38|45.05|genuya|shahar|90|12|Genuyalik savdogarlar shahri, Qora dengizning eng boy bozori.
azoq|Azoq|39.42|47.12|oltin|qala|80|9|Don quyilishidagi savdo shahri. Temur 1395-yilda olgan.
majar|Majar|44.1|44.8|oltin|shahar|80|6|Kavkaz shimolidagi dasht shahri.
oqkirmon|Oqkirmon|30.4|46.2|oltin|qala|60|6|Dnestr quyilishidagi qal'a, O'rdaning g'arbiy chekkasi.
qaroqchi|Qaroqchilar uyasi|65.55|39.25|qaroqchi|orda|0|0|
soliqchi|Mo'g'ul soliqchilari|68.75|39.95|mogul|orda|0|0|
emil|Emil|83.0|46.6|mogul|orda|70|4|Tarbag'atoy etagidagi yaylov: Chig'atoyxon yurti.
kucha|Kucha|82.96|41.72|duglat|qala|60|5|Ipak yo'lidagi qadimiy voha, qizil qoyalar ostida.
charchan|Charchan|85.53|38.13|duglat|xaroba|25|2|Taklamakon janubidagi qum bosgan shaharcha.
beshbaliq|Beshbaliq|89.2|43.95|mogul|qala|85|6|Uyg'ur idiqutlarining yozgi poytaxti.
turfon|Turfon|89.18|42.95|turfon|shahar|95|7|Olovli tog'lar ostidagi uzumzor voha. Yer osti ariqlari mashhur.
lop|Lop|88.17|39.02|turfon|qala|35|3|Marko Polo cho'lga kirishdan oldin shu yerda dam olgan.
qumul|Qumul|93.51|42.82|qumul|qala|70|5|Cho'l o'rtasidagi voha, qovuni bilan mashhur.
oyrot|Oyrot o'rdasi|95.4|47.1|oyrot|orda|150|6|O'rmon va dasht mo'g'ullari, xonga har doim ham bo'ysunmaydi.
qoraqurum|Qoraqurum|102.83|47.2|yuan|shahar|190|12|Chingizxon avlodlarining eski poytaxti.
kerulen|Kerulen o'rdasi|109.16|47.1|yuan|orda|130|6|Chingizxonning tug'ilgan yurti.
xaraxoto|Qoraxoto|101.15|41.77|yuan|qala|60|4|Etzin daryosi bo'yidagi qora shahar: cho'l ichidagi so'nggi suv.
ongut|Ongut|110.7|41.7|yuan|qala|75|5|Buyuk dasht chegarasidagi savdo shahri.
shangdu|Shangdu|116.18|42.36|yuan|shahar|160|11|Yuan xonlarining yozgi saroyi. 1358-yilgi yong'indan keyin qayta tiklanmagan.
xonbaliq|Xonbaliq|116.4|39.92|yuan|shahar|320|26|Dadu, hozirgi Pekin. Buyuk xon To'g'on Temur poytaxti.
datun|Datun|113.3|40.08|kuku|qala|120|8|Shimoliy chegarani qo'riqlovchi qal'a.
tayyuan|Tayyuan|112.55|37.87|kuku|shahar|180|11|Ko'ko Temur qo'shinining tayanchi.
loyan|Loyan|112.45|34.65|kuku|shahar|170|12|Qadimiy to'qqiz sulola poytaxti.
bianlyan|Bianlyan|114.31|34.8|kuku|shahar|180|13|Hozirgi Kayfen. Eski Sun poytaxti.
tszinan|Tszinan|117.0|36.65|yuan|shahar|140|10|Buloqlar shahri.
chanan|Chan'an|108.94|34.27|shensi|shahar|210|15|Hozirgi Sian. Ipak yo'li shu yerdan boshlanadi.
ninsya|Ninsya|106.27|38.47|shensi|qala|90|6|Sariq daryo bo'yidagi eski Tangut poytaxti.
lanchjou|Lanchjou|103.83|36.06|shensi|qala|80|6|Sariq daryo kechuvidagi qal'a.
lyanchjou|Lyanchjou|102.63|37.93|gansu|qala|85|6|Gansu yo'lagidagi ot bozori.
ganchjou|Ganchjou|100.45|38.93|gansu|shahar|110|8|Yotgan Budda ibodatxonasi shahri.
dunxuan|Dunxuan|94.66|40.14|gansu|shahar|80|7|Ming g'or ibodatxonalari, ikki cho'l yo'li shu yerda qo'shiladi.
sinin|Sinin|101.78|36.62|gansu|qala|65|5|Tibet tog'lariga chiqish darvozasi.
lxasa|Lxasa|91.12|29.65|tibet|shahar|100|8|Tibetning muqaddas shahri.
nedon|Nedon|91.77|29.23|tibet|qala|120|7|Pagmodru hukmdorlari qarorgohi.
sakya|Sakya|88.02|28.9|sakya|qala|75|6|Bir vaqtlar butun Tibetni boshqargan ibodatxona.
guge|Guge|79.67|31.48|guge|qala|60|4|Qoya ustidagi g'or saroylar podsholigi.
nagchu|Nagchu|92.06|31.48|tibet|orda|55|3|Baland yaylov: qo'tos boquvchilar qarorgohi.
chamdo|Chamdo|97.17|31.14|tibet|qala|60|4|Chuqur daryolar orasidagi sharqiy Tibet qal'asi.
chendu|Chendu|104.07|30.66|sya|shahar|170|14|Sichuan vodiysi: ipak va choy yurti.
chunsin|Chunsin|106.55|29.56|sya|shahar|180|12|Ikki daryo quyilgan joydagi tog' shahri, Sya poytaxti.
syanyan|Syanyan|112.14|32.02|min|qala|200|10|Mo'g'ullar olti yil qamal qilgan mashhur qal'a.
uchan|Uchan|114.3|30.55|min|shahar|180|13|Yanszi bo'yidagi katta bandargoh.
intyan|Intyan|118.78|32.05|min|shahar|300|24|Hozirgi Nankin. Chju Yuanchjan bu yerda yangi sulola tuzyapti.
xanchjou|Xanchjou|120.1|30.25|chjan|shahar|190|18|Marko Polo dunyodagi eng go'zal shahar degan.
suchjou|Suchjou|120.4|31.3|chjan|shahar|200|17|Kanallar va ipak shahri, Chjan Shichen poytaxti.
ilyos|Ilyosxo'ja qo'shini|69.05|40.88|mogul|orda|0|0|
ukek|Ukek|46.0|51.4|oltin|shahar|95|8|Edil bo'yidagi hunarmandlar shahri. Temur uni 1395-yilda olgan.
muxshi|Muxshi|43.69|53.87|oltin|qala|75|6|O'rmon bilan dasht chegarasi. O'rda beklaridan Tog'ay shu yerda o'zini xon tutadi.
samar|Samar o'rdasi|50.1|52.9|oltin|orda|85|5|Edil burilishidagi yaylov.
qunduzcha|Qunduzcha|50.6|54.1|oltin|orda|70|3|Shu dalada 1391-yilda Temur To'xtamishni yengan.
yoyiq|Yoyiq o'rdasi|55.1|51.75|oltin|orda|80|4|Yoyiq daryosining yuqori yaylovlari.
bulgor|Bulg'or|49.06|54.98|bulgor|shahar|150|12|Edil Bulg'orining tosh masjidli qadimiy poytaxti.
juketau|Juketov|50.7|55.4|bulgor|qala|65|6|Kama bo'yidagi savdo shahri, mo'yna bozori.
qozon|Qozon|49.1|55.8|bulgor|qala|60|5|Tepalikdagi yog'och qal'a. Hali kichik shaharcha.
boshqird|Boshqird yurti|56.0|54.75|oltin|orda|75|4|Ural etagidagi asalchi va chorvador qabilalar.
moskva|Moskva|37.62|55.75|moskva|shahar|170|11|Yosh knyaz Dmitriy yog'och kremlni oq toshga almashtiryapti.
kolomna|Kolomna|38.78|55.05|moskva|qala|80|5|Moskva daryosi Okaga quyilgan joydagi chegara qal'asi.
vladimir|Vladimir|40.41|56.13|moskva|shahar|100|8|Oltin darvozali eski poytaxt. Ulug' knyazlik taxti shu yerda.
kostroma|Kostroma|40.93|57.77|moskva|qala|60|5|Yuqori Edildagi yog'och qal'a.
nijniy|Nijniy Novgorod|44.0|56.33|suzdal|shahar|120|9|Oka Edilga quyilgan jar ustidagi savdo shahri.
tver|Tver|35.9|56.86|tver|shahar|120|8|Moskvaning eng katta raqibi.
ryazan|Ryazan|39.74|54.63|ryazan|shahar|110|7|Dasht chetidagi knyazlik: har yili birinchi zarba shunga tushadi.
yelets|Yelets|38.5|52.62|yelets|qala|65|4|Temur 1395-yilda shu yergacha yetib, ortiga qaytgan.
smolensk|Smolensk|32.04|54.78|smolensk|shahar|110|8|Dnepr boshidagi eski shahar, Litva bilan Moskva orasida.
novgorod|Velikiy Novgorod|31.28|58.52|novgorod|shahar|170|16|Knyaz emas, xalq yig'ini boshqaradigan boy savdo respublikasi.
torjok|Torjok|34.96|57.04|novgorod|qala|55|6|Novgorodning janubiy savdo darvozasi.
vyatka|Vyatka|49.65|58.55|novgorod|qala|50|4|Qalin o'rmon ichidagi daryo bo'yi qal'asi.
pskov|Pskov|28.33|57.82|pskov|shahar|120|9|Tosh devorli chegara respublikasi.
derpt|Derpt|26.72|58.38|livon|qala|110|7|Livon ordeni ritsarlarining sharqiy qal'asi.
polotsk|Polotsk|28.78|55.49|litva|shahar|130|9|Daugava bo'yidagi qadimiy shahar.
minsk|Minsk|27.56|53.9|litva|qala|70|5|Botqoq va o'rmonlar orasidagi qal'a.
bryansk|Bryansk|34.36|53.24|litva|qala|70|5|Desna bo'yidagi o'rmon qal'asi.
chernigov|Chernigov|31.3|51.5|litva|qala|80|6|Kiyev Rusining ikkinchi shahri bo'lgan.
kiyev|Kiyev|30.52|50.45|litva|shahar|150|11|Dnepr bo'yidagi ulug' shahar. Litva knyazi uni O'rdadan yaqinda oldi.
kamanets|Kamanets|26.8|48.7|litva|qala|90|6|Daryo o'ragan qoya ustidagi Podoliya qal'asi.
tobol|To'bol o'rdasi|63.6|53.2|oqorda|orda|70|3|O'rmonli dasht chetidagi yozgi yaylov.
bozoq|Bo'zoq|71.4|51.1|oqorda|xaroba|30|2|Esil bo'yidagi qadimgi qo'rg'on qoldig'i.
irtish|Irtish o'rdasi|76.95|52.3|oqorda|orda|80|4|Irtish bo'yidagi qipchoq yaylovlari.
chimgitura|Chimgi-Tura|65.53|57.15|sibir|shahar|100|7|Sibir beklarining poytaxti.
isker|Isker|68.4|58.1|sibir|qala|80|6|Irtish jari ustidagi yog'och qal'a.
baraba|Baraba|78.4|55.4|sibir|orda|60|3|Ko'llar va qayinzorlar dashti.
tom|To'm bo'yi|84.9|56.4|qirgiz|orda|55|4|Ob va To'm orasidagi mo'yna ovchilari yurti.
qirgiz|Yenisey qirg'izlari|91.4|53.7|qirgiz|orda|95|4|Minusa soyligidagi qadimgi qirg'iz yurti.
oltoy|Oltoy o'rdasi|86.0|51.4|oyrot|orda|75|3|Qorli tog'lar orasidagi oyrot yaylovi.
kem|Kem o'rdasi|94.4|51.7|oyrot|orda|80|4|Yenisey boshidagi yopiq soylik.
xori|Xori-tumat|107.6|51.9|yuan|orda|75|3|Baykal ortidagi o'rmon mo'g'ullari.
onon|Onon o'rdasi|111.6|49.2|yuan|orda|110|4|Chingizxon shu daryo bo'yida tug'ilgan.
argun|Xirxira|118.4|50.4|yuan|xaroba|35|2|Jo'chi Xasar avlodlarining tashlandiq saroy shahri.
korikos|Korikos|34.15|36.46|kipr|qala|75|8|Kipr qiroli Pyotrning quruqlikdagi dengiz qal'asi. Orolga kemalar shu yerdan boradi.
milas|Milas|27.78|37.32|menteshe|qala|75|6|Menteshe beylari markazi, Egey dengizi yaqinida.
oqhisor|Oqhisor|27.84|38.92|saruhan|qala|70|6|Saruhan beyligi shahri, zaytunzorlar orasida.
egirdir|Egirdir|30.85|37.87|hamid|qala|70|5|Ko'l bo'yidagi Hamid beyligi poytaxti.
antaliya|Antaliya|30.7|36.95|teke|shahar|80|9|Teke beyligining O'rta yer dengizidagi bandargohi.
alaiye|Alaiye|32.1|36.65|alaiye|qala|70|7|Dengizga tik tushgan qoya ustidagi qal'a va kemasozlik ustaxonasi.
adana|Adana|35.32|36.98|ramazon|qala|75|6|Ramazon turkmanlari yurti: paxtazor tekislik.
niksar|Niksar|36.95|40.59|tojiddin|qala|65|4|Tojiddin beyligi qal'asi, Qora dengiz tog'larida.
amasya|Amasya|35.7|40.62|eretna|shahar|80|6|Yashil daryo darasidagi qadimiy shahar.
sinop|Sinop|35.1|41.93|jandar|qala|75|7|Qora dengizning eng qulay bandargohi.
anhialo|Anhialo|27.6|42.56|bolgar|qala|80|7|Bolgar podsholigining tuz konli dengiz shahri.
kaliakra|Kaliakra|28.35|43.45|dobruja|qala|75|6|Dobruja knyazligi: dengizga kirib turgan uzun qoya ustidagi qal'a.
brailov|Brailov|27.9|45.27|valaxiya|shahar|80|7|Valaxiyaning Dunay bo'yidagi bandargohi.
yash|Yash|27.58|47.16|moldaviya|qala|70|5|Yangi tuzilgan Moldaviya knyazligining savdo shahri.
mangup|Mangup|33.8|44.62|feodoro|qala|75|5|Qrim tog'idagi g'or shahar, Feodoro knyazligi poytaxti.
orqapi|O'r qopi|33.7|46.17|oltin|qala|60|5|Qrimga kiradigan tor yo'l darvozasi.
mamay|Mamay o'rdasi|35.3|47.6|mamay|orda|170|8|Dnepr bo'yidagi bek Mamay qarorgohi. O'zi xon emas, xonlarni u tayinlaydi.
don|Don o'rdasi|41.3|49.5|mamay|orda|80|4|Don va Edil oralig'idagi yaylov.
koksuv|Ko'k suv|30.95|48.6|oltin|orda|70|3|Litva qo'shini O'rda beklarini 1362-yilda shu daryo bo'yida yengadi.
beljamen|Beljamen|45.0|49.2|oltin|qala|70|7|Don bilan Edil eng yaqin kelgan joy: kemalarni quruqlikdan sudrab o'tkazishadi.
kremuk|Kremuk|39.9|44.75|cherkas|orda|80|4|Cherkas knyazlari yurti, Kavkaz etagidagi o'rmonli soylar.
alan|Darialon|44.55|43.15|alan|qala|65|4|Alanlar darasi: Kavkazdan o'tadigan eng tor yo'l.
xunzax|Xunzax|46.75|42.55|avar|qala|70|4|Avar nusallarining baland platodagi qal'asi.
shakki|Shakki|47.15|41.2|shakki|qala|65|6|Ipakchilar shahri, tog' etagidagi mustaqil amirlik.
ganja|Ganja|46.37|40.58|jaloiriy|shahar|85|7|Nizomiy Ganjaviy shahri. Shoir qabri shu yerda.
naxchivon|Naxchivon|45.4|39.2|jaloiriy|shahar|80|6|Mo'mina xotun maqbarasi turgan qadimiy shahar.
ardabil|Ardabil|48.3|38.25|safaviya|shahar|60|6|Safaviya tariqati shayxlari shahri. Temur keyin shu yerdagi shayxni ziyorat qilgan.
fuman|Fuman|49.3|37.2|gilon|qala|75|7|Gilon amirlari yurti: nam o'rmon, guruch va ipak.
kajur|Kajur|51.73|36.4|rustamdor|qala|65|4|Rustamdor maliklarining tog' qal'asi.
qazvin|Qazvin|50.05|36.1|jaloiriy|shahar|75|6|Alamut tog'lari etagidagi shahar.
qum|Qum|50.88|34.64|jaloiriy|shahar|60|5|Cho'l chetidagi ziyoratgoh shahar.
xurramobod|Xurramobod|48.35|33.49|lurkichik|qala|80|4|Kichik Lur otabeklari qal'asi, Zagros tog'ida.
izaj|Izaj|49.9|31.9|lurkatta|qala|80|4|Katta Lur otabeklari poytaxti, tog' vodiysida.
shustar|Shustar|48.6|32.05|jaloiriy|shahar|75|7|Qadimiy to'g'onlari bilan mashhur shahar.
darob|Dorobgird|54.5|28.85|muzaffar|qala|60|4|Aylana devorli qadimiy shahar. Muzaffariylar yaqinda olgan.
bam|Bam|58.36|29.15|muzaffar|qala|80|5|Dunyodagi eng katta paxsa qal'a.
tabas|Tabas|56.92|33.6|kart|qala|50|4|Tuz cho'li o'rtasidagi xurmozor voha.
qoyin|Qoyin|59.18|33.73|kart|qala|55|4|Quhiston za'faroni shu yerda yetishadi.
faroh|Faroh|62.11|32.5|kart|qala|60|4|Hirot bilan Seyiston orasidagi qal'a.
bust|Bust|64.4|31.6|nikudar|orda|90|3|Nikudariy mo'g'ullar makoni, eski saroylar xarobasi yonida.
gur|G'ur|65.25|34.52|kart|qala|65|3|Kartlar ajdodi chiqqan tog' yurti.
bomiyon|Bomiyon|67.82|34.83|husayn2|qala|50|4|Qoyaga o'yilgan ulkan haykallar vodiysi.
qunduz|Qunduz|68.5|36.72|boroldoy|qala|90|5|Boroldoy tumani amirlari yurti. Ular Chig'atoy ulusining kuchli qo'shini.
maymana|Maymana|64.78|35.92|apardi|qala|45|4|Tepaliklar orasidagi otchilar shaharchasi.
qarshi|Qarshi|65.8|38.75|mogul|qala|60|5|Kebekxon saroyi atrofida qurilgan. Tarixda Temur uni 243 kishi bilan olgan.
omul|Omul|63.57|39.1|buxoro|qala|50|5|Amudaryo kechuvidagi shahar: Marv va Buxoro yo'li shu yerda.
nurota|Nurota|65.69|40.56|mogul|qala|40|3|Tog' etagidagi chashma shahri, dasht chegarasi.
mangishloq|Mang'ishloq|52.9|44.3|oltin|orda|60|3|Kaspiy bo'yidagi turkman yaylovi va kema to'xtash joyi.
jand|Jand|64.9|44.9|oqorda|xaroba|30|2|Sirdaryo quyi oqimidagi tashlandiq shahar.
qoyliq|Qoyliq|80.2|45.7|mogul|xaroba|30|3|Bir vaqtlar musulmon, buddaviy va nasroniy birga yashagan shahar.
bolosogun|Bolosog'un|75.25|42.75|mogul|xaroba|30|2|Qoraxoniylar poytaxti edi, hozir faqat minorasi qolgan.
uzgand|O'zgand|73.4|40.77|mogul|qala|55|4|Qoraxoniy maqbaralari turgan shahar, Farg'onaning sharqiy darvozasi.
atbosh|Otboshi|75.8|41.17|mogul|qala|50|3|Norin yaylovidagi qal'a: Qashqar dovoni shu yerdan boshlanadi.
qorashahar|Qorashahar|86.57|42.06|mogul|qala|60|4|Bo'ston ko'li yonidagi voha.
keriya|Keriya|81.65|36.86|duglat|qala|45|4|Xo'tan sharqidagi nefrit yo'li vohasi.
mingora|Manglavur|72.43|34.85|svot|qala|80|4|Svot vodiysidagi Jahongiriy sultonlari qal'asi.
gilgit|Gilgit|74.3|35.92|gilgit|qala|55|3|Qorqoram darasidagi Traxan rojalari yurti.
skardu|Skardu|75.6|35.3|baltiston|qala|55|3|Baltiston maqponlari qal'asi, Hind daryosi tepasida.
lex|Lex|77.58|34.16|ladak|qala|60|4|Ladak podsholigi: muzliklar orasidagi baland cho'l.
jammu|Jammu|74.86|32.73|jammu|qala|80|5|Jammu rojalari qal'asi. Temur 1399-yilda shu yerdan o'tgan.
nagarkot|Nagarkot|76.27|32.1|nagarkot|qala|100|9|Kangra qal'asi: xazinasi bilan mashhur Hind ibodatxonasi.
nahan|Sirmur|77.3|30.6|sirmur|qala|65|4|Himolay etagidagi roja yurti.
bhatner|Bhatner|74.3|29.58|dehli|qala|90|6|Cho'l chetidagi eng mustahkam qal'a. Temur uni 1398-yilda olgan.
hisorf|Hisori Feruza|75.72|29.15|dehli|shahar|80|7|Feruzshoh yaqinda qurdirgan shahar va uzun kanallar.
uch|Uch|71.06|29.24|dehli|shahar|65|6|Besh daryo quyilishidagi so'fiylar shahri.
shol|Shol|67.0|30.25|kart|qala|45|3|Bo'lon dovoni ustidagi qal'a.
kalot2|Kalot baluj|66.55|29.05|baluj|qala|60|3|Baluj qabilalari qal'asi, toshloq tog'lar orasida.
champavat|Champavat|80.1|29.35|kumaon|qala|60|4|Kumaon rojalarining Himolaydagi poytaxti.
jumla|Sinja|82.15|29.3|xasa|qala|70|4|Xasa podsholigi poytaxti, baland tog' vodiysida.
gyantse|Gyantse|89.6|28.95|gyantse|qala|70|5|Gyantse knyazlari qal'asi, tepalik ustida.
derge|Derge|98.58|31.85|tibet|orda|55|3|Sharqiy Tibet qabilalari yurti.
sunpan|Sunpan|103.6|32.65|tibet|qala|55|4|Choy va ot bozori: Sichuandan Tibetga yo'l.
qaydam|Qaydam o'rdasi|97.3|37.4|gansu|orda|60|3|Sho'r ko'llar orasidagi mo'g'ul yaylovi.
ordos|Ordos o'rdasi|109.6|39.5|yuan|orda|90|3|Sariq daryo halqasi ichidagi yaylov.
danin|Danin|119.0|41.6|noxochu|shahar|130|7|Naxachu qo'shinining tayanchi: Xingan tog'idan sharqqa yo'l.
idu|Idu|118.4|36.68|sun|shahar|140|9|Qizil sallalilar qo'lidagi Shandun markazi.
anfen|Anfen|116.78|32.57|sun|shahar|130|9|Qizil sallalilar podshosi Xan Liner shu yerda turadi.
tszyanchjou|Tszyanchjou|115.95|29.65|xan|shahar|200|12|Chen Yulyan poytaxti. Uning ulkan kemalari Yanszini to'sib turadi.
tszyanlin|Tszyanlin|112.2|30.35|xan|shahar|130|9|Yanszi o'rtasidagi qadimiy qal'a shahar.
syujou|Syujou|117.2|34.26|chjan|shahar|120|8|Buyuk kanal bo'yidagi jangchilar shahri.
yanchjou|Yanchjou|119.43|32.55|min|shahar|130|11|Tuz savdogarlari shahri, Buyuk kanal boshida.
xanchjun|Xanchjun|107.02|33.07|shensi|qala|85|6|Chinlin tog'lari ortidagi vodiy qal'asi.
yaroslavl|Yaroslavl|39.89|57.63|yaroslavl|shahar|85|7|Yuqori Edil bo'yidagi mustaqil knyazlik.
rostov|Rostov|39.3|57.15|rostov|qala|65|5|Ko'l bo'yidagi eng qadimiy knyazliklardan biri.
galich|Galich|42.35|58.38|galich|qala|60|5|O'rmon ichidagi tuz konli knyazlik.
vologda|Vologda|39.88|59.2|novgorod|qala|50|5|Shimoliy mo'yna yo'lidagi shaharcha.
murom|Murom|42.05|55.57|murom|qala|65|5|Oka bo'yidagi knyazlik, mordva o'rmonlari chegarasi.
novosil|Novosil|37.05|52.97|novosil|qala|55|3|Yuqori Oka knyazlari yurti.
vyazma|Vyazma|34.3|55.21|smolensk|qala|60|4|Smolensk bilan Moskva orasidagi qal'a.
toropets|Toropets|31.63|56.5|litva|qala|60|5|Ko'llar orasidagi savdo shahri.
narva|Narva|28.15|59.3|livon|qala|85|7|Daryo bo'yidagi ritsarlar qal'asi, Novgorod chegarasi.
vitebsk|Vitebsk|30.2|55.15|litva|qala|80|6|Olgerd yoshligida hukm surgan shahar.
turov|Turov|27.73|52.07|litva|qala|55|4|Botqoqlar orasidagi qadimiy shahar.
putivl|Putivl|33.87|51.34|litva|qala|65|4|Dasht chegarasidagi soqchi qal'a.
mordva|Mordva yurti|45.2|54.6|mordva|orda|65|4|O'rmon asalchilari va ovchilar qabilalari.
pelim|Pelim|63.1|59.3|pelim|orda|55|3|Mansi knyazlari yurti: qalin tayga va mo'yna.
narim|Narim|81.5|58.9|narim|orda|50|3|Ob botqoqlaridagi selkuplar yurti.
angara|Angara bo'yi|104.3|52.5|buryat|orda|70|3|Baykaldan chiqadigan daryo bo'yidagi buryat qabilalari.
barguzin|Barguzin|109.6|53.7|buryat|orda|60|3|Baykal ortidagi uzoq vodiy.'''
# davlat: nom, hukmdor, xarita rangi, boshlang'ich munosabat (-100..100), xulq (0 tinch .. 1 bosqinchi)
D='''temur|Temur|Siz|2f6fb0|100|0
mogul|Mo'g'uliston|Tug'luq Temurxon|7fa58a|-60|0.9
buxoro|Buxoro sadrlari|Sadrlar|c2a35e|10|0.1
termiz|Termiz sayyidlari|Sayyidlar|d2bd8b|20|0.1
hisor|Hisor amirlari|Hisor amiri|a89b74|0|0.3
xuttalon|Xuttalon|Amir Kayxusrav|b98a4e|0|0.4
badaxshon|Badaxshon|Badaxshon shohi|8c8f9a|0|0.2
jaloyir|Jaloyirlar|Jaloyir amiri|b07f56|-10|0.5
husayn|Balx|Amir Husayn|4f8a5b|20|0.3
husayn2|Kobul yurti|Husayn noiblari|6f9a72|0|0.3
apardi|Apardilar|Apardi amiri|a37a5c|-10|0.5
kart|Kartlar|Malik Muizziddin Husayn|c08552|0|0.4
jovun|Jovun-i Qurbon|Jovun-i Qurbon beklari|9a8a5a|-20|0.7
sarbador|Sarbadorlar|Ali Muayyad|7d6a9c|0|0.4
vali|Astrobod|Amir Vali|8a9a4c|-10|0.6
mozandaron|Mozandaron|Mar'ashiy sayyidlar|5f8a6a|0|0.2
jaloiriy|Jaloyiriylar|Shayx Uvays|5f8f9b|0|0.4
shirvon|Shirvon|Shirvonshoh Kovus|a5707a|0|0.3
muzaffar|Muzaffariylar|Shoh Shujo|b07a8a|0|0.4
seyiston|Seyiston|Seyiston maligi|bf8f7a|0|0.5
hurmuz|Hurmuz|Hurmuz amiri|6f86a8|10|0.1
xorazm|Xorazm|Husayn So'fi|6f9aa6|0|0.4
oqorda|Oq O'rda|Oq O'rda xoni|d0b060|-20|0.7
duglat|Dug'lotlar|Dug'lot amiri|94a06a|-20|0.6
oltin|Oltin O'rda|Saroy xonlari|c9a14a|-10|0.6
kashmir|Kashmir|Sulton Shihobiddin|9bb0a5|0|0.2
dehli|Dehli sultonligi|Feruzshoh Tug'luq|b5653f|0|0.3
gurjiston|Gurjiston|Qirol Bagrat|b8656a|0|0.3
trabzon|Trabzon imperiyasi|Imperator Aleksiy|8a6fae|0|0.1
eretna|Eretna beyligi|G'iyosiddin Muhammad|a88d5a|0|0.4
qoraqoyunli|Qora Qo'yunli|Bayram Xoja|5a6470|-20|0.8
oqqoyunli|Oq Qo'yunli|Qutlug' bek|c8c0a8|10|0.6
artuqiy|Artuqiylar|Artuqiy sultoni|9c7a4a|0|0.3
zulqadir|Zulqadirlar|Xalil bek|a86f4a|-10|0.6
kilikiya|Kilikiya|Qirol Kostandin|7a8fb8|0|0.1
misr|Misr sultonligi|Sulton Sha'bon|c9b458|-10|0.4
arab|Badaviy arablar|Qabila shayxlari|d8bf90|-10|0.7
qaramon|Qaramon|Alouddin Ali bek|5f8a7a|0|0.6
usmonli|Usmonlilar|Sulton Murod|a84a44|-10|0.7
vizantiya|Vizantiya|Imperator Ioann|7f5f9f|0|0.1
germiyon|Germiyon|Sulaymonshoh|8fa05f|0|0.4
oydin|Oydin|Iso bek|5f9fa0|0|0.4
ritsar|Rodos ritsarlari|Buyuk magistr|b04a4a|-20|0.4
jandar|Jandar|Boyazid Kotrum|7f8f4f|0|0.4
genuya|Genuya|Kafa konsuli|c07a8a|10|0.1
yuan|Yuan imperiyasi|Buyuk xon To'g'on Temur|c8a03c|-10|0.5
kuku|Ko'ko Temur|Ko'ko Temur|8f6b3f|-10|0.7
shensi|Shensi|Li Sitsi|7d7a55|0|0.4
gansu|Gansu|Yuan noibi|b39a6b|0|0.3
turfon|Turfon|Uyg'ur idiquti|c06f4f|0|0.2
qumul|Qumul|Chig'atoy shahzodasi|8aa06f|0|0.3
oyrot|Oyrotlar|Oyrot no'yonlari|6f7f9a|-20|0.8
tibet|Tibet|Pagmodru hukmdori|a0524a|0|0.2
sakya|Sakya|Sakya lamalari|8a8f98|0|0.1
guge|Guge|Guge podshosi|b08f6a|0|0.1
sya|Sya|Min Yuychjen|6a9a6a|0|0.4
min|Min|Chju Yuanchjan|b8423a|0|0.9
chjan|Chjan Shichen|Chjan Shichen|6f6fa8|0|0.4
bulgor|Edil Bulg'ori|Bo'lat Temur|5f8f6f|0|0.4
moskva|Moskva|Knyaz Dmitriy|9c3f3a|0|0.5
suzdal|Suzdal|Knyaz Dmitriy Konstantinovich|b07a52|0|0.3
tver|Tver|Knyaz Mixail|6f7f4f|0|0.4
ryazan|Ryazan|Knyaz Oleg|a8674a|0|0.4
yelets|Yelets|Yelets knyazi|b59a5f|0|0.1
smolensk|Smolensk|Knyaz Svyatoslav|7f6f8f|0|0.3
novgorod|Novgorod|Xalq yig'ini|5f7fa8|10|0.2
pskov|Pskov|Xalq yig'ini|7fa0b0|0|0.1
livon|Livon ordeni|Orden magistri|d0d0c8|-20|0.5
litva|Litva|Buyuk knyaz Olgerd|4f7a4a|-10|0.6
sibir|Sibir|Toybug'a beklari|7a9aa0|0|0.4
qirgiz|Qirg'izlar|Qirg'iz inoli|a0a86f|0|0.4
qaroqchi|Qaroqchilar|Boshliqsiz|5a4a3a|-100|1.0
kipr|Kipr qirolligi|Qirol Pyotr|b8a04a|0|0.5
menteshe|Menteshe|Menteshe beyi|7fa88a|0|0.3
saruhan|Saruhan|Is'hoq bek|a8925f|0|0.3
hamid|Hamid|Hamid beyi|6f8f9f|0|0.3
teke|Teke|Teke beyi|b0846a|0|0.3
alaiye|Alaiye|Alaiye beyi|8a9fb8|0|0.2
ramazon|Ramazon beyligi|Ramazon beyi|9f6f4f|0|0.5
tojiddin|Tojiddin beyligi|Tojiddin bek|7a8a5f|0|0.4
bolgar|Bolgariya|Podsho Ivan Aleksandr|8f5f6a|0|0.3
dobruja|Dobruja|Dobrotitsa|6a8f8a|0|0.3
valaxiya|Valaxiya|Voyevoda Nikolay Aleksandr|a8705f|0|0.4
moldaviya|Moldaviya|Voyevoda Bogdan|6f7faf|0|0.5
feodoro|Feodoro|Feodoro knyazi|a06f8f|0|0.1
mamay|Mamay O'rdasi|Bek Mamay|b8904a|-10|0.8
cherkas|Cherkaslar|Cherkas knyazlari|6f9a5f|0|0.5
alan|Alaniya|Alan knyazlari|9a9f7a|0|0.2
avar|Avar yurti|Avar nusali|7f7a9a|0|0.4
shakki|Shakki|Shakki hokimi|a89f5a|0|0.2
safaviya|Ardabil shayxlari|Shayx Sadriddin|5f9f7f|20|0.0
gilon|Gilon|Gilon amirlari|4f8f7a|0|0.2
rustamdor|Rustamdor|Rustamdor maligi|7a7f6a|0|0.3
lurkichik|Kichik Lur|Otabek Izziddin|a07a5f|0|0.4
lurkatta|Katta Lur|Otabek Pashang|8f8a5f|0|0.3
nikudar|Nikudariylar|Nikudar beklari|a8805a|-20|0.8
boroldoy|Boroldoy tumani|Boroldoy amiri|7f8f6a|0|0.5
svot|Svot|Jahongiriy sultoni|8fb07a|0|0.2
gilgit|Gilgit|Traxan rojasi|8a9aaa|0|0.1
baltiston|Baltiston|Maqpon|aab0b8|0|0.1
ladak|Ladak|Ladak podshosi|b09a8a|0|0.1
jammu|Jammu|Jammu rojasi|c08a5a|0|0.3
nagarkot|Nagarkot|Roja Rup Chand|c0704f|0|0.4
sirmur|Sirmur|Sirmur rojasi|a08a4a|0|0.2
kumaon|Kumaon|Chand rojasi|7aa06a|0|0.2
xasa|Xasa podsholigi|Xasa podshosi|9a7f9a|0|0.2
baluj|Baluj qabilalari|Qabila sardorlari|b8a07a|-10|0.6
gyantse|Gyantse|Gyantse knyazi|b06a5a|0|0.1
noxochu|Naxachu|Naxachu|a88a3f|-10|0.6
sun|Qizil sallalilar|Xan Liner|c05a4a|0|0.7
xan|Chen Yulyan yurti|Chen Yulyan|4f7f9f|0|0.9
yaroslavl|Yaroslavl|Yaroslavl knyazi|8a5f4f|0|0.2
rostov|Rostov|Knyaz Konstantin|a0805f|0|0.1
galich|Galich|Galich knyazi|5f7f5f|0|0.2
murom|Murom|Murom knyazi|7f8a9f|0|0.2
novosil|Novosil|Knyaz Roman|9f8a6f|0|0.2
mordva|Mordva|Mordva beklari|6a8a5a|0|0.4
pelim|Pelim|Mansi knyazi|6f8f9a|0|0.3
narim|Narim|Selkup knyazi|7f9a8f|0|0.2
buryat|Buryatlar|Buryat no'yonlari|8f7f5f|0|0.4'''
j={}
assert len(J.split('\n'))<4000 # viloyat.png raqami ikki bayt (r past, g yuqori)
for q in J.split('\n'):
    k,n,x,y,d,t,a,b,i=q.split('|'); j[k]=dict(nom=n,joy=[float(x),float(y)],davlat=d,tur=t,asos=int(a),boj=int(b),izoh=i)
d={q.split('|')[0]:dict(zip(('nom','hukmdor','rang','munosabat','xulq'),(lambda p:[p[1],p[2],p[3],int(p[4]),float(p[5])])(q.split('|')))) for q in D.split('\n')}
assert all(v['davlat'] in d for v in j.values()); assert all(26<v['joy'][0]<120.8 and 28<v['joy'][1]<60 for v in j.values())
import os
if os.path.exists('malumot/joylar.json'): # avvalgi joylar siljimasin: eski saqlangan o'yinlar buzilmaydi
    for k,v in json.load(open('malumot/joylar.json'))['joy'].items():
        if k in j and 'xz' in v: j[k]['xz']=v['xz']
json.dump({'joy':j,'davlat':d},open('malumot/joylar.json','w'),ensure_ascii=False,indent=0); print(len(j),'joy',len(d),'davlat')
