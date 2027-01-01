extends RefCounted
# Har o'lka o'z e'tiqodida: ibodat vaqti, joyi va qaysi tomonga qarab ibodat qilishi. O'yin hech birini baholamaydi, faqat ko'rsatadi
const Olam = preload("res://kod/olam.gd")
const NASRONIY := ["gurjiston", "kilikiya", "trabzon", "vizantiya", "genuya", "ritsar", "kipr", "bolgar", "dobruja", "valaxiya", "moldaviya", "feodoro", "alan"]
const BUDDA := ["tibet", "sakya", "guge", "turfon", "qumul", "gyantse", "ladak"]
const HIND := ["jammu", "nagarkot", "sirmur", "kumaon", "xasa", "gilgit"]
const TANGRI := ["oyrot", "qirgiz", "cherkas", "mordva", "pelim", "narim", "buryat"]
# ibodat vaqtlari soatda [boshi, oxiri]: o'yin soati 25 soniya, shuning uchun yetib borishga ham vaqt qo'shilgan
const VAQT := {"islom": [[5.0, 6.4], [12.0, 14.3], [16.2, 17.6], [18.7, 20.0]], "nasroniy": [[7.0, 9.0], [17.0, 18.6]], "budda": [[6.4, 8.0], [17.2, 18.8]], "tangri": [[5.4, 7.0]], "hind": [[5.4, 7.2], [17.6, 19.2]]}
const NOM := {"islom": "Islom", "nasroniy": "Nasroniylik", "budda": "Buddaviylik", "tangri": "Tangrichilik", "hind": "Hinduiylik"}
const MAKKA := Vector2(-7813, 7083) # joylar.json dagi uzunlik va kenglikdan hisoblangan

static func din(k: String) -> String: # k: shahar kaliti. Hukmdor almashsa ham xalqning dini o'zgarmaydi
	var j: Dictionary = Olam.J.joy[k]
	var d: String = j.davlat
	if d in Olam.RUS or d in NASRONIY: return "nasroniy"
	if d in HIND: return "hind"
	if d in TANGRI or d == "yuan" and j.tur == "orda": return "tangri"
	return "budda" if d in Olam.XITOY or d in BUDDA else "islom"

static func vaqt(n: String, soat: float) -> int: # hozir nechanchi ibodat; -1: ibodat vaqti emas
	for i: int in VAQT[n].size(): if soat >= VAQT[n][i][0] and soat < VAQT[n][i][1]: return i
	return -1

static func yon(n: String, p: Vector2) -> float: # ibodatda qaysi tomonga qaraydi
	var f := (MAKKA - p) if n == "islom" else Vector2(1, 0) if n in ["nasroniy", "tangri", "hind"] else Vector2(0, -1)
	return atan2(-f.x, -f.y)

static func bino(n: String, tur: String) -> String: # mahalladagi ibodatxona modeli; ko'chmanchilar ochiq havoda ibodat qiladi
	if tur.begins_with("ovul") or tur == "orda": return ""
	if tur == "rus" or tur.begins_with("rqishloq"): return "cherkovx" if n == "nasroniy" else "masjidcha"
	return {"islom": "masjidcha", "budda": "butxona", "nasroniy": "cherkovcha"}.get(n, "")
const JOYI := {"masjidcha": 10.5, "butxona": 11.5, "cherkovcha": 9.5, "cherkovx": 10.0} # binodan necha metr oldida saf tortiladi
