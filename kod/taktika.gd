extends RefCounted
# Jang taktikalari: guruhlar oldindan berilgan reja bo'yicha, bir-birini kutib, safni buzmay yuradi.
# qadam() har guruhning shu bosqichdagi joyini beradi; yurgizish kod/jang.gd "reja" holatida.
const T := {
	"saf": ["Yagona saf", "Hamma guruh bir chiziqda, baravar yuradi. O'q masofasida to'xtab otadi, keyin birdan uradi."],
	"pona": ["Pona", "Otliqlar uchburchak bo'lib dushman markaziga kiradi va safini ikkiga yoradi. Qanotlar ortidan keladi."],
	"yarimoy": ["Yarim oy", "Markaz ushlab turadi, ikki qanot ikki yondan aylanib, dushmanni halqaga oladi."],
	"soxta": ["Soxta chekinish", "Markaz urishib, qochgandek chekinadi. Quvib kelganlarni pistirmadagi qanotlar yondan uradi."],
	"charx": ["O'q charxpalagi", "Kamonchilar otda aylanib yurib, to'xtamay otadi. Qolganlar ularni to'sib turadi, oxirida hamma uradi."]}

static func yaroqli(k: String, biz: Array) -> String: # bo'sh qaytsa, taktika mumkin; bo'lmasa sababi
	var ot := biz.filter(func(g): return g.tur != "kamonchi")
	if k == "charx" and ot.size() == biz.size(): return "O'q charxpalagi uchun kamonchi kerak"
	if k in ["yarimoy", "soxta"] and ot.size() < 3: return "Bu taktikaga kamida uch guruh kerak"
	if biz.is_empty(): return "Buyruq beradigan guruh qolmadi"
	return ""

static func eni(g) -> float: return clampf(ceilf(sqrt(g.tirik * 3.2)) * (1.7 if g.piyoda else 2.7), 9.0, 52.0) # oddiy safda guruhning eni

# o'q: c bizning markaz (boshlanish paytida), f dushmanga yo'nalish, m dushman markazi. Qaytadi: {joy: {guruh: nuqta}, saf: {guruh: saf}, tur, kut} yoki {} (reja tugadi: hamla)
static func qadam(k: String, q: int, biz: Array, c: Vector2, f: Vector2, m: Vector2) -> Dictionary:
	var s := f.orthogonal()
	var ot: Array = biz.filter(func(g): return g.tur != "kamonchi")
	var km: Array = biz.filter(func(g): return g.tur == "kamonchi")
	ot.sort_custom(func(a, b): return a.mar.dot(s) < b.mar.dot(s)) # har kim o'z tomonida qoladi: guruhlar bir-birini kesib o'tmaydi
	km.sort_custom(func(a, b): return a.mar.dot(s) < b.mar.dot(s))
	var uz := (m - c).dot(f)
	var r := {"joy": {}, "saf": {}, "kut": 2.0}
	var mk: int = int(ot.size() / 2.0) # markazdagi guruh
	match k:
		"saf":
			if q > 2: return {}
			_qator(r, ot, c + f * float([0.0, maxf(0.0, uz - 62.0), maxf(0.0, uz - 42.0)][q]), s)
			_qator(r, km, c + f * (float([0.0, maxf(0.0, uz - 62.0), maxf(0.0, uz - 42.0)][q]) - 13.0), s)
			r.kut = [1.5, 0.5, 7.0][q]
		"pona":
			if q > 1: return {}
			var o: Vector2 = c + f * float([0.0, maxf(0.0, uz - 30.0)][q])
			for i in ot.size():
				r.joy[ot[i]] = o + s * (i - mk) * 24.0 - f * absi(i - mk) * 15.0
				r.saf[ot[i]] = 3
			_qator(r, km, o - f * 34.0, s)
			r.kut = [1.0, 0.0][q]
		"yarimoy":
			if q > 2: return {}
			for i in ot.size():
				var chet := i == 0 or i == ot.size() - 1
				var t := -1.0 if i < mk else 1.0
				if not chet: r.joy[ot[i]] = c + s * (i - mk) * 24.0 + f * float([0.0, maxf(0.0, uz - 46.0), maxf(0.0, uz - 40.0)][q])
				else: r.joy[ot[i]] = c + s * t * float([44.0, 62.0, 50.0][q]) + f * float([4.0, maxf(8.0, uz - 20.0), uz + 6.0][q])
			_qator(r, km, c + f * (float([0.0, maxf(0.0, uz - 46.0), maxf(0.0, uz - 40.0)][q]) - 14.0), s)
			r.kut = [1.0, 0.0, 0.0][q]
		"soxta":
			if q > 2: return {}
			for i in ot.size():
				if i == mk: r.joy[ot[i]] = c + f * float([0.0, maxf(4.0, uz - 20.0), -12.0][q])
				else: r.joy[ot[i]] = c + s * (-1.0 if i < mk else 1.0) * (34.0 + 14.0 * (absi(i - mk) - 1)) - f * 2.0
			_qator(r, km, c - f * 24.0, s)
			r.kut = [1.0, 2.5, 1.0][q]
		"charx":
			if q > 1: return {}
			_qator(r, ot, c + f * float([0.0, maxf(0.0, uz - 58.0)][q]), s)
			if q == 0: _qator(r, km, c + f * 10.0, s)
			else: r["charx"] = [c + f * maxf(0.0, uz - 42.0), 13.0, km] # markazi, radiusi, aylanadiganlar
			r.kut = [1.0, 22.0][q]
	for g in r.joy: r.joy[g] = r.joy[g].clamp(Vector2(-104, -95), Vector2(104, 95))
	return r

static func _qator(r: Dictionary, l: Array, o: Vector2, s: Vector2) -> void: # guruhlar yonma-yon, enlari bo'yicha
	var jami := 0.0
	for g in l: jami += eni(g) + 4.0
	var x := -jami / 2.0
	for g in l:
		r.joy[g] = o + s * (x + (eni(g) + 4.0) / 2.0)
		x += eni(g) + 4.0
