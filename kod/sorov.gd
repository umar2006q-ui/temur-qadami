extends RefCounted
# Saroydan ruxsat so'rovlari: Temur yurishda yurganida vazirlar chopar yuboradi. Ruxsat bersa bajariladi, rad etsa yo'q.
# H.s.sorov: [{tur, kun, kor: oynasi ko'rsatilgan, ...}]. Oynasi: kod/dunyo.gd (yo'lda) va kod/davlat.gd (ro'yxat)
const H = preload("res://kod/holat.gd")
const Shaxs = preload("res://kod/shaxs.gd")
const Olam = preload("res://kod/olam.gd")
const MUHLAT := 3 # shuncha kun javob kutiladi
const ENG := 5

static func _nom(k: String) -> String: return Olam.J.joy[k].nom

static func himoya(k: String, n: int, d: String) -> void: # shahringizga yov yurdi
	H.s.sorov.push_front({"tur": "himoya", "joy": k, "n": n, "davlat": d, "kun": H.s.kun, "kor": false})

static func bormi(x: Dictionary) -> bool: # so'ralgan ish hali ma'noga egami
	match x.tur:
		"himoya": return H.meniki(x.joy) and H.s.yurish.any(func(y): return y.ga == x.joy and y.davlat == x.davlat) and not H.s.buyruq.any(func(b): return b.ga == x.joy)
		"yurish": return not H.bandmi(int(x.kim)) and int(x.kim) in H.sarkarda_lar() and not H.meniki(x.joy) and H.tuman(int(x.kim)) >= 20
		"bino", "tamir", "yengillik": return H.meniki(x.joy)
		"nikoh": return H.davlat_shaharlari(x.davlat) > 0 and H.munosabat(x.davlat) > -30
	return true

static func kun_otdi() -> void:
	for x: Dictionary in H.s.sorov.duplicate():
		if not bormi(x): H.s.sorov.erase(x)
		elif x.tur == "himoya" and H.s.kun > int(x.kun): # bir kun javob bo'lmadi: eng kuchli bo'sh sarkarda o'zi yo'lga chiqadi
			H._yordam(x.joy, int(x.n))
			H.s.sorov.erase(x)
		elif H.s.kun >= int(x.kun) + MUHLAT:
			if x.tur == "yengillik": _norozi(x.joy)
			H.s.sorov.erase(x)
	if H.shaharlar() and H.s.sorov.size() < ENG and randf() < 0.6: _yangi()

static func _yangi() -> void:
	var meni: Array = H.s.egalik.keys().filter(H.meniki)
	var k: String = meni.pick_random()
	var l: Array = []
	var b: String = Shaxs.BINO.keys().pick_random()
	if Shaxs.bino(k, b) < 3 and H.s.oltin > Shaxs.bino_narxi(k, b) * 1.5: l.append({"tur": "bino", "joy": k, "bino": b})
	for q: String in meni: if int(H.s.talafot.get(q, 0)) > 300:
		l.append({"tur": "tamir", "joy": q})
		break
	if k != "kesh" and H.s.soliq: l.append({"tur": "yengillik", "joy": k})
	var n := clampi(int(H.jami() * 0.06), 20, 600)
	if H.jami() + n <= H.sigim(): l.append({"tur": "askar", "n": n, "oltin": int(n * Shaxs.narx("otliq") * 0.65)})
	var bosh: Array = H.sarkarda_lar().filter(func(i): return not H.bandmi(i) and H.tuman(i) >= 200)
	if bosh:
		var i: int = bosh.pick_random()
		for g: String in H.nishonlar(): if H.dushmanmi(H.egasi(g)) and H.yutish(H.tuman(i), H.garnizon(g), true) > 0.6:
			l.append({"tur": "yurish", "joy": g, "kim": i})
			break
	var d: Array = Olam.J.davlat.keys().filter(func(q): return not q in ["temur", "qaroqchi", "husayn"] and H.munosabat(q) >= -10 and H.munosabat(q) < 55 and not H.s.nikoh.has(q) and H.davlat_shaharlari(q) > 0)
	if d and H.shaharlar() >= 3: l.append({"tur": "nikoh", "davlat": d.pick_random()})
	l = l.filter(func(x): return not H.s.sorov.any(func(y): return y.tur == x.tur))
	if l: H.s.sorov.append(l.pick_random().merged({"kun": H.s.kun, "kor": false}))

static func narxi(x: Dictionary) -> int:
	match x.tur:
		"bino": return Shaxs.bino_narxi(x.joy, x.bino)
		"tamir": return 60 + int(int(H.s.talafot.get(x.joy, 0)) * 0.6)
		"askar": return int(x.oltin)
		"nikoh": return H.sovga_narxi(x.davlat) * 2
		"yurish": return int(H.tuman(int(x.kim)) * H.YUR_NARX)
		"yengillik": return H.shahar_boji(x.joy) * 2
	return 0

static func matn(x: Dictionary) -> Array: # [sarlavha, gapi, rozi tugmasi, rad tugmasi]
	var o := narxi(x)
	match x.tur:
		"himoya": return ["%s hujumga uchradi" % _nom(x.joy), "Amirim, %s qo'shini %s ustiga yurdi: %d kishi, ikki kunda yetadi. Shaharda %d himoyachi bor. Himoyaga kimni yuboramiz?" % [Olam.J.davlat[x.davlat].nom, _nom(x.joy), int(x.n), H.posbon(x.joy)], "", "Garnizonning o'zi yetadi"]
		"bino": return ["Saroydan chopar", "Amirim, %sda yangi ish boshlamoqchimiz: %s. Foydasi: %s. Ruxsat berasizmi?" % [_nom(x.joy), str(Shaxs.BINO[x.bino][0]).to_lower(), Shaxs.BINO[x.bino][1]], "Ruxsat (%d oltin)" % o, "Rad etaman"]
		"tamir": return ["Lashkar vaziridan", "%s garnizoni jangda %d kishi yo'qotgan, o'rni sekin to'lyapti. Xazinadan bersangiz, bugunoq to'ldiramiz." % [_nom(x.joy), int(H.s.talafot.get(x.joy, 0))], "To'ldiringlar (%d oltin)" % o, "O'zi to'lsin"]
		"yengillik": return ["Xalqdan shikoyat", "%s ahli soliqdan qiynalyapti. Ikki kunlik bojdan kechsak, tinchlanadi. Rad etsak, isyon ko'tarishi mumkin." % _nom(x.joy), "Bojdan kechaman (%d oltin)" % o, "Soliq to'lansin"]
		"askar": return ["Lashkar vaziridan", "Xizmatga %d otliq keldi, odatdagidan arzonga olsak bo'ladi. Safga qo'shaylikmi?" % int(x.n), "Qo'shinglar (%d oltin)" % o, "Kerak emas"]
		"nikoh": return ["Tashqi ishlar vaziridan", "%s xonadoni quda bo'lishni taklif qilyapti. To'y va sovg'alar evaziga munosabat ancha yaxshilanadi (+35). Nima deymiz?" % Olam.J.davlat[x.davlat].nom, "Rozimiz (%d oltin)" % o, "Rad javobi bering"]
		"yurish":
			var i := int(x.kim)
			return ["%s ruxsat so'raydi" % H.sarkarda_nomi(i), "«Amirim, %d otlig'im bilan %s ustiga yursam. Qal'ada %d himoyachi, olish ehtimoli %d%%.»" % [H.tuman(i), _nom(x.joy), H.garnizon(x.joy), roundi(H.yutish(H.tuman(i), H.garnizon(x.joy), true) * 100.0)], "Yursin (%d oltin)" % o, "Hozircha kutsin"]
	return ["", "", "", ""]

static func javob(x: Dictionary, rozi: bool) -> String: # bir marta: so'rov ro'yxatdan chiqadi. Natija matnini qaytaradi
	if not x in H.s.sorov: return ""
	var o := narxi(x)
	if rozi and x.tur != "yurish" and H.s.oltin < o: return "Oltin yetmaydi: %d kerak" % o
	var m := "Mayli, amirim, buyrug'ingizcha bo'ladi."
	if rozi: match x.tur:
		"bino":
			var e := Shaxs.qur(x.joy, x.bino)
			if e: return e
			m = "%sda ish boshlandi: %s." % [_nom(x.joy), str(Shaxs.BINO[x.bino][0]).to_lower()]
		"tamir":
			H.s.oltin -= o
			H.s.talafot.erase(x.joy)
			m = "%s garnizoni to'ldi." % _nom(x.joy)
		"yengillik":
			H.s.oltin -= o
			m = "%s ahli sizni duo qilyapti." % _nom(x.joy)
		"askar":
			H.s.oltin -= o
			H.s.otliq += int(x.n)
			m = "%d otliq safga qo'shildi." % int(x.n)
		"nikoh":
			H.s.oltin -= o
			H.s.nikoh[x.davlat] = H.s.kun
			H.munosabat_ozgar(x.davlat, 35)
			H.qissa().yoz("%s xonadoni bilan quda bo'ldingiz." % Olam.J.davlat[x.davlat].nom)
			m = "To'y bo'ldi. %s endi sizga quda." % Olam.J.davlat[x.davlat].nom
		"yurish":
			var e := H.yubor(int(x.kim), x.joy, 0)
			if e: return e
			m = "%s yo'lga chiqdi." % H.sarkarda_nomi(int(x.kim))
	elif x.tur == "yengillik": m = _norozi(x.joy)
	elif x.tur == "nikoh":
		H.munosabat_ozgar(x.davlat, -8)
		m = "%s elchisi xafa bo'lib ketdi." % Olam.J.davlat[x.davlat].nom
	H.s.sorov.erase(x)
	H.saqla()
	return m

static func _norozi(k: String, omad := randf()) -> String: # rad etilgan yoki javobsiz qolgan shikoyat
	if omad > 0.4: return "%s ahli norozi, lekin soliqni to'ladi." % _nom(k)
	var n := int(H.posbon(k) * 0.3)
	H.s.talafot[k] = int(H.s.talafot.get(k, 0)) + n
	H.xabar("%s shahringizda isyon chiqdi: garnizon uni bostirdi, %d kishi yo'qotdi." % [_nom(k), n])
	return "%sda isyon chiqdi! Garnizon bostirdi, lekin %d kishi yo'qotdi." % [_nom(k), n]

static func yordamchilar(x: Dictionary) -> Array: # himoyaga kim borishi mumkin: [sarkarda raqami, safingizdan qo'shiladigan otliq, jami, ehtimol]
	var l: Array = H.sarkarda_lar().filter(func(i): return not H.bandmi(i))
	l.sort_custom(func(a, b): return H.tuman(a) * 10 + H.mahorat(a) > H.tuman(b) * 10 + H.mahorat(b))
	var r := []
	for i: int in l.slice(0, 4):
		var kerak := maxi(100, int(int(x.n) * 1.35) - H.posbon(x.joy)) # bemalol qaytarishga yetadigani
		var q := clampi(kerak - H.tuman(i), 0, maxi(0, int(H.s.otliq * 0.6)))
		if q + H.tuman(i) >= 20: r.append([i, q, q + H.tuman(i), H.yutish(int((q + H.tuman(i)) * (1.0 + 0.1 * H.mahorat(i))) + H.posbon(x.joy), int(x.n))])
	return r
