extends RefCounted
# "Temur" oynasi: kundalik va boblar, qobiliyat, qurol, hamrohlar, oila, shahar qurish, josuslar, musobaqalar, saqlov va qiyinlik. Qoidalari kod/shaxs.gd va kod/boblar.gd da
const H = preload("res://kod/holat.gd")
const Ui = preload("res://kod/ui.gd")
const Olam = preload("res://kod/olam.gd")
const Shaxs = preload("res://kod/shaxs.gd")
const Boblar = preload("res://kod/boblar.gd")
const BOLIM := {"kundalik": "Kundalik", "qobil": "Qobiliyat", "qurol": "Qurol", "hamroh": "Hamrohlar", "oila": "Oila", "qurilish": "Qurilish", "josus": "Josuslar", "oyin": "Musobaqa", "yutuq": "Yutuqlar", "saqlov": "Saqlov"}
const ENI := 760.0
static var tasdiq := 0 # qaysi nusxa ochilishi so'ralgan

static func och(ui: Control, bolim := "kundalik", xabar := "") -> void:
	Olam.yukla()
	Shaxs.sanoqni_kor()
	if bolim != "saqlov": tasdiq = 0
	var o := Ui.oyna(ui, "Amir Temur")
	var q := Ui.qator(18)
	o[1].add_child(q)
	var chap := Ui.ustun(5)
	q.add_child(chap)
	var qayta := func(b: String, m := "") -> void:
		o[0].queue_free()
		och(ui, b, m)
	for k: String in BOLIM:
		var b := Ui.tugma(BOLIM[k], qayta.bind(k), 170)
		b.custom_minimum_size.y = 43
		b.add_theme_font_size_override("font_size", 20)
		if k == bolim: b.add_theme_color_override("font_color", Ui.OLTIN)
		chap.add_child(b)
	var yop := Ui.tugma("Yopish", func(): o[0].queue_free(), 170)
	yop.custom_minimum_size.y = 43
	chap.add_child(yop)
	var ong := Ui.ustun(8)
	q.add_child(ong)
	ong.add_child(Ui.yozuv("Oltin %d     Ball %d     Tajriba %d / %d     Oziq %d kun" % [H.s.oltin, Shaxs.x().ball, Shaxs.x().tajriba, Shaxs.kerak(), Shaxs.x().oziq], 19, Ui.OLTIN))
	if xabar: ong.add_child(Ui.matn(xabar, ENI, 20))
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(ENI + 20, minf(430.0, ui.get_viewport_rect().size.y - 230.0))
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	ong.add_child(sc)
	var v := Ui.ustun(9)
	sc.add_child(v)
	match bolim:
		"kundalik": _kundalik(v)
		"qobil": _qobil(v, qayta)
		"qurol": _qurol(v, qayta)
		"hamroh": _hamroh(v, qayta)
		"oila": _oila(v, qayta)
		"qurilish": _qurilish(v, qayta)
		"josus": _josus(v, qayta)
		"oyin": _oyin(v)
		"yutuq": _yutuq(v)
		"saqlov": _saqlov(v, qayta)

static func _satr(v: VBoxContainer, m: String, t: String, ish: Callable, yoqiq := true) -> void: # chapda izoh, o'ngda tugma (t bo'sh bo'lsa faqat matn)
	var q := Ui.qator()
	q.add_child(Ui.matn(m, ENI - (230.0 if t else 0.0), 19))
	if t:
		var b := Ui.tugma(t, ish, 210)
		b.custom_minimum_size.y = 52
		b.add_theme_font_size_override("font_size", 19)
		b.disabled = not yoqiq
		q.add_child(b)
	v.add_child(q)

static func _ol(narx: int) -> bool:
	if H.s.oltin < narx: return false
	H.s.oltin -= narx
	return true

static func _kundalik(v: VBoxContainer) -> void:
	v.add_child(Ui.matn("Hozir nima qilsa bo'ladi: " + Boblar.maslahat(), ENI, 21))
	if H.s.rejim == "ochiq": return v.add_child(Ui.matn("Bu ochiq dunyo: boblar va ssenariy yo'q. Tarixiy boblar bosh menyudagi \"Hikoya\" rejimida.", ENI, 20))
	v.add_child(Ui.yozuv("Hikoya boblari", 23, Ui.OLTIN, true))
	for k: String in Boblar.B:
		var b: Dictionary = Boblar.B[k]
		var bor := Boblar.ochiqmi(k)
		_satr(v, "%s%s\n%s" % [b.nom, "  (o'tilgan)" if Boblar.tugagan(k) else "", b.izoh if bor else "Shart: " + b.kerak], "Qayta" if Boblar.tugagan(k) else "Boshlash", func(): Boblar.boshla(k), bor)
	if Shaxs.x().has("yakun"): v.add_child(Ui.matn("Yakun: %s. %s" % [Shaxs.x().yakun[0], Shaxs.x().yakun[1]], ENI, 20))

static func _qobil(v: VBoxContainer, qayta: Callable) -> void:
	v.add_child(Ui.matn("Ball g'alabalar, boblar, hamrohlar topshirig'i va madrasalardan yig'iladi.", ENI, 19))
	for k: String in Shaxs.QOBIL:
		var n := Shaxs.qobil(k)
		_satr(v, "%s: %d / %d\n%s (har daraja)" % [Shaxs.QOBIL[k][0], n, Shaxs.ENG, Shaxs.QOBIL[k][1]], "Oshirish", func():
			Shaxs.x().ball = int(Shaxs.x().ball) - 1
			Shaxs.x().qobil[k] = n + 1
			H.saqla()
			qayta.call("qobil"), n < Shaxs.ENG and int(Shaxs.x().ball) > 0)

static func _qurol(v: VBoxContainer, qayta: Callable) -> void:
	for k: String in Shaxs.QUROL:
		var n := Shaxs.qurol(k)
		var narx: int = Shaxs.QUROL[k][2] * (n + 1) * (n + 1)
		_satr(v, "%s: %d / %d\nHar daraja: %s" % [Shaxs.QUROL[k][0], n, Shaxs.ENG, Shaxs.QUROL[k][1]], "%d oltin" % narx if n < Shaxs.ENG else "Eng yaxshisi", func():
			if not _ol(narx): return
			Shaxs.x().qurol[k] = n + 1
			H.saqla()
			qayta.call("qurol"), n < Shaxs.ENG and H.s.oltin >= narx)
	_satr(v, "Otni kuchaytirish: %d-daraja\nChidamliligi +%d%%. Har daraja yana +20%%, chegarasi yo'q." % [Shaxs.qurol("ot_kuch"), roundi(Shaxs.ot_chidam() * 100.0) - 100], "%d oltin" % Shaxs.ot_narx(), func():
		if not _ol(Shaxs.ot_narx()): return
		Shaxs.x().qurol["ot_kuch"] = Shaxs.qurol("ot_kuch") + 1
		H.saqla()
		qayta.call("qurol"), H.s.oltin >= Shaxs.ot_narx())
	var sv: Array = load("res://kod/bozor.gd").SOVUT
	var s := int(H.s.sovut)
	_satr(v, "Zirh: %d / %d\nHar daraja: jarohat 10%% kamayadi. Jangda Temur zirh va dubulg'ada chiqadi." % [s, sv.size()], "%d oltin" % sv[s] if s < sv.size() else "Eng yaxshisi", func():
		if not _ol(sv[s]): return
		H.s.sovut = s + 1
		H.saqla()
		qayta.call("qurol"), s < sv.size() and H.s.oltin >= sv[mini(s, sv.size() - 1)])
	_satr(v, "Aravalar: %d. Oziq %d kunga yetadi.\nO'z yurtingizdan uzoqda 200 dan ko'p askar oziq yeydi. U tugasa, har kuni askar ketadi." % [int(Shaxs.x().get("arava", 0)), Shaxs.sigim()], "%d oltin" % Shaxs.arava_narxi(), func():
		if not _ol(Shaxs.arava_narxi()): return
		Shaxs.x().arava = int(Shaxs.x().get("arava", 0)) + 1
		Shaxs.x().oziq = Shaxs.sigim()
		H.saqla()
		qayta.call("qurol"), H.s.oltin >= Shaxs.arava_narxi())

static func _hamroh(v: VBoxContainer, qayta: Callable) -> void:
	for k: String in Shaxs.HAMROH:
		var h: Array = Shaxs.HAMROH[k]
		var t := Shaxs.topshiriq(k)
		var m := "%s. %s\n%s%s" % [h[0], h[1], h[2], " (hozir ikki barobar)" if Shaxs.sodiq(k) else ""]
		if Shaxs.hamroh(k): m += "\n«%s»" % h[5] if Shaxs.sodiq(k) else "\nIltimosi: «%s» %d / %d" % [h[3], t[0], t[1]]
		_satr(v, m, "" if Shaxs.hamroh(k) else "Yonimga ol", func():
			Shaxs.x().hamroh[k] = 1
			H.saqla()
			qayta.call("hamroh", "%s endi yoningizda." % h[0]))

static func _oila(v: VBoxContainer, qayta: Callable) -> void:
	if Shaxs.x().bola.is_empty(): v.add_child(Ui.matn("Xonadoningizda hali farzand yo'q. Birinchi o'g'il o'yinning 6-kunida tug'iladi.", ENI, 21))
	for b: Dictionary in Shaxs.x().bola:
		var fel: String = Shaxs.BOLA.filter(func(y): return y[0] == b.ism)[0][2]
		v.add_child(Ui.matn("%s: %s. Tarbiya %d / 20 (jang %d, ilm %d)%s" % [b.ism, fel, b.tarbiya, b.get("jang", 0), b.get("ilm", 0), "  VORIS" if Shaxs.x().voris == b.ism else ""], ENI, 21))
		var q := Ui.qator()
		for x: Array in [["Qilichbozlik (40 oltin)", "jang"], ["Saboq (40 oltin)", "ilm"]]: q.add_child(Ui.tugma(x[0], func(): qayta.call("oila", Shaxs.tarbiya(b.ism, x[1])), 245))
		q.add_child(Ui.tugma("Voris qilaman", func():
			Shaxs.x().voris = b.ism
			H.qissa().yoz("Voris tayinlandi: %s." % b.ism)
			H.saqla()
			qayta.call("oila", "%s voris deb e'lon qilindi." % b.ism), 220))
		v.add_child(q)
	v.add_child(Ui.matn("O'yin yakuni vorisga, uning tarbiyasiga, qo'shnilar bilan munosabatga va imoratlarga bog'liq.", ENI, 18))

static func _shahar(v: VBoxContainer, l: Array, kalit: String, qayta: Callable) -> String: # shaharni tanlash qatori
	var k: String = Shaxs.x().get(kalit, "")
	if not k in l: k = l[0]
	var q := Ui.qator()
	var sur := func(n: int) -> void:
		Shaxs.x()[kalit] = l[posmod(l.find(k) + n, l.size())]
		qayta.call(kalit)
	q.add_child(Ui.tugma("<", sur.bind(-1), 70))
	var y := Ui.yozuv(Olam.J.joy[k].nom, 27, Ui.OLTIN, true)
	y.custom_minimum_size.x = 420
	y.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	q.add_child(y)
	q.add_child(Ui.tugma(">", sur.bind(1), 70))
	v.add_child(q)
	return k

static func _qurilish(v: VBoxContainer, qayta: Callable) -> void:
	var l: Array = H.s.egalik.keys().filter(H.meniki)
	if not "kesh" in l: l.push_front("kesh")
	var k := _shahar(v, l, "qurilish", qayta)
	v.add_child(Ui.yozuv("Kuniga %d oltin, soqchilari %d" % [H.shahar_boji(k), H.posbon(k)], 20))
	for t: String in Shaxs.BINO:
		var n := Shaxs.bino(k, t)
		_satr(v, "%s: %d / %d\nHar daraja: %s" % [Shaxs.BINO[t][0], n, Shaxs.ENG, Shaxs.BINO[t][1]], "%d oltin" % Shaxs.bino_narxi(k, t) if n < Shaxs.ENG else "Bitgan", func():
			var x := Shaxs.qur(k, t)
			qayta.call("qurilish", x if x else "Ustalar ishni bitirdi: %s." % Shaxs.BINO[t][0].to_lower()), n < Shaxs.ENG and H.s.oltin >= Shaxs.bino_narxi(k, t))

static func _josus(v: VBoxContainer, qayta: Callable) -> void:
	var bosh: Vector2 = Olam.joy("kesh") if H.s.joyim.size() < 2 else Vector2(H.s.joyim[0], H.s.joyim[1])
	var l: Array = Olam.J.joy.keys().filter(func(k): return not H.meniki(k) and k != "kesh")
	if l.is_empty(): return v.add_child(Ui.matn("Butun dunyo sizniki: josusga ish qolmadi.", ENI, 21))
	l.sort_custom(func(a, b): return Olam.joy(a).distance_squared_to(bosh) < Olam.joy(b).distance_squared_to(bosh))
	var k := _shahar(v, l.slice(0, 24), "josus_joy", func(_b): qayta.call("josus"))
	v.add_child(Ui.yozuv("Egasi: %s" % Olam.J.davlat[H.egasi(k)].nom, 20))
	for t: String in Shaxs.JOSUS:
		var omad: float = minf(1.0, Shaxs.JOSUS[t][3] + 0.04 * Shaxs.qobil("siyosat"))
		_satr(v, "%s (omad %d%%)\n%s" % [Shaxs.JOSUS[t][0], roundi(omad * 100.0), Shaxs.JOSUS[t][1]], "%d oltin" % Shaxs.josus_narxi(t, k), func(): qayta.call("josus", Shaxs.josus(t, k)), H.s.oltin >= Shaxs.josus_narxi(t, k))
	_satr(v, "O'zim boraman: tunda qorovullar orasidan o'tib, darvozani ochtiraman", "Tungi kirish", func(): H.asosiy.och("mashq", {"mashq": "tungi", "qala": k}), H.jami() >= 20)

static func _oyin(v: VBoxContainer) -> void:
	var rk: Dictionary = Shaxs.x().rekord
	for x: Array in [["ov", "Ov: kamon va lochin bilan kiyik ovlash. Go'shti oziq zaxirasiga qo'shiladi."], ["nishon", "Kamon musobaqasi: 60 soniyada otda nishonlarni urish."], ["kopkari", "Ko'pkari: uloqni tortib olib, marraga eltish."],
			["yakka", "Yakkama-yakka: pahlavon bilan piyoda olishuv."], ["askar", "Oddiy askar bo'lib bitta jang."], ["oquv", "O'quv jangi: boshqaruvni takrorlash."]]:
		_satr(v, x[1] + ("\nRekord: %d" % rk[x[0]] if rk.has(x[0]) else ""), "O'ynash", func(): H.asosiy.och("mashq", {"mashq": x[0]}))
	v.add_child(Ui.matn("Ov, kamon va ko'pkari mukofoti kuniga bir marta beriladi. Bu o'yinlarda haqiqiy askaringiz yo'qolmaydi.", ENI, 18))

static func _yutuq(v: VBoxContainer) -> void:
	var l := Shaxs.yutuqlar()
	v.add_child(Ui.yozuv("Qo'lga kiritildi: %d / %d" % [l.filter(func(y): return y[2] >= y[3]).size(), l.size()], 21, Ui.OLTIN))
	for y: Array in l:
		var bor: bool = y[2] >= y[3]
		var m := Ui.matn("%s: %s. %s" % [y[0], y[1], "Bajarildi" if bor else "%d / %d" % [y[2], y[3]]], ENI, 20)
		if bor: m.add_theme_color_override("font_color", Ui.OLTIN)
		v.add_child(m)

static func _saqlov(v: VBoxContainer, qayta: Callable) -> void:
	v.add_child(Ui.matn("O'yin o'zi saqlanib boradi. Bu yerda uch alohida nusxa qoldirib, istalgan paytda qaytishingiz mumkin.", ENI, 19))
	for i in range(1, 4):
		var n: Dictionary = H.nusxa(i)
		_satr(v, "%d-nusxa: %s" % [i, "%d-kun, %d shahar, %d askar" % [n.kun, n.shahar, n.askar] if n else "bo'sh"], "Shu yerga saqlash", func():
			H.nusxa_yoz(i)
			qayta.call("saqlov", "%d-nusxa saqlandi." % i))
		if n: _satr(v, "Hozirgi o'yin o'rniga shu nusxa ochiladi." if tasdiq == i else "", "Ha, ochilsin" if tasdiq == i else "Shundan davom et", func():
			if tasdiq == i and H.nusxa_och(i): return H.asosiy.och("dunyo")
			tasdiq = i # birinchi bosish faqat so'raydi
			qayta.call("saqlov"))
	v.add_child(Ui.yozuv("Qiyinlik", 23, Ui.OLTIN, true))
	var q := Ui.qator()
	for i in 3:
		var b := Ui.tugma(["Yengil", "O'rtacha", "Og'ir"][i], func():
			H.s.qiyin = i
			H.saqla()
			qayta.call("saqlov"), 220)
		if int(H.s.qiyin) == i: b.add_theme_color_override("font_color", Ui.OLTIN)
		q.add_child(b)
	v.add_child(q)
	v.add_child(Ui.matn("Yengilda sizga 30% kam zarar yetadi va dushman 20% kam. Og'irda 35% ko'p zarar va 25% ko'p dushman.", ENI, 18))
