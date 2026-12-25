extends RefCounted
# Bozor: narx har shaharda va har kuni boshqacha. Arzon joydan olib, qimmat joyda sotilsa foyda qoladi.
const H = preload("res://kod/holat.gd")
const O = preload("res://kod/ovoz.gd")
const Ui = preload("res://kod/ui.gd")
const Olam = preload("res://kod/olam.gd")
# mol -> [nomi, o'rtacha narxi, qayerda chiqadi: davlat yoki shahar]
const MOL := {"don": ["Don", 6, ["xorazm", "kart", "misr", "duglat", "germiyon"]], "ipak": ["Ipak", 18, ["yuan", "min", "sya", "chjan", "shensi", "gansu"]], "ziravor": ["Ziravor", 12, ["dehli", "hurmuz", "arab"]], "gilam": ["Gilam", 24, ["muzaffar", "jaloiriy", "kart", "jovun", "sarbador", "shirvon"]],
	"qogoz": ["Qog'oz", 8, ["samarqand"]], "moyna": ["Mo'yna", 15, ["oqorda", "oltin", "moskva", "novgorod", "bulgor"]]}
const RASTA := [["Mato va gilam rastasi", ["ipak", "gilam", "moyna"]], ["Attor", ["ziravor", "qogoz"]], ["Qurolsoz", []], ["Oziq-ovqat rastasi", ["don"]]]
const SOVUT := [60, 260, 900] # Temur sovutining uch darajasi
const OQ := 12

static func _h(x: Array) -> float: return (absi(hash(x)) % 1000) / 999.0
static func narx(k: String, m: String) -> int:
	var arzon: bool = k in MOL[m][2] or Olam.J.joy[k].davlat in MOL[m][2]
	return maxi(1, roundi(MOL[m][1] * (0.5 if arzon else lerpf(0.75, 1.7, _h([k, m]))) * (1.0 + 0.14 * sin(H.s.kun * 0.8 + _h([m, k]) * TAU)) * (1.0 - 0.28 * float(H.s.ombor.get(k + ":" + m, 0.0))))) # karvon kelsa arzon, talansa qimmat
static func sotish(k: String, m: String) -> int: return maxi(1, int(narx(k, m) * 0.92)) # shu joyda olib shu joyda sotib foyda ko'rib bo'lmaydi
static func yuk() -> int: return H.s.mol.values().reduce(func(a, b): return a + int(b), 0)
static func sigim() -> int: return mini(600, 10 + H.jami() * 2) # otlarga qancha ortiladi

static func ol(k: String, m: String, n: int) -> int: # nechta olindi
	n = clampi(mini(n, int(H.s.oltin / float(narx(k, m)))), 0, sigim() - yuk())
	if n <= 0: return 0
	H.s.oltin -= n * narx(k, m)
	H.s.mol[m] = int(H.s.mol.get(m, 0)) + n
	return n
static func sot(k: String, m: String) -> int: # bor molning hammasini sotadi; tushgan oltin
	var x: int = int(H.s.mol.get(m, 0)) * sotish(k, m)
	H.s.mol.erase(m)
	H.s.oltin += x
	return x

static func qayerda(k: String, m: String) -> String: # yaqin atrofda shu mol eng qimmat shahar
	var l: Array = Olam.J.joy.keys().filter(func(x): return x != k and int(Olam.J.joy[x].asos) > 0 and not H.dushmanmi(H.egasi(x)))
	l.sort_custom(func(a, b): return Olam.joy(a).distance_squared_to(Olam.joy(k)) < Olam.joy(b).distance_squared_to(Olam.joy(k)))
	l = l.slice(0, 7)
	l.sort_custom(func(a, b): return sotish(a, m) > sotish(b, m))
	return l[0] if l else k

static func oyna(d: Node, k: String, tur: int, eski: Array = []) -> void: # d: dunyo sahnasi
	if eski: d._yop(eski)
	var o: Array = d._oyna("%s: %s" % [Olam.J.joy[k].nom, RASTA[tur][0]])
	var v: VBoxContainer = o[1]
	var yana := func(m: String) -> void:
		O.chal("tanga", 0.6)
		H.saqla()
		if m: d.hud.xabar(m, true)
		oyna(d, k, tur, o)
	v.add_child(Ui.matn("Oltin: %d%s" % [H.s.oltin, "     Yuk: %d / %d" % [yuk(), sigim()] if RASTA[tur][1] else ""], 720, 23))
	for m: String in RASTA[tur][1]:
		var n: int = int(H.s.mol.get(m, 0))
		var q := Ui.qator(10)
		q.alignment = BoxContainer.ALIGNMENT_BEGIN
		q.add_child(Ui.matn("%s: %d oltin\nSizda %d ta" % [MOL[m][0], narx(k, m), n], 240, 20))
		var b := Ui.tugma("10 ta olish", func(): yana.call("%d ta %s olindi" % [ol(k, m, 10), MOL[m][0].to_lower()]), 160)
		b.disabled = H.s.oltin < narx(k, m) or yuk() >= sigim()
		q.add_child(b)
		var c := Ui.tugma("Hammasini sotish (+%d)" % (n * sotish(k, m)), func(): yana.call("+%d oltin" % sot(k, m)), 300)
		c.disabled = n == 0
		q.add_child(c)
		if n >= 10:
			var g := qayerda(k, m)
			var y := Ui.tugma("Karvon bilan %sga jo'natish: 5 soqchi, narxi u yerda %d" % [Olam.J.joy[g].nom, sotish(g, m)], func():
				var j: String = H.karvon().yubor(k, m)
				yana.call("Karvoningiz %sga jo'nadi. Uni xaritadan kuzating" % Olam.J.joy[j].nom if j else ""), 720)
			y.disabled = g == k or H.s.otliq < 8
			v.add_child(q)
			v.add_child(y)
		else: v.add_child(q)
	if RASTA[tur][1]:
		var m: String = RASTA[tur][1][H.s.kun % RASTA[tur][1].size()]
		var y := qayerda(k, m)
		v.add_child(Ui.matn("Sotuvchi: «%s hozir %sda %d oltinga ketyapti, karvonchilar aytishdi»" % [MOL[m][0], Olam.J.joy[y].nom, sotish(y, m)], 720, 20))
	if tur == 2:
		var s: int = H.s.sovut
		var b := Ui.tugma("Temurga mustahkam sovut, %d-daraja (%d oltin)" % [s + 1, SOVUT[s]] if s < SOVUT.size() else "Sovutingiz eng mustahkami", func():
			H.s.oltin -= SOVUT[s]
			H.s.sovut += 1
			yana.call("Endi zarbalar %d%% yengilroq tegadi" % (H.s.sovut * 10)), 720)
		b.disabled = s >= SOVUT.size() or H.s.oltin < SOVUT[mini(s, 2)]
		v.add_child(b)
		var c := Ui.tugma("O'q solish uchun katta sadoq: +%d o'q (%d oltin)" % [OQ, 30 + H.s.oq * 5] if H.s.oq < 36 else "Sadog'ingiz to'la: %d o'q" % (24 + H.s.oq), func():
			H.s.oltin -= 30 + H.s.oq * 5
			H.s.oq += OQ
			yana.call("Jangda %d ta o'qingiz bo'ladi" % (24 + H.s.oq)), 720)
		c.disabled = H.s.oq >= 36 or H.s.oltin < 30 + H.s.oq * 5
		v.add_child(c)
	elif tur == 3:
		var b := Ui.tugma("Otga arpa (5 oltin): kuchi to'ladi", func():
			H.s.oltin -= 5
			H.s.kuch_ot = 100.0
			yana.call("Otingiz to'ydi"), 720)
		b.disabled = H.s.oltin < 5 or H.s.kuch_ot > 98.0
		v.add_child(b)
		var a := maxi(15, int(H.ziyofat_narxi() * 0.7))
		var c := Ui.tugma("Qo'shinga osh (%d oltin): ruhi ikki kun baland" % a if not H.ziyofatda() else "Qo'shin to'q, ruhi baland", func():
			H.s.oltin -= a
			H.s.ziyofat = H.s.kun
			yana.call("Qo'shin osh yeb, sizni duo qildi"), 720)
		c.disabled = H.ziyofatda() or H.s.oltin < a
		v.add_child(c)
	v.add_child(Ui.tugma("Rahmat, boraman", func(): d._yop(o), 720))
