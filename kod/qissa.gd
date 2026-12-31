extends RefCounted
# Sujet: tayyor ssenariy yo'q. Har kuni dunyo holatiga qarab voqea tug'iladi, o'yinchi tanlaydi, tanlovi keyingi voqealarni ochadi yoki yopadi.
# s.qissa: ochiq [{k, joy, kun, d?}], bolgan {k: [kun, tanlov]}, ahd [va'dalar], solnoma [[kun, matn]]
const H = preload("res://kod/holat.gd")
const Olam = preload("res://kod/olam.gd")
const Din = preload("res://kod/din.gd")
const YOL := ["samarqand", "buxoro", "toshkent", "otror", "urganch", "marv", "hirot", "nishopur", "sultoniya", "tabriz", "bagdod", "qashqar", "turfon"] # Ipak yo'lining katta bekatlari
const MUHLAT := 9 # shuncha kun kutadi, keyin voqea o'zi o'tib ketadi
const ENG_KOP := 3 # bir vaqtda ochiq voqealar
const TAKROR := {"nola": 14, "karvonboshi": 10, "qahat": 21, "sulhchi": 15, "ona": 25, "tanga": 20, "safdosh": 16, "talon": 12, "hosil": 60, "suv": 60, "vabo": 45, "uzoq": 40} # qaytalanadigan voqealar orasidagi kunlar

static func _nom(k: String) -> String: return Olam.J.joy[k].nom
static func _mol(m: String) -> String: return load("res://kod/bozor.gd").MOL[m][0].to_lower()
static func _dnom(d: String) -> String: return Olam.J.davlat[d].nom
static func boldi(k: String, tanlov := -1) -> bool: return H.s.qissa.bolgan.has(k) and (tanlov < 0 or int(H.s.qissa.bolgan[k][1]) == tanlov)
static func _otdi(k: String) -> int: return H.s.kun - int(H.s.qissa.bolgan[k][0]) if boldi(k) else 9999
static func ozim(yon: String) -> String: # berilgan joyga eng yaqin o'z shahrim; bo'lmasa Kesh
	var r := "kesh"
	for k: String in Olam.J.joy: if H.meniki(k) and H.olis(k, yon) < H.olis(r, yon): r = k
	return r

static func bob() -> String: # davr nomi: hozirgi kuchdan
	var n := H.shaharlar()
	if n == 0: return "Yurtsiz amir"
	if n < 4: return "Ulus uchun kurash"
	if n < 10: return "Movarounnahr amiri"
	if n < 25: return "Turon sohibqironi"
	return "Yetti iqlim hukmdori" if n < 80 else "Jahongir"

# ---------- Qaysi voqea hozir mumkin: [kaliti, og'irligi, joyi, qo'shimcha] ----------
static func mumkin() -> Array:
	var s := H.s
	var n := H.jami()
	var sh := H.shaharlar()
	var r := []
	var q := func(k: String, w: float, joy: String, x := {}) -> void:
		if s.qissa.ochiq.any(func(o): return o.k == k): return
		if boldi(k) and _otdi(k) < int(TAKROR.get(k, 99999)): return
		r.append([k, w, joy, x])
	if sh == 0:
		q.call("hoji", 100.0, "kesh")
		if boldi("hoji", 0) and _otdi("hoji") >= 4: q.call("hoji2", 60.0, "kesh")
	if n < 400 and H.egasi("marv") == "jovun": q.call("alibek", 5.0, "marv")
	if n > 40 and n < 1500 and H.egasi("zaranj") == "seyiston": q.call("seyiston", 6.0, "zaranj")
	if n > 60 and H.egasi("samarqand") == "mogul": q.call("sarbador", 14.0, "samarqand")
	if boldi("sarbador", 0) and H.meniki("samarqand"): q.call("sarbador2", 40.0, "samarqand")
	if n > 120: q.call("baraka", 9.0, "termiz" if H.meniki("termiz") or H.munosabat(H.egasi("termiz")) > -30 else "kesh")
	if s.ittifoq and H.husayn_tirik() and s.oltin > 80: q.call("quda", 12.0, "kesh")
	if not H.husayn_tirik() and H.meniki("balx"): q.call("saroymulk", 45.0, "balx")
	if n > 500 and H.egasi("urganch") == "xorazm" and H.munosabat("xorazm") < 0: q.call("yakkama", 14.0, "urganch")
	if sh >= 3 and H.davlat_shaharlari("oqorda") > 0: q.call("toxtamish", 10.0, ozim("otror"))
	if boldi("toxtamish", 0) and _otdi("toxtamish") >= 12 and H.davlat_shaharlari("oqorda") > 0: q.call("toxtamish2", 40.0, ozim("otror"))
	if H.meniki("sheroz"): q.call("hofiz", 30.0, "sheroz")
	if H.meniki("dimashq"): q.call("xaldun", 45.0, "dimashq")
	if n > 3500 and H.egasi("dehli") == "dehli" and (H.meniki("multon") or H.meniki("lohur") or H.meniki("kobul")): q.call("fil", 20.0, ozim("dehli"))
	if sh >= 8 and H.meniki("samarqand"): q.call("klavixo", 9.0, "samarqand")
	if sh >= 8 and H.meniki("samarqand") and s.oltin > 2500: q.call("memor", 10.0, "samarqand")
	if sh >= 10 and H.davlat_shaharlari("usmonli") > 0: q.call("rum", 10.0, ozim("sivas"))
	if sh >= 14 and H.meniki("otror") and not H.meniki("xonbaliq") and H.fasl_nomi() == "qish": q.call("qish", 30.0, "otror")
	if sh >= 4 and not H.husayn_tirik(): q.call("qurultoy", 30.0, "samarqand" if H.meniki("samarqand") else "kesh")
	if sh >= 3: q.call("xoin", 14.0, "samarqand" if H.meniki("samarqand") else "kesh", {"kim": randi() % 3})
	if sh >= 5: q.call("shohruh", 9.0, "samarqand" if H.meniki("samarqand") else "kesh")
	if sh >= 3 and H.egasi("urganch") == "xorazm" and H.munosabat("xorazm") > -20: q.call("xonzoda", 14.0, "kesh")
	if boldi("xonzoda", 0) and _otdi("xonzoda") >= 14: q.call("jahongir", 30.0, "samarqand" if H.meniki("samarqand") else "kesh")
	if H.meniki("isfahon") and s.soliq: q.call("isfahon", 40.0, "isfahon")
	if H.egasi("tiflis") == "gurjiston" and sh >= 6 and (H.meniki("tabriz") or H.meniki("sultoniya") or H.meniki("bagdod")): q.call("bagrat", 14.0, ozim("tiflis"))
	if H.meniki("samarqand") and ["dimashq", "dehli", "tabriz", "bagdod", "urganch"].any(H.meniki): q.call("hunarmand", 16.0, "samarqand")
	if s.uylar.values().any(func(u): return u.get("askar", false)): q.call("safdosh", 10.0, ozim("samarqand"))
	if sh >= 1 and s.oltin > 60: q.call("tanga", 6.0, ozim("samarqand"))
	# takrorlanadigan: har safar boshqa shahar va boshqa odamlar
	var meni: Array = Olam.J.joy.keys().filter(func(k): return H.meniki(k) and k != "kesh")
	if meni: q.call("nola", 6.0, meni.pick_random())
	q.call("ona", 3.0, ozim("kesh"))
	if n >= 6: q.call("karvonboshi", 7.0, ozim("buxoro"))
	if H.fasl_nomi() == "qish" and s.oltin > 100: q.call("qahat", 9.0, ozim("andijon") if randf() < 0.5 else (meni.pick_random() if meni else "kesh"))
	var tl: Dictionary = s.talangan
	if tl and s.kun - int(tl.kun) <= 4 and (sh == 0 or H.meniki(tl.dan) or H.meniki(tl.ga) or H.olis(tl.ga, ozim(tl.ga)) < 1500.0): q.call("talon", 22.0, ozim(tl.ga), {"dan": tl.dan, "ga": tl.ga, "m": tl.m})
	if meni and H.fasl_nomi() == "kuz": q.call("hosil", 9.0, meni.pick_random())
	if meni and H.fasl_nomi() == "yoz": q.call("suv", 9.0, meni.pick_random())
	var boshqa: Array = meni.filter(func(k): return Din.din(k) != "islom")
	if boshqa: q.call("ibodat", 14.0, boshqa.pick_random())
	if YOL.filter(func(k): return Olam.J.joy.has(k) and H.meniki(k)).size() >= 3 and s.oltin > 200: q.call("yorliq", 25.0, "samarqand" if H.meniki("samarqand") else ozim("samarqand"))
	if boldi("yorliq", 0) and _otdi("yorliq") >= 10: q.call("uzoq", 16.0, ozim("samarqand"))
	if sh >= 2: for kv: Dictionary in s.karvon: if kv.hol == "tur" and H.meniki(kv.dan) and kv.dan != "kesh": # kasallik faqat haqiqatan kelgan karvon bilan keladi
		q.call("vabo", 5.0, kv.dan, {"m": kv.m})
		break
	for y: Dictionary in s.yurish:
		if H.meniki(y.ga) or H.egasi(y.ga) == "qaroqchi" or sh == 0 or H.olis(y.ga, ozim(y.ga)) > 2500.0: continue
		q.call("sulhchi", 12.0, ozim(y.ga), {"dan": y.dan, "ga": y.ga, "hujum": y.davlat, "himoya": H.egasi(y.ga)})
		break
	return r

static func kun_otdi() -> void:
	var z: Dictionary = H.s.qissa
	if not H.s.boshlangan: return
	for a: Dictionary in z.ahd.duplicate(): _ahd_kor(a)
	for o: Dictionary in z.ochiq.duplicate():
		if H.s.kun - int(o.kun) < MUHLAT and yaroqli(o): continue
		z.ochiq.erase(o)
		if H.s.kun - int(o.kun) >= MUHLAT:
			z.bolgan[o.k] = [H.s.kun, 99]
			H.xabar("%s: sizni kutib, ketib qolishdi." % tarif(o).nom)
	if z.ochiq.size() >= ENG_KOP or (z.ochiq.size() > 0 and randf() > 0.35): return
	var l := mumkin()
	var jami := 0.0
	for x: Array in l: jami += x[1]
	var t := randf() * jami
	for x: Array in l:
		t -= x[1]
		if t > 0.0: continue
		z.ochiq.append({"k": x[0], "joy": x[2], "kun": H.s.kun, "d": x[3]})
		H.xabar("%sda sizni kutishyapti: %s" % [_nom(x[2]), tarif(z.ochiq[-1]).nom])
		return

static func yaroqli(o: Dictionary) -> bool: # voqeaning sababi yo'qolgan bo'lsa, u ham yopiladi
	match o.k:
		"sarbador": return H.egasi("samarqand") == "mogul"
		"seyiston": return H.egasi("zaranj") == "seyiston"
		"alibek": return H.egasi("marv") == "jovun"
		"yakkama": return H.egasi("urganch") == "xorazm"
		"quda": return H.s.ittifoq
		"fil": return H.egasi("dehli") == "dehli"
		"nola", "memor", "klavixo", "hunarmand", "isfahon", "saroymulk", "hofiz", "xaldun", "sarbador2", "qish", "hosil", "suv", "ibodat", "vabo", "yorliq", "uzoq": return H.meniki(o.joy)
		"sulhchi": return H.s.yurish.any(func(y): return y.dan == o.d.dan and y.ga == o.d.ga)
	return true

# ---------- Voqea matni va tanlovlari ----------
# tanlov: [tugma, ta'sir, natija matni] yoki omadga bog'liq: [tugma, ta'sir, natija, ehtimol, omadsiz ta'sir, omadsiz natija]
# ta'sir: oltin, otliq, foiz (otliqning necha foizi ketadi), mun {davlat: son}, husayn, kuch {joy: ko'paytma}, dam (soat), ombor {shahar: [mol, miqdor]}, ahd {tur, joy, kun, m, yutuq, jazo}
static func tarif(o: Dictionary) -> Dictionary:
	var s := H.s
	var n := H.jami()
	var d: Dictionary = o.get("d", {})
	var b := maxi(30, int(H.boj() * 0.6)) # narxlar davlat boyligiga mos
	match o.k:
		"hoji": return {"nom": "Hoji Barlos qochyapti", "kal": "yolovchi0", "m": "Mo'g'ul xoni Tug'luq Temur qo'shini yaqinlashdi. Barloslar boshlig'i Hoji Barlos ko'chini ortib, Xurosonga ketyapti.\n\n«Yurt qolsin, jon omon bo'lsin. Yuribsanmi biz bilan?»",
			"asl": "Tarixda Temur qolib, xon bilan kelishgan va barloslar yurti unga topshirilgan.", "t": [
			["Qolaman. Xon bilan o'zim gaplashaman", {"mun": {"mogul": 45}, "otliq": 8}, "Xon yosh amirning dadilligini yoqtirdi. Yurtda qolgan yigitlar sizga qo'shildi."],
			["Siz bilan Xurosonga ketaman", {"mun": {"kart": 25, "jovun": 15}, "otliq": 4, "oltin": 40}, "Hoji Barlos yo'l xarajatini berdi. Xurosonda sizni endi taniydilar."],
			["Hech qayerga ketmayman, xonga ham bosh egmayman", {"mun": {"mogul": -40}, "otliq": 16}, "Mag'rur so'zingiz ovulma-ovul tarqaldi. Botirlar kelyapti, mo'g'ullar esa eslab qoldi."]]}
		"qurultoy": return {"nom": "Qurultoy: xon kim bo'ladi?", "kal": "yolovchi0", "m": "Beklar oq kigiz atrofida yig'ildi. Chingizxon yasosiga ko'ra xon faqat uning avlodidan bo'ladi. Siz esa barlossiz.\n\n«Amirim, qilich sizda. Lekin taxtga kimni o'tqazamiz?»",
			"asl": "Tarixda 1370-yil qurultoyida Suyurg'atmish xon qilib ko'tarilgan, Temur esa butun umr amir unvonida qolgan.", "t": [
			["Suyurg'atmish xon bo'lsin, ishni men yuritaman", {"mun": {"mogul": 20, "oqorda": 20, "duglat": 15, "oltin": 15}, "otliq": 180}, "Xon oq kigizda ko'tarildi. Farmonlar uning nomidan, qarorlar esa sizdan chiqadi."],
			["Xon kerak emas. Men o'zim hukmdorman", {"mun": {"mogul": -30, "oqorda": -25, "oltin": -20}, "otliq": 420}, "Bir nechta bek indamay chiqib ketdi. Yoshlar esa ismingizni osmonga ko'tardi."],
			["Har yurt o'z kengashini tuzsin", {"oltin": -b, "mun": {"sarbador": 30, "badaxshon": 15, "xuttalon": 15, "hisor": 15}}, "Qo'shnilar hayron: bunday amirni hali ko'rmagan edilar."]]}
		"xoin": # izlar aybdorga qarab chiqadi: diqqat bilan o'qigan topadi
			var iz: Array = [["Xat turkiycha, xatosiz yozilgan. Muhri xazina mumidan, sanasi esa boj yig'ilgan kun.", "Mirzo Barot"], ["Xatda qaysi darvozani qaysi yuzboshi qo'riqlashi yozilgan. Qog'ozidan ot teri hidi keladi.", "Yuzboshi Qutlug'"], ["Xatda faqat kechki dasturxonda aytgan gaplaringiz bor. Chetiga osh yog'i tomgan.", "Dasturxonchi Nodir"]][int(d.get("kim", 0))]
			var r := []
			for i: int in 3:
				var nom: String = ["Mirzo Barot", "Yuzboshi Qutlug'", "Dasturxonchi Nodir"][i]
				r.append(["%s xoin" % ["Xazinachi " + nom, nom, nom][i], {"oltin": b * 3, "otliq": 60}, "%s tiz cho'kdi: hammasini tan oldi. Uning sandig'idan begona oltin chiqdi." % nom] if i == int(d.get("kim", 0)) else ["%s xoin" % ["Xazinachi " + nom, nom, nom][i], {"oltin": -b * 2, "foiz": 6}, "%s begunoh ekan. Haqiqiy xoin %s o'sha kecha xazinaning bir qismini olib qochdi." % [nom, iz[1]]])
			return {"nom": "Saroydagi xoin", "kal": "soqchi0", "m": "Chegarada tutilgan chopardan xat topildi: kimdir sirlaringizni dushmanga sotyapti. Unga uch kishi yaqin edi: xazinachi Mirzo Barot, darvoza yuzboshisi Qutlug' va dasturxonchi Nodir.\n\n%s" % iz[0], "t": r}
		"mironshoh": return {"nom": "Mironshohning taqdiri", "kal": "amir0", "m": "O'g'lingiz Sultoniyada xazinani sochgan, imoratlarni buzgan. Beklar jim, hukmingizni kutyapti.",
			"asl": "Tarixda Temur 1399-yilda o'g'lini noiblikdan olgan, uning bir necha ulfatini esa osgan.", "t": [
			["Noiblikdan olaman, yonimda yuradi", {"mun": {"jaloiriy": 10, "shirvon": 15}, "otliq": 200}, "Mironshoh qilichini oyog'ingiz ostiga qo'ydi. Keyingi yurishda u oldingi safda bo'ladi."],
			["Kechiraman, xazinani o'zim to'ldiraman", {"oltin": -b * 3}, "O'g'lingiz yig'ladi. Beklar esa bir-biriga qaradi."],
			["Ulfatlari jazolansin, o'zi tuzatsin", {"oltin": b * 2, "mun": {"jaloiriy": -10}}, "Ulfatlar uyidan sochilgan oltinning yarmi topildi."]]}
		"boyazid": return {"nom": "Asir sulton", "kal": "usmonli0", "m": "Sulton Boyazid qarshingizda. Butun Rum yurti sizning so'zingizni kutyapti.",
			"asl": "Tarixda Boyazid 1403-yil mart oyida asirlikda vafot etgan. Temir qafas haqidagi hikoya keyinroq to'qilgan deb hisoblanadi.", "t": [
			["Izzat bilan mehmon qilaman", {"mun": {"usmonli": 40, "misr": 15, "qaramon": 15}, "oltin": -b}, "Sultonga alohida chodir va o'z odamlari berildi. Rum beklari bunday hurmatni kutmagan edi."],
			["To'lov evaziga ozod qilaman", {"oltin": b * 8, "mun": {"usmonli": 15}}, "O'g'illari uch karvon oltin yubordi. Sulton ketayotib bir marta orqasiga qaradi."],
			["Yurtini o'g'illariga bo'lib beraman", {"kuch": {"anqara": 0.4, "bursa": 0.5}, "mun": {"usmonli": -30, "qaramon": 40, "vizantiya": 25}}, "Aka-ukalar bir-biriga qilich ko'tardi. Rumda endi bitta sulton yo'q."]]}
		"shohruh": return {"nom": "Shatranj ustidagi xushxabar", "kal": "yolovchi0", "m": "Shatranjda shohga rux bilan kisht berib turganingizda chopar yugurib kirdi.\n\n«Amirim, suyunchi! O'g'il ko'rdingiz!»",
			"asl": "Rivoyatga ko'ra, Shohruhning ismi 1377-yilda aynan shu shatranj o'yinidan kelib chiqqan: shoh va rux.", "t": [
			["Ismi Shohruh bo'lsin. Shaharga osh tortilsin", {"oltin": -b, "otliq": 90, "mun": {"kart": 10}}, "Uch kun qozon tushmadi. Raqibingiz ham o'yinni durang deb topdi."],
			["Uning nomidan madrasaga yer ajrataman", {"oltin": -b * 2, "mun": {"buxoro": 25, "termiz": 25, "misr": 10}}, "Ulamolar bolaga uzoq umr tilab duo qildi."],
			["Suyunchini choparga bering, o'yinni tugataman", {"oltin": -20, "dam": 3}, "O'yinni yutdingiz. Chopar esa bir umr shu kunni gapirib yurdi."]]}
		"xonzoda": return {"nom": "Xorazm malikasi", "kal": "savdogar0", "m": "Beklar maslahat beryapti: So'fiylar xonadonidan Xonzodabegimni katta o'g'lingiz Jahongirga so'rasak, urushsiz qarindosh bo'lamiz.\n\nYusuf So'fining elchisi ham javob kutyapti.",
			"asl": "Tarixda Xonzodabegim 1374-yil atrofida Jahongirga uzatilgan. Uning karvoni Samarqandga misli ko'rilmagan sovg'alar bilan kirgan.", "t": [
			["Sovchi yuboramiz, to'y katta bo'lsin", {"oltin": -b * 2, "mun": {"xorazm": 60, "oqorda": 10}}, "Kelin karvoni oq tuyalarda keldi. Xorazm bilan chegara tinchidi."],
			["Qiz bilan birga Kat shahrini ham so'raymiz", {"kuch": {"urganch": 0.75}, "mun": {"xorazm": -20}}, "So'fiy rad etdi, lekin beklarining yarmi sizni haq deb bildi.", 0.6, {"mun": {"xorazm": -45}}, "So'fiy elchingizni zindonga tashladi. Endi gapni qilich hal qiladi."],
			["Hozir to'y vaqti emas", {"mun": {"xorazm": -5}}, "Elchi sovg'asini qaytarib oldi va jo'nab ketdi."]]}
		"jahongir": return {"nom": "Shahzoda Jahongir og'ir yotibdi", "kal": "yolovchi0", "m": "Tabib ko'zingizga qaray olmayapti. Yigirma yoshli o'g'lingiz necha kundan beri isitmada.\n\n«Amirim, qo'limdan kelgani shu. Qolgani Allohdan.»",
			"asl": "Tarixda Jahongir 1376-yil atrofida, taxminan yigirma yoshida vafot etgan. Temur uni Keshda, Dorussaodatda dafn ettirgan.", "t": [
			["Yurishlarni to'xtataman, yonida bo'laman", {"dam": 72, "oltin": -b, "mun": {"xorazm": 10}}, "Uch kechani uning yonida o'tkazdingiz. Tong otganda qo'lingizni qisib, suv so'radi.", 0.4, {"dam": 72, "foiz": 2}, "Tongga yaqin nafasi tindi. Butun saroy qora kiydi, siz esa bir kun hech kim bilan gaplashmadingiz."],
			["Eng yaxshi tabiblarni chaqiring", {"oltin": -b * 3}, "Hirotdan kelgan tabib isitmani tushirdi. Shahzoda sekin-asta oyoqqa turyapti.", 0.55, {"oltin": -b * 3, "foiz": 2}, "Tabib yo'lda kechikdi. Keshda yangi maqbaraga poydevor qo'yildi."],
			["Lashkar kutmaydi. Meni xabardor qilib turinglar", {"otliq": 40, "foiz": 5}, "Yo'lda qora xabar yetdi. Lashkar jim yurdi, ba'zilar uyiga qaytib ketdi."]]}
		"isfahon": return {"nom": "Isfahonda soliq g'alayoni", "kal": "yolovchi0", "m": "Kechasi nog'ora chalindi va shahar ko'chaga chiqdi. Boj yig'uvchilar o'ldirilgan, darvoza yopilgan.\n\nSarkardalar bir ovozdan jazo so'rayapti. Imom esa omonlik.",
			"asl": "Tarixda 1387-yilda Isfahon qo'zg'olonidan keyin Temur shahar ahlini qirg'in qildirgan. Bu uning eng qora sahifalaridan biri.", "t": [
			["Aybdorlarni sud qilaman, shaharga tegilmasin", {"oltin": -H.shahar_boji("isfahon") * 2, "mun": {"muzaffar": 35, "jaloiriy": 15}}, "Besh kishi jazolandi, bozor ertasiga ochildi. Fors shaharlari buni eshitdi."],
			["Isfahondan bir yil katta soliq olinmaydi", {"oltin": -H.shahar_boji("isfahon") * 5, "otliq": 260, "mun": {"muzaffar": 25}}, "Shahar o'zi darvozani ochdi. Yigitlar safingizga yozildi."],
			["Shahar jazosini olsin", {"oltin": H.shahar_boji("isfahon") * 4, "mun": {"muzaffar": -60, "jaloiriy": -40, "misr": -30, "kart": -20}}, "Shahar jim bo'ldi. Endi har bir qal'a sizga oxirigacha qarshilik qiladi."]]}
		"bagrat": return {"nom": "Gurjiston shohi Bagrat", "kal": "savdogar0", "m": "Tog'dan Bagrat V ning elchisi tushdi, qo'lida eski zirh.\n\n«Shohim deydi: bu zirhni Dovud payg'ambar yasagan ekan. Do'stga sovg'a, yovga esa ko'rsatib qo'yamiz.»",
			"asl": "Tarixda Temur 1386-yilda Tiflisni olib, Bagratni asir qilgan. Shoh dinini o'zgartirganini aytib qutulgan va keyin yana isyon ko'targan.", "t": [
			["Zirhni olaman. Tog' yo'llari ochiq bo'lsin", {"mun": {"gurjiston": 45, "trabzon": 15}, "oltin": -b}, "Dovonlarda karvonlaringizni endi gurji soqchilar kuzatyapti."],
			["Zirhni emas, qal'a kalitini keltirsin", {"mun": {"gurjiston": -40}, "kuch": {"tiflis": 0.8}, "otliq": 80}, "Elchi rangini yo'qotdi. Tiflisda knyazlar ikkiga bo'lindi."],
			["Yig'im to'lasa, tegmayman", {"oltin": b * 2, "mun": {"gurjiston": 5}}, "Shoh rozi bo'ldi. Lekin tog'liklar buni uzoq eslaydi."]]}
		"hunarmand": return {"nom": "Olingan shaharlar ustalari", "kal": "yolovchi0", "m": "Zabt etilgan yurtlardan yuzlab usta yig'ildi: shishagar, zargar, qurolsoz, koshinkor. Mulozimlar hammasini Samarqandga ko'chirmoqchi.\n\nBir keksa shishagar: «Amirim, qo'lim yuradi, lekin yuragim o'sha yerda qoldi», dedi.",
			"asl": "Tarixda Temur Dimashq, Dehli va boshqa shaharlardan minglab ustani Samarqandga ko'chirgan.", "t": [
			["Oilasi bilan kelsin, uy va haq beraman", {"oltin": -b * 3, "mun": {"misr": 15, "jaloiriy": 10}, "ahd": {"tur": "kut", "kun": 8, "m": "Ustalar mahallasi ishga tushishini kutish", "yutuq": {"oltin": b * 6}}}, "Samarqandda yangi mahallalar paydo bo'ldi. Bozorda endi yetti yurt tilida savdolashadilar."],
			["Kim xohlasa qoladi, qolgani uyiga qaytsin", {"mun": {"misr": 30, "jaloiriy": 25, "dehli": 20, "arab": 15}, "oltin": -b}, "Yarmi qoldi. Qolganlar yurtiga borib, sizning adolatingizni gapirdi."],
			["Hammasi ko'chirilsin, savol yo'q", {"oltin": b * 2, "mun": {"misr": -25, "jaloiriy": -20, "dehli": -15}}, "Ustaxonalar kechayu kunduz ishlayapti. Ustalar esa derazadan g'arbga qaraydi."]]}
		"safdosh": return {"nom": "Safdagi o'g'ildan xat", "kal": "ayol0", "m": "Uyida mehmon bo'lganingiz oiladan ona keldi. O'g'li safingizga qo'shilgan edi.\n\n«Xati kelmay qoldi, amirim. Tirikmi? Bitta so'z aytsangiz bas.»", "t": [
			["Uni chaqirtiraman, uch kun uyida bo'lsin", {"dam": 6, "otliq": 12}, "Yigit onasining bo'yniga osildi. Uch kundan keyin o'zi bilan mahalladoshlarini ham olib keldi."],
			["Maoshini oldindan beraman", {"oltin": -40, "otliq": 4}, "Ona tangalarni ro'moliga tugdi. Ko'chada sizni duo qilib ketdi."],
			["Askarning onasi sabr qiladi", {"foiz": 1}, "Ona ketdi. Shu gapni eshitgan bir necha askar kechasi postini tashlab ketdi."]]}
		"tanga": return {"nom": "%s bozorida soxta tanga" % _nom(o.joy), "kal": "savdogar0", "m": "Savdogar ikki tangani tishlab ko'rsatdi: biri kumush, biri ustidan oqartirilgan mis.\n\n«Bir hafta bo'ldi, amirim. Yana bir hafta shunday bo'lsa, hech kim hech kimga ishonmay qo'yadi.»", "t": [
			["Soxta tangani asliga almashtirib beraman", {"oltin": -mini(b, maxi(40, int(s.oltin * 0.25))), "otliq": 30, "mun": {"buxoro": 12}}, "Navbat ikki kun tugamadi. Bozor esa ertasiga gavjum bo'ldi."],
			["Muhrni o'zgartiramiz, uch halqa zarb qilinsin", {"oltin": -30}, "Yangi tangadagi uch halqani soxtalashtirish qiyin ekan. Boj ham to'liq tusha boshladi.", 0.7, {"oltin": -60}, "Soxtakorlar bir haftada yangisini ham o'rgandi. Bozor hanuz notinch."],
			["Soxtakorni topgan odamga mukofot", {"oltin": 60 + int(b / 2.0)}, "Uni o'z shogirdi ushlab berdi. Yerto'lasidan bir xum kumush chiqdi.", 0.55, {"oltin": -50, "mun": {"buxoro": -6}}, "Begunoh zargarni tutib kelishdi. Xatoni bilguncha bozor ikki kun yopildi."]]}
		"hoji2": return {"nom": "Hoji Barlos qaytdi", "kal": "yolovchi0", "m": "Xavf o'tgach, Hoji Barlos Xurosondan qaytdi. Barlos beklari ikkiga bo'lindi: kimdir unga, kimdir sizga ergashyapti.\n\n«Yurtning kattasi menman. Joyimni bo'shat.»",
			"asl": "Tarixda beklar Hoji Barlos tomonga o'tib ketgan va Temur bir muddat unga bo'ysunishga majbur bo'lgan.", "t": [
			["Kattaligingizni tan olaman", {"foiz": 20, "oltin": 120, "mun": {"kart": 10}}, "Beklarning bir qismi unga o'tdi, evaziga xazinadan ulush oldingiz. Hozircha."],
			["Beklarga sovg'a ulashaman", {"oltin": -90, "otliq": 26}, "Beklar kim saxiy bo'lsa, o'shanga ergashdi. Hoji Barlos yolg'iz qoldi."],
			["Maydonda hal qilamiz", {"otliq": 34}, "Qisqa to'qnashuvda uning odamlari qurol tashlab, sizga o'tdi.", 0.35 + minf(0.4, n / 120.0), {"foiz": 30}, "Kutilmagan zarba yedingiz. Yurtdan bir muddat uzoqroq yurgan ma'qul."]]}
		"alibek": return {"nom": "Alibekning taklifi", "kal": "savdogar0", "m": "Marv cho'lidagi Jovun-i Qurbon begi Alibek sizni mehmonga chorlayapti.\n\n«Dasturxonim ochiq. Ozroq odam bilan keling, ko'p otni sug'orolmaymiz.»\n\nCho'pon qulog'ingizga shivirladi: zindonini ham tozalatayotgan emish.",
			"asl": "Tarixda Alibek Temurni ayoli bilan birga qo'lga olib, ushlab turgan.", "t": [
			["Boraman, lekin askarlarim tepalik ortida kutadi", {"oltin": 160, "mun": {"jovun": 10}}, "Tuzoqni ko'rib, askaringizga ishora berdingiz. Alibek uzr so'rab, xun to'ladi.", 0.6, {"foiz": 25, "dam": 48}, "Askarlar kechikdi. Ikki kun zindonda qoldingiz, chiqib olguncha bir qancha odam tarqalib ketdi."],
			["Sovg'a yuboraman, o'zim bormayman", {"oltin": -30, "mun": {"jovun": 25}}, "Alibek sovg'ani oldi. Endi cho'l yo'li sizga ochiqroq."],
			["Tuzog'ini hammaga aytaman", {"mun": {"jovun": -30, "sarbador": 15, "kart": 15}}, "Qo'shnilar Alibekdan ehtiyot bo'ladigan bo'ldi va sizni hushyor amir deb bildi."]]}
		"seyiston": return {"nom": "Seyiston maligining iltimosi", "kal": "savdogar0", "m": "Malikning qal'alarini isyonchilar egallab olgan.\n\n«Qaytarib bersang, xazinam sen bilan bo'linadi», deydi u. Lekin uning o'z odamlari sizga yomon qarab turibdi.",
			"asl": "Tarixda Temur 1363-yil atrofida Seyistonda o'q yeb, o'ng oyog'i va qo'li umrbod shikastlangan.", "t": [
			["Qal'alarni olib beraman", {"oltin": 380, "mun": {"seyiston": 35}, "foiz": 6}, "Uch qal'a olindi. Malik so'zida turdi.", 0.55, {"oltin": 120, "foiz": 18, "dam": 40, "mun": {"seyiston": -20}}, "Malik isyonchilar bilan yarashib, sizga qarshi chiqdi. O'q yaralaridan ikki kun yotdingiz."],
			["Pulning yarmini oldindan bersin", {"oltin": 170, "foiz": 4, "mun": {"seyiston": 10}}, "Bitta qal'ani olib berdingiz va halol haqingiz bilan qaytdingiz."],
			["Birovning janjali menga kerakmas", {}, "Tinch yo'lingizda davom etdingiz."]]}
		"sarbador": return {"nom": "Samarqand sarbadorlari", "kal": "yolovchi0", "m": "Darvoza yonida hunarmandlar va madrasa tolibi kutib turibdi.\n\n«Mo'g'ullar shaharni sharmanda qildi. Biz ko'chalarni to'sib, o'zimiz jang qilamiz. Boshimiz dorga ketsa ham mayli. Faqat qurol va sizning so'zingiz kerak.»",
			"asl": "Tarixda 1365-yilda Samarqandni mo'g'ullardan shaharliklarning o'zi himoya qilgan.", "t": [
			["Qurol beraman va shaharni birga olamiz", {"oltin": -120, "kuch": {"samarqand": 0.55}, "ahd": {"tur": "ol", "joy": "samarqand", "kun": 16, "m": "Samarqandni 16 kun ichida ozod qilish", "yutuq": {"otliq": 300, "oltin": 400}, "jazo": {"kuch": {"samarqand": 1.8}, "mun": {"sarbador": -30}}}}, "Kechasi ko'chalarda to'siqlar tiklandi, garnizon ancha siyraklashdi. Endi navbat sizniki."],
			["Kuchim yetmaydi. Ehtiyot bo'linglar", {"mun": {"sarbador": 5}}, "Ular indamay ketdi. Shahar nafasini ichiga yutib kutyapti."],
			["Mo'g'ul noibiga xabar beraman", {"oltin": 260, "mun": {"mogul": 35, "sarbador": -50}, "kuch": {"samarqand": 1.3}}, "Noib oltin berdi. Samarqand ko'chalarida ismingiz endi boshqacha aytiladi."]]}
		"sarbador2": return {"nom": "Ozod Samarqand kimniki?", "kal": "yolovchi0", "m": "Shahar olindi. Sarbador boshliqlari qurolini topshirmayapti.\n\n«Biz jonimizni tikdik. Endi soliq va hukmni shahar kengashi ham hal qilsin.»",
			"asl": "Tarixda Husayn va Temur sarbador boshliqlarini qo'lga olib, ko'pini qatl ettirgan.", "t": [
			["Kengash bo'lsin, soliq yengillashsin", {"oltin": -300, "otliq": 350, "mun": {"sarbador": 45}}, "Shahar bayram qildi. Hunarmandlar o'z puliga askar chiqardi."],
			["Boshliqlarini saroyga xizmatga olaman", {"oltin": -120, "otliq": 120, "mun": {"sarbador": 15}}, "Ko'pi rozi bo'ldi. Hokimiyat sizda, hurmat ham joyida."],
			["Qurolni topshirishsin, yo'qsa qamalaman", {"oltin": 350, "mun": {"sarbador": -45, "buxoro": -10}}, "Tartib o'rnatildi, lekin darvozada endi sizni jimgina kutib oladilar."]]}
		"baraka": return {"nom": "Sayyid Baraka", "kal": "yolovchi0", "m": "Oq soqolli sayyid qo'lida bayroq, yonida katta nog'ora bilan yo'lingizga chiqdi.\n\n«Bular hukmdorlik belgisi. Men ularni egasiga olib keldim. Ko'tara olasanmi?»",
			"asl": "Tarixda Sayyid Baraka Temurga bayroq va nog'ora bergan, umr bo'yi maslahatchisi bo'lgan. Temur uning yoniga dafn etilgan.", "t": [
			["Qabul qilaman. Sizga Andxud yeridan ulush", {"oltin": -b * 2, "otliq": maxi(60, n / 8), "mun": {"termiz": 50, "buxoro": 15}}, "Nog'ora ovozi vodiyga tarqaldi. Ikkilanib yurganlar safga turdi."],
			["Bayroqni olaman, hukmdorlikni xalq bersin", {"otliq": maxi(30, n / 16), "mun": {"termiz": 30, "buxoro": 20, "hisor": 10}}, "Sayyid jilmaydi: «Shunday deganlar uzoqqa boradi.»"],
			["Bu yuk menga erta", {"mun": {"termiz": 5}}, "Sayyid nog'orani yelkasiga oldi: «Men kutaman. Vaqt kutmaydi.»"]]}
		"quda": return {"nom": "Husayn pul so'rayapti", "kal": "savdogar0", "m": "Ittifoqchingiz Amir Husaynning odami keldi. Husayn beklaringizga og'ir soliq solgan.\n\n«Do'stlik do'stlik bilan, hisob hisob bilan», deydi u. Beklaringiz esa sizga qarab turibdi.", "t": [
			["Beklarim o'rniga o'zim to'layman", {"oltin": -mini(int(s.oltin * 0.4), b * 3 + 60), "husayn": 15, "otliq": 20}, "Beklar buni unutmaydi. Husayn ham mamnun."],
			["Yarmini beraman, qolgani o'ljadan", {"oltin": -mini(int(s.oltin * 0.2), b + 40), "husayn": -5}, "Husayn qovog'ini soldi, lekin indamadi."],
			["Beklarimdan bir tanga ham olmaydi", {"husayn": -35, "otliq": 40}, "Qo'shin sizni olqishladi. Balxda esa sizga ishonch kamaydi."]]}
		"saroymulk": return {"nom": "Saroymulk xonim", "kal": "ayol0", "m": "Husayn saroyida Chingizxon avlodidan bo'lgan Saroymulk xonim qoldi. U uylanish taklifingizga o'zi javob bermoqchi.\n\n«Mening nasabim senga ko'ragon, ya'ni xon kuyovi degan nom beradi. Evaziga saroyda so'zim o'tadigan bo'lsin.»",
			"asl": "Tarixda Temur 1370-yilda Saroymulk xonimga uylangan va ko'ragon unvonini olgan. Xonim davlat ishlarida katta hurmatga ega bo'lgan.", "t": [
			["Shartingizga roziman, to'y bo'lsin", {"oltin": -b * 3, "otliq": 250, "mun": {"mogul": 35, "oqorda": 20, "duglat": 20, "oltin": 10}}, "Endi siz Amir Temur Ko'ragonsiz. Dasht xonlari sizga boshqacha qaray boshladi."],
			["Siz erkinsiz, xohlagan yurtingizga boring", {"mun": {"mogul": 15, "badaxshon": 15, "xuttalon": 20}}, "Xonim minnatdor bo'lib jo'nadi. Bu olijanoblik haqida gap tarqaldi."]]}
		"yakkama": return {"nom": "Xorazmdan yakkama-yakka chaqiriq", "kal": "savdogar0", "m": "So'fiylar sulolasidan maktub: «Nega shuncha odam qirilsin? Ikkimiz maydonga chiqaylik. Yengilgan ketsin.»\n\nBeklar yo'l qo'ymoqchi emas, askarlar esa jim kutyapti.",
			"asl": "Tarixda Yusuf So'fi Temurni shunday yakkama-yakkaga chaqirgan. Urganch uch oylik qamaldan so'ng olingan.", "t": [
			["Zirhimni keltiring. Boraman", {"kuch": {"urganch": 0.6}, "otliq": 60}, "Handaq bo'yida uzoq kutdingiz. U chiqmadi. Devor ustidagilar buni ko'rdi va ko'pi qurol tashlab ketdi.", 0.75, {"foiz": 8, "dam": 12}, "Handaq yonida pistirma bor ekan. Soqchilaringiz sizni zo'rg'a olib chiqdi."],
			["Maktubini askarlar oldida o'qib beraman", {"otliq": 40, "mun": {"xorazm": -15}}, "Lashkar kulgidan ko'tarildi. Ruh baland."],
			["Yakkama-yakkaning o'rniga sulh taklif qilaman", {"oltin": -b, "mun": {"xorazm": 45}}, "So'fiylar o'ylanib qoldi. Chegara tinchlandi."]]}
		"toxtamish": return {"nom": "Panoh so'ragan shahzoda", "kal": "savdogar0", "m": "Oq O'rdadan qochgan shahzoda To'xtamish otidan yiqilguday bo'lib yetib keldi.\n\n«Otamni o'ldirishdi. Menga qo'shin ber, taxtni olsam, umrbod senga qarzdorman.»",
			"asl": "Tarixda Temur To'xtamishga bir necha marta panoh va qo'shin bergan. Keyin u Temurning eng xavfli raqibiga aylangan.", "t": [
			["Qo'shin va oltin beraman", {"foiz": 12, "oltin": -b * 2, "kuch": {"signoq": 0.6, "savron": 0.6}, "mun": {"oqorda": -25}}, "To'xtamish dashtga yo'l oldi. Orqasidan qarab turgan Amir Joku: «Bo'ri bolasi bo'ri bo'ladi», dedi."],
			["Panoh beraman, qo'shin bermayman", {"oltin": -b, "otliq": 50, "mun": {"oqorda": -10}}, "Shahzoda saroyda qoldi. Unga ergashgan bir hovuch dashtliklar safingizga qo'shildi."],
			["Uni egasiga qaytaraman", {"oltin": b * 2, "mun": {"oqorda": 45, "mogul": -10}}, "Oq O'rda xoni sovg'a yubordi. Lekin mehmonni topshirgan degan gap ham qoldi."]]}
		"toxtamish2": return {"nom": "To'xtamish xon bo'ldi", "kal": "savdogar0", "m": "Siz bergan qo'shin bilan To'xtamish taxtga chiqdi. Endi uning elchisi egardan tushmay gapiryapti:\n\n«Xon hazratlari Xorazm va Ozarbayjon ota mulki ekanini eslatadi.»",
			"asl": "Tarixda To'xtamish bilan urush o'n yildan ortiq cho'zilgan.", "t": [
			["Elchi otidan tushsin, keyin gaplashamiz", {"mun": {"oqorda": -35, "oltin": -25}, "otliq": 200}, "Elchi rangi oqarib tushdi. Dashtda urush hidi bor, qo'shin tayyorlanyapti."],
			["Yaxshiligimni eslatib, sovg'a yuboraman", {"oltin": -b * 2, "mun": {"oqorda": 35, "oltin": 20}}, "Sovg'a ish berdi. Lekin qancha vaqtga, buni hech kim bilmaydi."],
			["Dashtdagi beklarini o'z tomonimga og'diraman", {"oltin": -b * 3, "kuch": {"signoq": 0.5, "savron": 0.5, "yassi": 0.6}}, "Bir necha bek kechasi ko'chini ortib ketdi. Xon buni kech bildi.", 0.65, {"oltin": -b * 3, "mun": {"oqorda": -45}}, "Josus qo'lga tushdi. Oltin ham, sir ham ketdi."]]}
		"hofiz": return {"nom": "Shoir Hofiz huzuringizda", "kal": "yolovchi0", "m": "Kambag'al kiyingan shoirni keltirishdi. She'rida yorning bitta xoli uchun Samarqand bilan Buxoroni bag'ishlab yuborgan ekan.\n\n«Men qilich bilan olgan shaharlarni sen bir xolga berasanmi?»\n\n«Amirim, mana shu saxiyligim meni shu holga soldi-da.»",
			"asl": "Bu rivoyat: olimlar uchrashuv bo'lganiga shubha qiladi.", "t": [
			["Kulib yuboraman va in'om beraman", {"oltin": -b, "mun": {"muzaffar": 40, "jaloiriy": 15}}, "Bu gap Sherozdan Bag'dodgacha yetib bordi. Forslar sizni nozikta'b hukmdor deydi."],
			["Saroyimga taklif qilaman", {"oltin": -b * 2, "mun": {"muzaffar": 25, "dehli": 10, "misr": 10}}, "Shoir Sherozini tashlab ketolmadi, lekin sizga bir g'azal qoldirdi."],
			["She'r uchun javob bersin", {"mun": {"muzaffar": -30}}, "Shoir jim chiqib ketdi. Bozor ham jim."]]}
		"xaldun": return {"nom": "Olim Ibn Xaldun", "kal": "yolovchi0", "m": "Dimashqda davlatlar nega ko'tarilib, nega qulashini yozgan olim qolgan ekan.\n\n«Davlatni birdamlik quradi, hashamat yemiradi. Siznikini nima ushlab turibdi, amirim?»",
			"asl": "Tarixda Ibn Xaldun 1401-yilda Dimashqda Temur bilan bir oydan ko'proq suhbatlashgan va unga Mag'rib haqida yozib bergan.", "t": [
			["Lashkarimning sadoqati", {"otliq": maxi(200, n / 20)}, "«To'g'ri javob», dedi olim. Suhbat lashkarga yetdi va botirlar qaddini rostladi."],
			["Mag'rib yo'llarini yozib bering", {"kuch": {"qohira": 0.8, "iskandariya": 0.75}, "mun": {"misr": -10}}, "O'n ikki sahifalik daftar tayyor bo'ldi: yo'llar, quduqlar va qal'alarning zaif joylari."],
			["Shahar ahliga omonlik xatini siz yozing", {"oltin": -b, "mun": {"misr": 40, "arab": 25}}, "Xat masjid eshigiga osildi. Shom shaharlarida qo'rquv o'rnini umid oldi."]]}
		"fil": return {"nom": "Dehli fillari", "kal": "savdogar0", "m": "Hinddan qaytgan savdogar askarlarga dahshatli gaplarni aytyapti: «Zirhli fillari bor, tishiga qilich bog'langan. Ot ularning hididan qochadi.»\n\nLashkarda shivir-shivir ko'paydi.",
			"asl": "Tarixda Temur 1398-yilda Dehli fillariga qarshi handaq qazdirgan. Tuyalar ustida o't yoqilgani haqida ham hikoya qilinadi.", "t": [
			["Tuyalarga xashak ortib, o't yoqamiz", {"oltin": -b * 2, "kuch": {"dehli": 0.65}}, "Sinovda fillar orqaga burilib, o'z safini bosib ketdi. Bu xabar Dehliga ham yetdi."],
			["Handaq qazib, temir tikan sochamiz", {"oltin": -b, "kuch": {"dehli": 0.8}}, "Askar endi qo'rqmayapti: fil ham handaqdan o'tolmaydi."],
			["Savdogar vahima qilmasin, haydang", {}, "Savdogar ketdi, shivir-shivir qoldi."]]}
		"klavixo": return {"nom": "Kastiliya elchilari", "kal": "savdogar0", "m": "Dunyoning narigi chetidan, Kastiliya qirolidan elchilar keldi. Ular Samarqand bozoriga qarab, og'zi ochilib qolgan.\n\n«Qirolimiz sizning do'stligingizni so'raydi.»",
			"asl": "Tarixda Klavixo boshchiligidagi elchilar 1404-yilda Samarqandga kelgan va ko'rganlarini kitob qilib yozgan.", "t": [
			["Bog'da katta ziyofat beraman", {"oltin": -b * 2, "mun": {"vizantiya": 35, "genuya": 35, "trabzon": 25, "ritsar": 15}}, "Elchi hammasini daftariga yozib oldi. G'arb dengizi shaharlarida endi sizni bilishadi."],
			["Savdo yo'li haqida gaplashamiz", {"oltin": b * 3, "mun": {"genuya": 25}}, "Genuya savdogarlari oldindan boj to'lashga rozi bo'ldi."],
			["Sovg'alarini olib, tez jo'natinglar", {"oltin": b, "mun": {"genuya": -10, "vizantiya": -5}}, "Elchilar ta'zim qilib ketdi, lekin xafa bo'lib ketdi."]]}
		"memor": return {"nom": "Ustalar yig'ildi", "kal": "yolovchi0", "m": "Turli yurtlardan kelgan me'morlar Samarqand tarhini yerga yoydi.\n\n«Xazinangiz to'la, amirim. Oltin yerda yotsa, chiriydi. Devorga aylansa, ming yil gapiradi. Nima quramiz?»", "t": [
			["Katta masjid va madrasa", {"oltin": -int(s.oltin * 0.35), "mun": {"buxoro": 20, "termiz": 20, "misr": 15, "kart": 10, "muzaffar": 10}}, "Moviy gumbaz bir kunlik yo'ldan ko'rinadi. Olimlar kela boshladi."],
			["Karvonsaroy va yopiq bozor", {"oltin": -int(s.oltin * 0.25), "ahd": {"tur": "kut", "kun": 10, "m": "Bozor qurilishi bitishini kutish", "yutuq": {"oltin": int(s.oltin * 0.55)}}}, "Poydevor quyildi. O'n kunda bitsa, savdogarlar ijarani oldindan to'laydi."],
			["Devorlarni mustahkamlang, askarga kazarma", {"oltin": -int(s.oltin * 0.3), "otliq": maxi(150, int(s.oltin * 0.02))}, "Yangi kazarmalar bir haftada to'ldi."]]}
		"rum": return {"nom": "Rum sultonining maktubi", "kal": "savdogar0", "m": "Usmonli sultonidan xat keldi. Unda ismingiz mayda harflar bilan, sultonniki oltin bilan yozilgan.\n\n«G'arbda men yengganlarni eshitgansan. Chegaramga yaqin kelma.»",
			"asl": "Tarixda Temur va Boyazid bir-biriga qattiq so'zli maktublar yozgan. Ular 1402-yilda Anqara yonida to'qnashgan.", "t": [
			["Xuddi shunday javob yozaman", {"mun": {"usmonli": -45, "vizantiya": 25, "qaramon": 25, "germiyon": 20}, "otliq": 300}, "Anado'li beylari maktubingizni o'qib quvondi. Urush yaqinlashdi."],
			["Ikki katta davlat urushsa, uchinchisi yutadi", {"mun": {"usmonli": 40}}, "Sulton kutilmagan sipolikdan o'ylanib qoldi."],
			["Javobsiz qoldiraman, chegaraga qo'shin qo'yaman", {"oltin": -b, "kuch": {"sivas": 0.85, "anqara": 0.9}}, "Sukut ba'zan baland eshitiladi. Chegara qal'alaridan qochoqlar kelyapti."]]}
		"qish": return {"nom": "Sirdaryo muzladi", "kal": "yolovchi0", "m": "O'trorda qattiq qish. Daryo shunday muzlaganki, ustidan arava o'tyapti. Oldinda Xitoy, minglab chaqirim qor.\n\nTabib bosh chayqaydi, sarkardalar buyruq kutyapti.",
			"asl": "Tarixda Temur 1405-yil qishida Xitoyga yurish boshida, aynan O'trorda vafot etgan. Bu yerda esa hammasi sizning qo'lingizda.", "t": [
			["Muz ustidan o'tib, kutilmaganda boramiz", {"foiz": 10, "kuch": {"qumul": 0.6, "turfon": 0.6, "dunxuan": 0.65, "beshbaliq": 0.6}}, "Sovuq ko'p odamni oldi. Lekin sharqda hech kim sizni qishda kutmagan edi."],
			["Bahorgacha shu yerda dam olamiz", {"oltin": -b, "dam": 72, "otliq": 200}, "Uch kun gulxan atrofida reja tuzildi. Otlar semirdi, odamlar yig'ildi."],
			["Urug'lik va mol olib boramiz, yo'lda dehqonchilik qilamiz", {"oltin": -b * 3, "kuch": {"qumul": 0.8, "turfon": 0.8}, "mun": {"oyrot": 20, "duglat": 20}}, "Sekin, lekin ishonchli yo'l. Dashtliklar sizni bosqinchi emas, qo'shni deb ko'ryapti."]]}
		"nola": return {"nom": "%s ahlining arzi" % _nom(o.joy), "kal": "yolovchi0", "m": "Oqsoqollar darvoza oldida kutib turibdi.\n\n«Urushda bog'lar kesildi, ariqlar ko'mildi. Boj yig'uvchi esa kutmaydi. Kuniga %d oltin. Bir oz muhlat bering.»" % H.shahar_boji(o.joy), "t": [
			["Uch kunlik bojni kechaman", {"oltin": -mini(maxi(30, s.oltin), H.shahar_boji(o.joy) * 3), "otliq": 70}, "Oqsoqollar duo qildi. Ertasiga o'g'illari askarlikka keldi."],
			["Ariqlarni askarlarim tozalab beradi", {"dam": 20, "otliq": 25}, "Bir kun ketmon urgan otliqlarni shahar hali ko'p eslaydi."],
			["Boj hammaga barobar", {"oltin": H.shahar_boji(o.joy)}, "Boj to'landi.", 0.6, {"foiz": 4, "oltin": -H.shahar_boji(o.joy)}, "Kechasi omborga o't tushdi, bir to'da askar isyonchilarga qo'shilib ketdi."]]}
		"karvonboshi": return {"nom": "Karvonboshining iltimosi", "kal": "savdogar0", "m": "«Uchinchi karvonim talandi. Yo'l yopilsa, bozor ham yopiladi. Qaroqchilarni bir ta'zirini bering, xizmatingiz haqini olasiz.»", "t": [
			["Qaroqchilarni o'zim quvaman", {"ahd": {"tur": "yeng", "kun": 6, "m": "6 kun ichida bitta qaroqchi to'dasini yengish", "yutuq": {"oltin": 90 + b, "mun": {"buxoro": 15}}, "jazo": {"mun": {"buxoro": -10}}}}, "Karvonboshi oltinni oldindan sanab, muhrlab qo'ydi. Qaroqchilarni yo'llardan qidiring."],
			["Karvonga soqchi beraman, haqini to'laysan", {"oltin": 50 + int(b / 2.0), "foiz": 3}, "Soqchilar karvon bilan ketdi, bir nechtasi o'sha yerlarda qolib ketdi."],
			["O'zingiz ehtiyot bo'ling", {"mun": {"buxoro": -5}}, "Karvonboshi boshqa homiy izlab ketdi."]]}
		"qahat": return {"nom": "%sda ocharchilik" % _nom(o.joy), "kal": "ayol0", "m": "Qish qattiq keldi. Bola ko'targan ayol omboringiz eshigiga qarab turibdi.\n\n«Bug'doy bor, bilamiz. Bahorgacha qarzga bering.»", "t": [
			["Omborni oching, qarz ham kerakmas", {"oltin": -mini(int(s.oltin * 0.3), b * 2), "otliq": 60, "mun": {"kart": 8, "buxoro": 8}}, "Odamlar omon chiqdi. Bahorda ular boshqacha odam bo'lib keldi: askar bo'lib."],
			["Yarim narxga sotamiz", {"oltin": b, "mun": {"buxoro": -4}}, "Kim to'lay olsa, oldi. Qolganlari qo'shni shaharga ketdi."],
			["Avval lashkar to'ysin", {"otliq": 20, "mun": {"buxoro": -12, "termiz": -8}}, "Lashkar to'q. Ko'chada esa sizga ta'zim qilmay qo'yishdi."]]}
		"sulhchi": return {"nom": "Hakamlik so'rayaptilar", "kal": "savdogar0", "m": "%s qo'shini %s ustiga ketyapti. %s odami oldingizga yetib keldi.\n\n«Bir og'iz so'zingiz ikki yurtni qondan qutqaradi. Yoki aksincha.»" % [_dnom(d.hujum), _nom(d.ga), _dnom(d.himoya)], "t": [
			["Qo'shinni to'xtataman, ikkalasi ham qaytsin", {"qaytar": d.dan, "mun": {d.himoya: 30, d.hujum: -5}}, "So'zingiz yetdi, qo'shin qaytdi. Endi sizni hakam deb bilishadi.", clampf(0.3 + n / float(maxi(200, H.davlat_kuchi(d.hujum))), 0.2, 0.9), {"mun": {d.hujum: -20}}, "Ular kulib qo'ydi: «Avval kuchini yig'sin, keyin hakam bo'lsin.»"],
			["Hujum qilayotganga yordam beraman", {"mun": {d.hujum: 35, d.himoya: -40}, "kuch": {d.ga: 0.8}}, "%s endi sizga qarzdor, %s esa buni unutmaydi." % [_dnom(d.hujum), _dnom(d.himoya)]],
			["Aralashmayman", {"mun": {d.himoya: -8}}, "Elchi bosh egib ketdi."]]}
		"talon": return {"nom": "Talangan karvondan omon qolgan", "kal": "savdogar0", "m": "Chang bosgan savdogar otidan yiqilib tushdi.\n\n«%sdan %sga %s olib ketayotgan edik. Yo'lda hammasini tortib olishdi. Sheriklarim o'sha yerda qoldi, amirim.»" % [_nom(d.dan), _nom(d.ga), _mol(d.m)], "t": [
			["Talonchilarni topib, jazolayman", {"ahd": {"tur": "yeng", "kun": 6, "m": "6 kun ichida bitta qaroqchi to'dasini yengish", "yutuq": {"oltin": 60 + b, "mun": {H.egasi(d.ga): 12}, "ombor": {d.ga: [d.m, 1.0]}}, "jazo": {"mun": {H.egasi(d.ga): -8}}}}, "Savdogar talonchilar ketgan tomonni ko'rsatdi. Mol topilsa, bir qismi sizniki."],
			["Zararini o'z hazinamdan qoplayman", {"oltin": -b, "mun": {H.egasi(d.dan): 15, H.egasi(d.ga): 10}}, "Bu gap karvondan karvonga o'tdi. Savdogarlar sizning yo'lingizni tanlay boshladi."],
			["Yo'lga chiqqan odam xavfini ham biladi", {"ombor": {d.ga: [d.m, -0.5]}}, "Savdogar indamay ketdi. %s bozorida narx yana ko'tarildi." % _nom(d.ga)]]}
		"hosil": return {"nom": "%sda hosil bayrami" % _nom(o.joy), "kal": "yolovchi0", "m": "Xirmonlar tog'dek uyildi. Dehqonlar birinchi yopilgan nonni sizga uzatdi.\n\n«Bu yil yer saxiy bo'ldi, amirim. Ortiqcha donni nima qilaylik?»", "t": [
			["Omborga yig'ing, qishda kerak bo'ladi", {"oltin": -int(b / 2.0), "ombor": {o.joy: ["don", 2.0]}, "otliq": 25}, "Omborlar to'ldi, shahar qishga xotirjam kirdi. Bozorda don arzonladi."],
			["Karvon bilan soting", {"oltin": b * 2, "ombor": {o.joy: ["don", -0.6]}}, "Don karvonlarga ortildi. Xazina to'ldi, lekin nonvoylar qovog'ini soldi."],
			["Bugun hamma to'ysin, katta sayil bo'lsin!", {"oltin": -b, "otliq": 60, "dam": 6}, "Kurash, ko'pkari, tonggacha nog'ora. Yigitlar sayildan to'g'ri safingizga keldi."]]}
		"suv": return {"nom": "Suv talashgan ikki qishloq", "kal": "yolovchi0", "m": "%s yaqinidagi ikki qishloq oqsoqoli baravar gapiryapti. Yozda ariq suvi kamaygan, yuqoridagi qishloq suvni bo'g'ib qo'ygan.\n\n«Dalamiz quriyapti!» — «Avval bizniki sug'oriladi!»" % _nom(o.joy), "t": [
			["Mirob qo'yaman: suv soatlab bo'linadi", {"otliq": 20, "mun": {"buxoro": 5}}, "Mirob kosa bilan vaqt o'lchab, navbatni taqsimladi. Ikki qishloq bir-biriga yana qiz berib, qiz oladigan bo'ldi."],
			["Yangi ariq qazdiraman", {"oltin": -b, "dam": 12, "ahd": {"tur": "kut", "kun": 8, "m": "Yangi ariq bitishini kutish", "yutuq": {"oltin": b * 2, "otliq": 50, "ombor": {o.joy: ["don", 1.5]}}}}, "Ming ketmon bir vaqtda ko'tarildi. Suv kelsa, bo'z yer ham dalaga aylanadi."],
			["Qaysi biri ko'p boj to'lasa, suv o'shaniki", {"oltin": b, "foiz": 2, "ombor": {o.joy: ["don", -0.8]}}, "Pul tushdi. Pastdagi qishloqda esa bir necha xonadon ko'chini aravaga ortdi."]]}
		"ibodat": return {"nom": "Ibodatxona kaliti", "kal": "yolovchi0", "m": "%s ahlining ko'pi %s dinida. Ibodatxona posboni katta temir kalitni ikki qo'llab uzatdi.\n\n«Shahar sizniki bo'ldi, amirim. Eshigimiz ochiq qoladimi?»" % [_nom(o.joy), {"nasroniy": "nasroniy", "budda": "budda", "tangri": "Ko'k Tangri"}.get(Din.din(o.joy), "o'z")], "t": [
			["Kalit o'zingizda qolsin. Har kim o'z ibodatini qilsin", {"otliq": 60, "mun": {Olam.J.joy[o.joy].davlat: 20}}, "Posbon kalitni bag'riga bosdi. Kechqurun shaharda odatdagidek ibodat vaqti bo'ldi."],
			["Urushda buzilgan joylarini ham tuzatib beraman", {"oltin": -b, "otliq": 120, "mun": {Olam.J.joy[o.joy].davlat: 35, "genuya": 5}}, "Ustalar tomni yopdi. Shahar endi sizni bosqinchi emas, ega deb gapiryapti."],
			["Ochiq qoladi, lekin alohida boj to'laydi", {"oltin": b, "mun": {Olam.J.joy[o.joy].davlat: -10}}, "Boj to'landi, eshik ochiq. Lekin salom sovuqroq bo'lib qoldi."]]}
		"yorliq": return {"nom": "Ipak yo'li yorlig'i", "kal": "savdogar0", "m": "Turli yurt savdogarlari bitta gilamga o'tirdi: biri ipak, biri ziravor, biri mo'yna olib yuradi.\n\n«Katta bekatlar endi sizniki, amirim. Bir yorliq bering: kimda u bo'lsa, yo'lda hech kim tegmasin. Rabotlar qursangiz, karvon tunda ham xavfsiz bo'ladi.»",
			"asl": "Tarixda Temur 1402-yilda Fransiya qiroli Karl VI ga maktub yozib, savdogarlar ikki yurt orasida erkin yurishini so'ragan.", "t": [
			["Yorliq beraman, yo'l bo'yiga rabot va soqchi qo'yaman", {"oltin": -b * 2, "mun": {"genuya": 20, "misr": 10, "min": 10}, "ahd": {"tur": "kut", "kun": 12, "m": "Rabotlar bitishi: karvonlar endi kamroq talanadi", "yutuq": {"oltin": b * 4}}}, "Muhringiz bosilgan yorliq karvonlar bilan har tomonga ketdi. Yo'llar tinchlana boshladi."],
			["Yorliq sotiladi: qimmat, lekin ishonchli", {"oltin": b * 2, "mun": {"genuya": -5}}, "Boylar sotib oldi, kichik savdogarlar esa eski xavfli yo'lida qoldi."],
			["Har kim o'z karvonini o'zi qo'riqlasin", {}, "Savdogarlar gilamini yig'ishtirdi. Yo'l hali ham kuchlinikida."]]}
		"uzoq": return {"nom": "Yorliq bilan kelgan mehmonlar", "kal": "savdogar0", "m": "Bir yillik yo'ldan karvon keldi. Karvonboshi charm g'ilofdan yorlig'ingizni chiqarib o'pdi.\n\n«Shu qog'oz bizni uch marta o'limdan olib qoldi. Endi sizga nima foydamiz tegsin?»", "t": [
			["Uzoq yurtlar haqida hammasini so'zlab bering", {"oltin": int(b / 2.0), "mun": {"min": 12, "genuya": 12, "misr": 8}}, "Tong otguncha gaplashdingiz. Xattot qaysi shaharda nima qimmatligini yozib oldi."],
			["Otlaringizni sotib olaman", {"oltin": -b, "otliq": 140}, "Uzoqdan kelgan baland otlar yangi otryadga berildi."],
			["Shu yerda do'kon ochib qoling", {"oltin": b, "ombor": {o.joy: ["ipak", 1.5]}}, "Bozorda yangi qator paydo bo'ldi, ipak hamyonbop bo'lib qoldi."]]}
		"vabo": return {"nom": "Karvon bilan kelgan kasallik", "kal": "olim0", "m": "Tabib og'zini ro'mol bilan yopib keldi.\n\n«%sga kecha %s olib kelgan karvonda uch kishi isitmalab yotibdi. Balki charchoqdir. Balki yomonrog'i. Kutsak, kech bo'lishi mumkin.»" % [_nom(o.joy), _mol(d.get("m", "ipak"))],
			"asl": "Tarixda 1340-yillardagi katta vabo savdo yo'llari bo'ylab tarqalgan.", "t": [
			["Karvonsaroyni yoping, hech kim kirib-chiqmasin", {"oltin": -b, "dam": 24, "ombor": {o.joy: [d.get("m", "ipak"), -0.8]}}, "Uch kun hech kim chiqmadi. Kasallik ham chiqmadi. Bozor bir oz qimmatladi, xolos."],
			["Tabiblar qarasin, bozor ishlayversin", {"oltin": -int(b / 2.0)}, "Isitma tushdi. Rostdan ham charchoq ekan.", 0.55, {"oltin": -b, "foiz": 9}, "Bir haftada kasallik qo'shin qarorgohigacha yetdi. Kechikib yopilgan eshik kam odamni saqladi."],
			["Karvonni shahardan chiqaring", {"mun": {"genuya": -6}, "otliq": -3}, "Karvon dasht tomonga ketdi. Bir necha askaringiz ularga suv eltib berdi va qaytmadi."]]}
		_: return {"nom": "Keksa ona", "kal": "ayol0", "m": "Qariya otingiz jilovidan ushladi.\n\n«Uch o'g'lim sizning lashkaringizda. Ikkitasi qaytmadi. Kenjasini menga qaytaring, amirim.»", "t": [
			["O'g'lingiz uyiga qaytadi", {"otliq": -1, "oltin": -20}, "Yigit onasini otiga mindirib ketdi. Lashkar buni ko'rib turdi va jim bosh egdi."],
			["Uni soqchilikka, uyga yaqin joyga qo'yaman", {}, "Ona rozi bo'ldi. Kechqurun gulxan yonida bir kosa qatiq paydo bo'ldi."],
			["Urush hammadan so'raydi", {"otliq": 3}, "Ona indamay ketdi. Uch yigit esa «onam uchun ham» deb safga qo'shildi."]]}

# ---------- Tanlov va oqibat ----------
static func qurbmi(x: Dictionary) -> bool: return int(x.get("oltin", 0)) >= 0 or H.s.oltin >= -int(x.oltin)

static func tanla(o: Dictionary, i: int) -> String: # natija matni
	var t := tarif(o)
	var x: Array = t.t[i]
	if not qurbmi(x[1]): return ""
	var yaxshi: bool = x.size() < 4 or randf() < x[3]
	var tasir: Dictionary = x[1] if yaxshi else x[4]
	var m: String = x[2] if yaxshi else x[5]
	H.s.qissa.ochiq.erase(o)
	H.s.qissa.bolgan[o.k] = [H.s.kun, i]
	yoz("%s. %s" % [t.nom, m])
	var iz := izoh(tasir)
	_ber(tasir, t.nom)
	H.saqla()
	return m + ("\n\n" + iz if iz else "")

static func _ber(x: Dictionary, nom: String) -> void:
	var s := H.s
	s.oltin = maxi(0, int(s.oltin) + int(x.get("oltin", 0)))
	s.otliq = maxi(3, int(s.otliq) + int(x.get("otliq", 0)) - int(s.otliq * float(x.get("foiz", 0)) / 100.0))
	s.husayn = clampi(int(s.husayn) + int(x.get("husayn", 0)), 0, 100)
	for d: String in x.get("mun", {}): H.munosabat_ozgar(d, int(x.mun[d]))
	for k: String in x.get("kuch", {}): if not H.meniki(k) and not H.JOY.has(k): s.kuch[k] = maxi(8, int(H.garnizon(k) * float(x.kuch[k])))
	if x.has("qaytar"):
		for y: Dictionary in s.yurish.duplicate():
			if y.dan != x.qaytar: continue
			s.yurish.erase(y)
			s.kuch[y.dan] = int(s.kuch.get(y.dan, 0)) + int(y.n)
	for k: String in x.get("ombor", {}): H.karvon().ombor(k, x.ombor[k][0], float(x.ombor[k][1]))
	if x.has("ahd"): s.qissa.ahd.append(x.ahd.merged({"nom": nom, "tugar": s.kun + int(x.ahd.kun)}))
	if x.has("dam"): H.soat_ot(float(x.dam))

static func izoh(x: Dictionary) -> String: # ta'sirni o'yinchiga aytadi
	var l := PackedStringArray()
	if int(x.get("oltin", 0)): l.append("%+d oltin" % x.oltin)
	if int(x.get("otliq", 0)): l.append("%+d otliq" % x.otliq)
	if x.has("foiz"): l.append("askarning %d foizi ketadi" % x.foiz)
	if int(x.get("husayn", 0)): l.append("Husayn ishonchi %+d" % x.husayn)
	for d: String in x.get("mun", {}): l.append("%s %+d" % [_dnom(d), x.mun[d]])
	for k: String in x.get("kuch", {}): l.append("%s garnizoni %s" % [_nom(k), "kamayadi" if x.kuch[k] < 1.0 else "ko'payadi"])
	for k: String in x.get("ombor", {}): l.append("%s bozorida %s %s" % [_nom(k), _mol(x.ombor[k][0]), "arzonlaydi" if x.ombor[k][1] > 0 else "qimmatlaydi"])
	if x.has("dam"): l.append("%d soat o'tadi" % x.dam)
	if x.has("ahd"): l.append("va'da: " + x.ahd.m)
	return ",  ".join(l)

static func _ahd_kor(a: Dictionary, bajarildi := false) -> void:
	var z: Dictionary = H.s.qissa
	var ot: bool = H.s.kun >= int(a.tugar)
	if a.tur == "ol": bajarildi = H.meniki(a.joy)
	elif a.tur == "kut": bajarildi = ot
	if not bajarildi and not ot: return
	z.ahd.erase(a)
	var m := "%s: %s" % [a.nom, "va'dangiz bajarildi." if bajarildi else "va'dangiz bajarilmadi."]
	var x: Dictionary = a.get("yutuq" if bajarildi else "jazo", {})
	var iz := izoh(x)
	_ber(x, a.nom)
	yoz(m)
	H.xabar(m + (" " + iz if iz else ""))

static func jang(joy: String, davlat: String, galaba: bool) -> void: # jang natijasi va'dalarga ta'sir qiladi
	if galaba and (joy == "qaroqchi" or davlat == "qaroqchi"):
		for a: Dictionary in H.s.qissa.ahd.duplicate(): if a.tur == "yeng": _ahd_kor(a, true)
	for a: Dictionary in H.s.qissa.ahd.duplicate(): if a.tur == "ol": _ahd_kor(a)

static func yoz(m: String) -> void: # solnoma
	H.s.qissa.solnoma.push_front([H.s.kun, m])
	H.s.qissa.solnoma.resize(mini(H.s.qissa.solnoma.size(), 60))

static func joyda(k: String) -> Dictionary: # shu joydagi ochiq voqea
	for o: Dictionary in H.s.qissa.ochiq: if o.joy == k: return o
	return {}
