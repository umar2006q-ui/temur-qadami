extends RefCounted
# Tarixiy boblar: faqat "Hikoya" rejimida. Har bob: sahna (kod/sahnalar.gd) -> jang yoki mashq -> mukofot. Kundalikda (kod/temur_oyna.gd) nima qilish kerakligi aytiladi
const H = preload("res://kod/holat.gd")
const Shaxs = preload("res://kod/shaxs.gd")
# nom, izoh, kerak: shart matni, sahna, mashq (kod/mashq.gd turi) yoki jang [davlat, nomi, eng kam soni, qo'shiningizga nisbati], mukofot (Qissa ta'siri), keyin: g'alabadan keyingi sahna
const B := {
	"yoshlik": {"nom": "Yosh Temur: ko'pkari", "izoh": "Kesh dalasida tengdoshlaringiz bilan uloq talashasiz.", "kerak": "Boshidan ochiq", "sahna": "yoshlik", "mashq": "kopkari", "muk": {"otliq": 4, "oltin": 30}},
	"oquv": {"nom": "Ilk mashg'ulot", "izoh": "Qisqa o'quv jangi: ot, qilich, kamon, buyruq va otdan tushish.", "kerak": "Boshidan ochiq", "mashq": "oquv", "muk": {"oltin": 40}},
	"dost": {"nom": "Husayn: do'stlik", "izoh": "Balx amiri bilan ahd.", "kerak": "Balxda Husaynga ittifoq taklif qiling", "sahna": "husayn_dost", "muk": {"husayn": 10}},
	"shubha": {"nom": "Husayn: shubha", "izoh": "Ittifoqchingiz beklaringizga ko'z tikkan.", "kerak": "Ittifoqda bo'ling va ishonch 45 dan tushsin yoki uchta shahar oling", "sahna": "husayn_shubha", "muk": {"otliq": 30}},
	"yov": {"nom": "Husayn: so'nggi suhbat", "izoh": "Ittifoqdan yovlikka: Balx devori ostida.", "kerak": "Amir Husaynni yenging", "sahna": "husayn_yov", "muk": {"oltin": 300}},
	"qarshi": {"nom": "Qarshi: 243 kishi", "izoh": "Tunda qorovullar orasidan o'tib, darvozani oching.", "kerak": "Kamida 60 askar", "sahna": "qarshi", "mashq": "tungi", "muk": {"oltin": 400, "otliq": 120}},
	"askar": {"nom": "Oddiy askar ko'zi bilan", "izoh": "Bir jangni Temur emas, safdagi yigit bo'lib o'tkazasiz.", "kerak": "Kamida 100 askar", "mashq": "askar", "muk": {"otliq": 25, "oltin": 80}},
	"yakkama": {"nom": "Yakkama-yakka", "izoh": "Yov pahlavoni bilan ikki qo'shin o'rtasida olishuv.", "kerak": "Uchta g'alaba", "sahna": "yakkama", "mashq": "yakka", "muk": {"oltin": 150, "otliq": 60}},
	"toxtamish": {"nom": "To'xtamish: Terek jangi", "izoh": "Panoh bergan odamingiz bilan hal qiluvchi jang.", "kerak": "10 shahar va 2500 askar", "sahna": "jang_toxtamish", "jang": ["oltin", "To'xtamishxon qo'shini", 2500, 1.05], "muk": {"oltin": 6000, "otliq": 800, "kuch": {"saroy": 0.6}}},
	"mironshoh": {"nom": "Mironshohning xatosi", "izoh": "O'g'lingiz Sultoniyada tartibni buzgan.", "kerak": "12 shahar", "sahna": "mironshoh", "voqea": true, "muk": {}},
	"anqara": {"nom": "Anqara jangi", "izoh": "Boyazid Yildirim bilan yuzma-yuz.", "kerak": "16 shahar va 5000 askar", "sahna": "jang_anqara", "jang": ["usmonli", "Boyazid Yildirim qo'shini", 5000, 1.1], "muk": {"oltin": 12000, "otliq": 1500}, "keyin": "boyazid"},
	"yakun": {"nom": "O'tror qishi", "izoh": "Umr yo'lining oxirgi sahifasi. Undan keyin ham erkin o'yin davom etadi.", "kerak": "30 shahar", "sahna": "otror", "yakun": true, "muk": {}},
}

static func ochiqmi(k: String) -> bool:
	var n := H.jami()
	var sh := H.shaharlar()
	match k:
		"dost": return H.s.ittifoq
		"shubha": return H.s.ittifoq and tugagan("dost") and (int(H.s.husayn) < 45 or sh >= 3)
		"yov": return not H.husayn_tirik()
		"qarshi": return n >= 60
		"askar": return n >= 100
		"yakkama": return H.s.yengilgan.values().reduce(func(a, b): return int(a) + int(b), 0) >= 3 or sh >= 2
		"toxtamish": return sh >= 10 and n >= 2500
		"mironshoh": return sh >= 12
		"anqara": return sh >= 16 and n >= 5000
		"yakun": return sh >= 30
	return true
static func tugagan(k: String) -> bool: return Shaxs.x().bob.has(k)

static func boshla(k: String) -> void:
	var b: Dictionary = B[k]
	var q: Array = ["dunyo", {}]
	if b.has("mashq"): q = ["mashq", {"mashq": b.mashq, "bob": k}]
	elif b.has("jang"):
		H.toda = {"id": "bob_" + k, "nom": b.jang[1], "davlat": b.jang[0], "n": maxi(b.jang[2], int(H.jami() * float(b.jang[3]))), "karvon": false, "yordam": ""}
		q = ["jang", {"joy": "toda", "bob": k}]
	if b.has("sahna"):
		var p := {"k": b.sahna, "keyin": q}
		if b.has("voqea"): p.voqea = {"k": b.sahna, "joy": "kesh", "kun": H.s.kun, "d": {}}
		if b.has("yakun"): Shaxs.x().yakun = Shaxs.yakun()
		if b.has("voqea") or b.has("yakun") or not (b.has("mashq") or b.has("jang")): tugat(k, true)
		H.asosiy.och("sahna", p)
	else: H.asosiy.och(q[0], q[1])

static func tugat(k: String, galaba: bool) -> Array: # [keyingi ekran, param]
	if not galaba: return ["dunyo", {}]
	if not tugagan(k): # mukofot bir marta
		Shaxs.x().bob[k] = H.s.kun
		load("res://kod/qissa.gd")._ber(B[k].muk, B[k].nom)
		H.qissa().yoz("Bob tugadi: %s." % B[k].nom)
		Shaxs.tajriba(2)
	H.saqla()
	if B[k].has("keyin"): return ["sahna", {"k": B[k].keyin, "voqea": {"k": B[k].keyin, "joy": "kesh", "kun": H.s.kun, "d": {}}}]
	return ["dunyo", {}]

static func maslahat() -> String: # kundalikdagi yo'riq: hozir nima qilsa bo'ladi
	H.Olam.yukla()
	var n := H.jami()
	var sh := H.shaharlar()
	if not tugagan("oquv") and int(H.s.kun) < 6: return "Avval Ilk mashg'ulotni o'tang: boshqaruvni 2 daqiqada o'rganasiz."
	if n < 30: return "Qaroqchilarni yengib oltin to'plang va qarorgohda askar yollang. 30 askar bo'lguncha kattaroq to'dalarga tegmang."
	if sh == 0: return "Birinchi shaharni oling. Garnizoni sizdan olti marta kichik bo'lsa, jangsiz taslim bo'ladi."
	if Shaxs.x().hamroh.is_empty(): return "Hamrohlar bo'limida to'rt bek sizni kutyapti. Ular jang va xazinada yordam beradi."
	if int(Shaxs.x().ball) > 0: return "Qobiliyat balli to'plandi: uni sarflang."
	if H.s.rejim == "ochiq": return "Dunyo oldingizda: xaritadan manzil tanlang, qo'shni shaharlarni oling, elchilar bilan til toping."
	for k: String in B: if ochiqmi(k) and not tugagan(k): return "Yangi bob ochiq: %s." % B[k].nom
	if sh < 10: return "Qo'shni shaharlarni oling. 10 shahar va 2500 askar bo'lsa, To'xtamish bobi ochiladi."
	if sh < 16: return "16 shahar va 5000 askar bo'lsa, Anqara jangi ochiladi."
	if sh < 30: return "30 shaharda O'tror qishi ochiladi. Ungacha voris tayinlab, uni tarbiyalang."
	return "Dunyo oldingizda. Istagan yurtga yuring yoki O'tror qishini oching."
