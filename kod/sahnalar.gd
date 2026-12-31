extends RefCounted
# Tarixiy sahnalar: kod/sahna.gd ko'rsatadi, ovozini asbob/temur_ovoz.py yozadi (har gapning ovozi shu yerdagi matndan topiladi; matn o'zgarsa, qayta yoziladi)
# joy: qarorgoh | bog | dasht | qala.  odam: raqami -> [nomi, tur kaliti, x, z, ovoz egasi, shaxsiy soni].  gap: [kim, matn, hissiyot, kadr]; 0 - Temur. kadr: yuz | yon | keng | past
# hissiyot: tinch, jiddiy, jahl, baqir, quvonch, gam, hayrat, qorquv, ogriq, shubha, gurur
const T := ["Temur", "temurp0", 0.0, 0.0, "temur", 1.0]
const S := {
	"yoshlik": {"nom": "Kesh, 1355-yil", "joy": "qarorgoh", "soat": 18.2, "ob": "shom", "odam": [T, ["Tarag'ay, otangiz", "bobo0", 0.2, -1.7, "qariya", 0.2]], "gap": [
		[1, "O'g'lim, bugun poygada hammani ortda qoldirding.", "quvonch", "keng"], [0, "Ota, men poygada emas, yurt uchun yugurmoqchiman.", "gurur", "yuz"],
		[1, "Yurt bir hovuch o'qdek sochilib yotibdi. Bittasini sindirish oson.", "gam", "yuz"], [0, "Unda men ularni bitta bog' qilaman.", "gurur", "past"]]},
	"hoji": {"nom": "Kesh, 1360-yil", "joy": "qarorgoh", "soat": 17.6, "ob": "shom", "odam": [T, ["Hoji Barlos", "bobo0", 0.1, -1.8, "qariya", 0.4]], "gap": [
		[1, "Temur, mo'g'ul yetib keldi! Ko'chimni ortdim, Xurosonga ketaman.", "qorquv", "keng"], [0, "Kindik qonim to'kilgan yurtni kimga tashlab ketay?", "jiddiy", "yuz"],
		[1, "Jon omon bo'lsa, yurt topiladi.", "gam", "yuz"], [0, "Yo'q. Yurt omon bo'lsa, jon topiladi!", "gurur", "past"]]},
	"alibek": {"nom": "Marv cho'li, 1362-yil", "joy": "dasht", "soat": 13.0, "ob": "kunduz", "odam": [T, ["Alibek", "mogul0", 0.2, -1.9, "yov", 0.3]], "gap": [
		[1, "Dasturxonim ochiq, amir. Qilichingni yechib kir.", "shubha", "yon"], [0, "Mehmonni quchoq bilan kutadilar. Sen esa zindon supuryapsan.", "shubha", "yuz"], [1, "Kim aytdi senga?!", "jahl", "yuz"], [0, "Cho'lning ham qulog'i bor, Alibek.", "gurur", "past"]]},
	"seyiston": {"nom": "Seyiston, 1363-yil", "joy": "dasht", "soat": 18.0, "ob": "shom", "odam": [T, ["Amir Joku", "amir0", -0.3, -1.7, "sarkarda", 0.6]], "gap": [
		[1, "Amirim! O'q oyog'ingizga tegdi!", "qorquv", "keng"], [0, "[sigh] Oyog'im... Otimni keltiring!", "ogriq", "yuz"], [1, "Yotishingiz kerak, qon to'xtamayapti!", "qorquv", "yuz"], [0, "Yiqilganimni yov ko'rmasin. Meni egarga ko'taring!", "jahl", "past"]]},
	"loy": {"nom": "Chirchiq bo'yi, 1365-yil. Loy jangi", "joy": "dasht", "soat": 9.0, "ob": "yomgir", "odam": [T, ["Amir Husayn", "amir0", 0.5, -1.9, "husayn", 0.8]], "gap": [
		[1, "Otlar tizzagacha loyga botdi, Temur! Ortga qaytamiz!", "qorquv", "keng"], [0, "Yov ham shu loyda turibdi. Qanotni menga ber!", "baqir", "yuz"], [1, "Men odamlarimni o'limga yubormayman.", "jiddiy", "yuz"], [0, "[sigh] Bugun loyda ot emas, ahdimiz botdi, Husayn.", "gam", "past"]]},
	"sarbador": {"nom": "Samarqand darvozasi, 1365-yil", "joy": "qala", "soat": 19.0, "ob": "shom", "odam": [T, ["Sarbador temirchi", "temirchi0", 0.2, -1.8, "xalq", 0.5]], "gap": [
		[1, "Boshimiz dorga ketsa ham, shaharni bermaymiz!", "jahl", "yon"], [0, "Dorga boradigan bosh qilich ushlashni bilsa, yengilmaydi.", "gurur", "yuz"], [1, "Unda qurol bering, amir.", "jiddiy", "yuz"]]},
	"baraka": {"nom": "Termiz, 1370-yil", "joy": "bog", "soat": 10.0, "ob": "kunduz", "odam": [T, ["Sayyid Baraka", "olim0", 0.1, -1.8, "qariya", 0.7]], "gap": [
		[1, "Bu bayroq va nog'ora egasini qidirib yuribdi, o'g'lim.", "tinch", "keng"], [0, "Og'ir yuk ekan, pirim. Ko'targan odam uxlamaydi.", "jiddiy", "yuz"], [1, "Uxlamaydigan odamga ishonadilar.", "tinch", "yuz"]]},
	"husayn_dost": {"nom": "Husayn bilan ahd", "joy": "qarorgoh", "soat": 18.4, "ob": "shom", "odam": [T, ["Amir Husayn", "amir0", 0.3, -1.8, "husayn", 0.8]], "gap": [
		[1, "Singlim senga yor, men senga do'st. Qo'lingni ber!", "quvonch", "keng"], [0, "Qilichimiz bir, nonimiz bir bo'lsin.", "quvonch", "yuz"], [1, "Lekin taxt bitta bo'lsa-chi?", "shubha", "yuz"], [0, "Unda uni yurtga kim ko'proq kerak bo'lsa, o'sha olsin.", "jiddiy", "past"]]},
	"husayn_shubha": {"nom": "Ahd darz ketdi", "joy": "qarorgoh", "soat": 20.0, "ob": "shom", "odam": [T, ["Amir Husayn", "amir0", 0.3, -1.8, "husayn", 0.8]], "gap": [
		[1, "Beklaring menga emas, senga ta'zim qilyapti!", "jahl", "yon"], [0, "Ulardan oxirgi tangasini olgan sen. Tuzini bergan men.", "jiddiy", "yuz"], [1, "Balxda bitta amir bo'ladi, Temur.", "jahl", "yuz"], [0, "[sigh] Shu gapni aytma degan edim...", "gam", "past"]]},
	"husayn_yov": {"nom": "Balx, 1370-yil", "joy": "qala", "soat": 7.6, "ob": "shom", "odam": [T, ["Amir Husayn", "amir0", 0.3, -1.8, "husayn", 0.8]], "gap": [
		[1, "Taxt sizniki, Temur. Jonimni qoldir, Makkaga ketay.", "gam", "keng"], [0, "[sigh] Bir qozondan osh ichgan edik, Husayn...", "gam", "yuz"], [1, "Men seni tog'da qutqargan edim.", "gam", "yuz"], [0, "Bor. Mening qilichim senga tegmaydi. Lekin ortingdan kelganlarni to'xtata olmayman.", "jiddiy", "past"]]},
	"qurultoy": {"nom": "Balx qurultoyi, 1370-yil", "joy": "bog", "soat": 11.0, "ob": "kunduz", "odam": [T, ["Oqsoqol", "bobo0", 0.2, -1.9, "qariya", 0.4], ["Amir Dovud", "amir0", 1.6, -1.2, "sarkarda", 0.3]], "gap": [
		[1, "Oq kigizga kimni o'tqazamiz? Yaso faqat Chingiz avlodini taniydi.", "jiddiy", "keng"], [2, "Biz faqat bitta odamga ergashganmiz. U shu yerda turibdi!", "gurur", "yuz"], [0, "Menga taxt emas, tartib kerak. Kuch adolatdadir!", "gurur", "past"]]},
	"xonzoda": {"nom": "Urganch elchisi, 1374-yil", "joy": "bog", "soat": 16.0, "ob": "kunduz", "odam": [T, ["Xorazm elchisi", "savdogarp0", 0.2, -1.8, "elchi", 0.2]], "gap": [
		[1, "Malikamiz oq tuyada yo'lga chiqishga tayyor, amir.", "tinch", "yon"], [0, "Urush ming beva qoldiradi, to'y esa ming qarindosh.", "quvonch", "yuz"]]},
	"jahongir": {"nom": "Samarqand, 1376-yil", "joy": "bog", "soat": 19.4, "ob": "shom", "odam": [T, ["Tabib", "olim0", 0.2, -1.7, "qariya", 0.9]], "gap": [
		[1, "Amirim... qo'limdan kelgani shu edi.", "gam", "keng"], [0, "[sigh] Jahongirim... O'g'lim...", "gam", "yuz"], [1, "U sizni so'radi. Otam jangdan qaytdimi, dedi.", "gam", "yuz"], [0, "[sigh] Yuz qal'a oldim. Bitta jonni ololmadim.", "gam", "past"]]},
	"yakkama": {"nom": "Urganch handag'i, 1379-yil", "joy": "qala", "soat": 9.0, "ob": "kunduz", "odam": [T, ["Amir Sayfiddin", "amir0", -0.3, -1.7, "sarkarda", 0.5]], "gap": [
		[1, "Yolg'iz bormang, amirim! Bu tuzoq!", "qorquv", "yon"], [0, "Yusuf So'fi! Meni chaqirgan eding, keldim!", "baqir", "past"], [0, "So'zida turmagan odamga o'lim yashashdan yaxshi!", "baqir", "yuz"], [1, "Devorda hech kim qimirlamayapti...", "hayrat", "yuz"]]},
	"toxtamish": {"nom": "Panoh so'ragan shahzoda, 1376-yil", "joy": "qarorgoh", "soat": 17.8, "ob": "shom", "odam": [T, ["To'xtamish", "mogul0", 0.2, -1.8, "yosh", 0.6]], "gap": [
		[1, "Otamni o'ldirishdi. Menga qo'shin bering, umrbod qarzdor bo'laman!", "gam", "yon"], [0, "Turing, shahzoda. Mening oldimda yetim tiz cho'kmaydi.", "tinch", "yuz"], [1, "Taxtni olsam, buni unutmayman, ota.", "gurur", "yuz"], [0, "Hamma shunday deydi. Bir kishi eslab qolsa ham bas.", "shubha", "past"]]},
	"toxtamish2": {"nom": "Oltin O'rda tahdidi, 1387-yil", "joy": "qarorgoh", "soat": 12.0, "ob": "kunduz", "odam": [T, ["Xon elchisi", "mogul0", 0.2, -1.9, "yov", 0.1]], "gap": [
		[1, "Xon hazratlari Xorazmni qaytarishingni buyuradi!", "gurur", "yon"], [0, "Men uni yetti marta oyoqqa turg'izdim. Endi u menga oyoq ko'taryaptimi?!", "jahl", "yuz"], [1, "Xon qarzni eslamaydi.", "gurur", "yuz"], [0, "Borib ayt: Temur eslatib qo'yadi!", "baqir", "past"]]},
	"isfahon": {"nom": "Isfahon, 1387-yil", "joy": "qala", "soat": 20.0, "ob": "shom", "odam": [T, ["Isfahon imomi", "olim0", 0.2, -1.8, "qariya", 0.3], ["Sarkarda", "amir0", 1.6, -1.1, "sarkarda", 0.7]], "gap": [
		[2, "Uch ming askarimizni uyqusida so'yishdi! Buyruq bering!", "jahl", "keng"], [0, "Omonlik berdim. Nonimni yeb, tunda pichoq urishdimi?!", "jahl", "yuz"], [1, "Aybdor yuzta, shaharda esa bolalar bor, amir!", "gam", "yuz"], [0, "[sigh] Shu kecha bitta so'zim ming umr turadi.", "gam", "past"]]},
	"jang_toxtamish": {"nom": "Terek bo'yi, 1395-yil", "joy": "dasht", "soat": 8.0, "ob": "kunduz", "odam": [T, ["To'xtamish", "mogul0", 0.2, -2.0, "yosh", 0.6]], "gap": [
		[1, "Ota deb atagan edim. Endi yo'limdan qoching!", "jahl", "yon"], [0, "Senga taxt berdim, otalik berdim. Sen Movarounnahrni yoqding!", "jahl", "yuz"], [1, "Dasht hech kimga qarzdor emas!", "gurur", "yuz"], [0, "Bugun dasht qarzini to'laydi. Bahodirlar, olg'a!", "baqir", "past"]]},
	"mironshoh": {"nom": "Sultoniya, 1399-yil", "joy": "bog", "soat": 15.0, "ob": "kunduz", "odam": [T, ["Mironshoh Mirzo", "amir0", 0.2, -1.8, "yosh", 0.4]], "gap": [
		[1, "Ota, otdan yiqilganimdan beri boshim tinmaydi...", "gam", "yon"], [0, "Boshing og'risa, saroylarni nega buzding?! Xazinani kimga sochding?!", "jahl", "yuz"], [1, "Otam qurgan dunyoda mendan nima qolishini bilmoqchi edim.", "gam", "yuz"], [0, "[sigh] O'g'lim... Buzgan odamdan faqat chang qoladi.", "gam", "past"]]},
	"fil": {"nom": "Dehli ostonasi, 1398-yil", "joy": "dasht", "soat": 8.0, "ob": "kunduz", "odam": [T, ["Shohruh Mirzo", "amir0", 0.2, -1.8, "yosh", 0.9]], "gap": [
		[1, "Ota, fillarning tishiga qilich bog'lashibdi! Askar qo'rqyapti.", "qorquv", "yon"], [0, "Fil ham olovdan qo'rqadi. Tuyalarga xashak orting!", "jiddiy", "yuz"], [1, "Tuyalar yonib ketadi-ku!", "hayrat", "yuz"], [0, "Bir kun yonsa tuya, ming yil yonmaydi yurt.", "jiddiy", "past"]]},
	"rum": {"nom": "Boyazidning maktubi, 1400-yil", "joy": "bog", "soat": 14.0, "ob": "kunduz", "odam": [T, ["Rum elchisi", "usmonli0", 0.2, -1.8, "elchi", 0.7]], "gap": [
		[1, "Sulton Boyazid Yildirim yozadi: qari cho'loq, yo'limda turma!", "gurur", "yon"], [0, "Cho'loqman. Shu oyoq bilan o'ttiz yurtni bosib o'tdim.", "gurur", "yuz"], [1, "Sultonimiz chaqmoqdek tez!", "gurur", "yuz"], [0, "Chaqmoq bir zum chaqnaydi. Tog' esa turaveradi!", "jahl", "past"]]},
	"jang_anqara": {"nom": "Anqara, 1402-yil 20-iyul", "joy": "dasht", "soat": 8.4, "ob": "kunduz", "odam": [T, ["Mironshoh Mirzo", "amir0", -0.4, -1.8, "yosh", 0.4]], "gap": [
		[1, "Ota, suv bizda! Ularning safi quruq cho'lda turibdi.", "gurur", "keng"], [0, "Boyazidni tirik keltiring. U sherdek jang qiladi.", "jiddiy", "yuz"], [0, "Bahodirlar! Bugun Yildirimni yerga tushiramiz! Olg'a!", "baqir", "past"]]},
	"boyazid": {"nom": "Boyazid asirda, 1402-yil", "joy": "qarorgoh", "soat": 19.2, "ob": "shom", "odam": [T, ["Sulton Boyazid", "usmonli0", 0.2, -1.8, "sulton", 0.35]], "gap": [
		[1, "Kulma, Temur. Xudo sindirgan odam ustidan kulinmaydi.", "gam", "keng"], [0, "Senga kulmayman, sulton. Dunyoga kulaman.", "tinch", "yuz"], [0, "Xudo uni menday cho'loq bilan senday bir ko'zliga bo'lib berdi.", "gam", "yuz"], [1, "Bolalarimni toping. Boshqa tilagim yo'q.", "gam", "yuz"], [0, "[sigh] Zanjirini yeching. Sulton mening dasturxonimda o'tiradi.", "tinch", "past"]]},
	"xaldun": {"nom": "Dimashq, 1401-yil", "joy": "bog", "soat": 17.0, "ob": "kunduz", "odam": [T, ["Ibn Xaldun", "olim0", 0.2, -1.8, "elchi", 0.5]], "gap": [
		[1, "Davlatni birdamlik quradi, hashamat yemiradi.", "tinch", "yon"], [0, "Menikini nima yemiradi, olim? Qo'rqmay ayt.", "shubha", "yuz"], [1, "Sizdan keyingi kun, amir.", "jiddiy", "yuz"], [0, "[sigh] To'g'ri aytding...", "gam", "past"]]},
	"klavixo": {"nom": "Samarqand bog'lari, 1404-yil", "joy": "bog", "soat": 16.0, "ob": "kunduz", "odam": [T, ["Elchi Klavixo", "savdogarp0", 0.2, -1.8, "elchi", 0.8]], "gap": [
		[1, "Bunday bog'ni yetti qirol saroyida ko'rmaganman!", "hayrat", "keng"], [0, "Kuchimizga shubha qilsang, qurgan imoratlarimizga boq.", "gurur", "past"], [0, "Qirolingga salom ayt. O'g'lim ishlari qalay?", "quvonch", "yuz"]]},
	"qarshi": {"nom": "Qarshi, 1366-yil. Tun", "joy": "qala", "soat": 21.5, "ob": "shom", "odam": [T, ["Amir Joku", "amir0", -0.3, -1.7, "sarkarda", 0.6]], "gap": [
		[1, "Ichkarida o'n ikki ming, biz esa ikki yuz qirq uch kishimiz.", "qorquv", "yon"], [0, "Shuning uchun bizni kutishmayapti.", "tinch", "yuz"], [0, "Handaqdan o'zim o'taman. Darvoza ochilganda karnay chaling.", "jiddiy", "past"]]},
	"otror": {"nom": "O'tror, 1405-yil fevral", "joy": "qarorgoh", "soat": 20.4, "ob": "shom", "odam": [T, ["Shohruh Mirzo", "amir0", 0.3, -1.7, "yosh", 0.9]], "gap": [
		[1, "Ota, isitmangiz tushmayapti. Yurishni to'xtating.", "gam", "keng"], [0, "[sigh] Yetmish bahorni ko'rdim, bunday qishni ko'rmaganman.", "gam", "yuz"], [0, "Men bir hovuch o'qni bog'ladim. Uni yechib yubormang.", "gam", "yuz"], [1, "So'z beramiz, ota.", "gam", "yuz"], [0, "Qilichimni emas, adolatimni meros oling.", "tinch", "past"]]},
}
# Temurning jang, saroy va boshqa joylardagi gaplari: matn -> hissiyot
const TEMUR := {"Olg'a! Hujum!": "baqir", "To'xtang! Turib himoyalaning!": "baqir", "Ortimdan yuring!": "baqir", "Chekinamiz!": "baqir", "Shu yerda dam olamiz.": "tinch", "Qani, ketdik!": "gurur",
	"Olg'a, bahodirlar! G'alaba bizniki!": "baqir", "Halqa bo'ling!": "baqir", "Qalqon devor! Jips turing!": "baqir", "Otimni keltiring!": "baqir", "Safda turing! Qochgan nomard!": "jahl", "[sigh] Yana shuncha yigit yotibdi...": "gam", "G'alaba! Yurt sizdan rozi bo'lsin!": "baqir", "Yarador bo'ldim! Meni yoping!": "ogriq"}

static func ovoz(kim: String, m: String) -> String: return "res://ovoz/g/%s.mp3" % (kim + m).md5_text().left(12)
static func toza(m: String) -> String: return m.replace("[sigh] ", "") # yozuvda belgi ko'rinmaydi
