extends Node
const H = preload("res://kod/holat.gd")
const F := { # ro'yxat bo'lsa: bir ovozning variantlari, ketma-ket ikki marta bir xili chalinmaydi
	"qilich": [preload("res://ovoz/qilich0.wav"), preload("res://ovoz/qilich1.wav"), preload("res://ovoz/qilich2.wav"), preload("res://ovoz/qilich3.wav"), preload("res://ovoz/qilich4.wav"), preload("res://ovoz/qilich5.wav"), preload("res://ovoz/qilich6.wav"), preload("res://ovoz/qilich7.wav")],
	"qalqon": [preload("res://ovoz/qalqon0.wav"), preload("res://ovoz/qalqon1.wav"), preload("res://ovoz/qalqon2.wav"), preload("res://ovoz/qalqon3.wav"), preload("res://ovoz/qalqon4.wav")],
	"tan": [preload("res://ovoz/tan0.wav"), preload("res://ovoz/tan1.wav"), preload("res://ovoz/tan2.wav"), preload("res://ovoz/tan3.wav"), preload("res://ovoz/tan4.wav"), preload("res://ovoz/tan5.wav")],
	"siltash": [preload("res://ovoz/siltash0.wav"), preload("res://ovoz/siltash1.wav"), preload("res://ovoz/siltash2.wav"), preload("res://ovoz/siltash3.wav"), preload("res://ovoz/siltash4.wav"), preload("res://ovoz/siltash5.wav")],
	"kamon": [preload("res://ovoz/kamon0.wav"), preload("res://ovoz/kamon1.wav"), preload("res://ovoz/kamon2.wav")],
	"oq": [preload("res://ovoz/oq0.wav"), preload("res://ovoz/oq1.wav"), preload("res://ovoz/oq2.wav"), preload("res://ovoz/oq3.wav")],
	"oqv": [preload("res://ovoz/oqv0.wav"), preload("res://ovoz/oqv1.wav"), preload("res://ovoz/oqv2.wav")],
	"dod": [preload("res://ovoz/dod0.wav"), preload("res://ovoz/dod1.wav"), preload("res://ovoz/dod2.wav"), preload("res://ovoz/dod3.wav"), preload("res://ovoz/dod4.wav"), preload("res://ovoz/dod5.wav"), preload("res://ovoz/dod6.wav"), preload("res://ovoz/dod7.wav"), preload("res://ovoz/dod8.wav"), preload("res://ovoz/dod9.wav"), preload("res://ovoz/dod10.wav"), preload("res://ovoz/dod11.wav")],
	"nara": [preload("res://ovoz/nara0.wav"), preload("res://ovoz/nara1.wav"), preload("res://ovoz/nara2.wav"), preload("res://ovoz/nara3.wav"), preload("res://ovoz/nara4.wav"), preload("res://ovoz/nara5.wav"), preload("res://ovoz/nara6.wav"), preload("res://ovoz/nara7.wav")],
	"sur": [preload("res://ovoz/sur0.wav"), preload("res://ovoz/sur1.wav")],
	"kishna": [preload("res://ovoz/kishna0.wav"), preload("res://ovoz/kishna1.wav"), preload("res://ovoz/kishna2.wav"), preload("res://ovoz/kishna3.wav"), preload("res://ovoz/kishna4.wav")],
	"pishqiriq": [preload("res://ovoz/pishqiriq0.wav"), preload("res://ovoz/pishqiriq1.wav"), preload("res://ovoz/pishqiriq2.wav")],
	"karnay": [preload("res://ovoz/karnay0.wav"), preload("res://ovoz/karnay1.wav")],
	"tosh": [preload("res://ovoz/tosh0.wav"), preload("res://ovoz/tosh1.wav"), preload("res://ovoz/tosh2.wav")],
	"taran": [preload("res://ovoz/taran0.wav"), preload("res://ovoz/taran1.wav")],
	"manjaniq": [preload("res://ovoz/manjaniq0.wav")],
	"momaqaldiroq": [preload("res://ovoz/momaqaldiroq0.wav"), preload("res://ovoz/momaqaldiroq1.wav"), preload("res://ovoz/momaqaldiroq2.wav")],
	"eshik": [preload("res://ovoz/eshik0.wav"), preload("res://ovoz/eshik1.wav")],
	"eshyop": [preload("res://ovoz/eshyop0.wav"), preload("res://ovoz/eshyop1.wav")],
	"o": [preload("res://ovoz/o0.wav"), preload("res://ovoz/o1.wav"), preload("res://ovoz/o2.wav"), preload("res://ovoz/o3.wav")],
	"t": [preload("res://ovoz/t0.wav"), preload("res://ovoz/t1.wav"), preload("res://ovoz/t2.wav"), preload("res://ovoz/t3.wav"), preload("res://ovoz/t4.wav")],
	"qt": [preload("res://ovoz/qt0.wav"), preload("res://ovoz/qt1.wav"), preload("res://ovoz/qt2.wav")],
	"qg": [preload("res://ovoz/qg0.wav"), preload("res://ovoz/qg1.wav"), preload("res://ovoz/qg2.wav")],
	"qy": [preload("res://ovoz/qy0.wav"), preload("res://ovoz/qy1.wav"), preload("res://ovoz/qy2.wav"), preload("res://ovoz/qy3.wav")],
	"tanga": [preload("res://ovoz/tanga0.wav"), preload("res://ovoz/tanga1.wav")],
	"sandon": [preload("res://ovoz/sandon0.wav"), preload("res://ovoz/sandon1.wav"), preload("res://ovoz/sandon2.wav")],
	"xoroz": [preload("res://ovoz/xoroz0.wav"), preload("res://ovoz/xoroz1.wav")],
	"qoy": [preload("res://ovoz/qoy0.wav"), preload("res://ovoz/qoy1.wav")],
	"qinol": [preload("res://ovoz/qinol0.wav"), preload("res://ovoz/qinol1.wav")], "qinsol": [preload("res://ovoz/qinsol0.wav"), preload("res://ovoz/qinsol1.wav")],
	"muhr": preload("res://ovoz/muhr.wav"), "bosish": preload("res://ovoz/bosish.wav"), "olqish": preload("res://ovoz/olqish.wav"), "zal": preload("res://ovoz/zal.wav"),
	"yomgir": preload("res://ovoz/yomgir.ogg"), "daryo": preload("res://ovoz/daryo.ogg"), "favvora": preload("res://ovoz/favvora.ogg"), "olomon": preload("res://ovoz/olomon.ogg"), "bozor": preload("res://ovoz/bozor.ogg"),
	"kuy1": preload("res://ovoz/kuy1.ogg"), "kuy2": preload("res://ovoz/kuy2.ogg"), "kuy_tun": preload("res://ovoz/kuy_tun.ogg"), "dasht": preload("res://ovoz/dasht.ogg"), "yurish": preload("res://ovoz/yurish.ogg"), "kunduz": preload("res://ovoz/kunduz.ogg"), "tun": preload("res://ovoz/tun.ogg"), "gulxan": preload("res://ovoz/gulxan.ogg"),
}
const DAVOMIY := ["yomgir", "daryo", "olomon", "bozor", "kuy1", "kuy2", "kuy_tun", "dasht", "yurish", "kunduz", "tun", "gulxan", "favvora", "zal"]
const MUSIQA := ["kuy1", "kuy2", "kuy_tun", "dasht", "yurish"] # dasht: jang va safar, yurish: menyu, saroy, reja, g'alaba
const ZARB := [[0.0, 0.25, 0.5, 0.75], [0.0, 0.5], [0.0, 0.25, 0.375, 0.938]] # tuyoq yerga tegadigan fazalar: qadam, yo'rtish, chopish (shader/jangchi.gdshader)
static var bu: Node
var hovuz: Array[AudioStreamPlayer] = []
var hovuz3: Array[AudioStreamPlayer3D] = [] # joyi bor ovozlar: uzoqdagisi past va bo'g'iq, o'ngdagisi o'ngdan eshitiladi
var oxirgi := {} # ovoz nomi -> [variant, vaqt]
var davomiy := {}
var maqsad := {} # davomiy ovozning istalgan kuchi
var hozir := {}
var kuy := 0.0 # sayohat kuyi kuchi: qaysi kuy va qachon jim turishni o'zi hal qiladi
var dam := 0.0 # kuylar orasidagi jimlik, soniya
var kuy_n := "" # hozir chalinayotgan kuy, bo'sh: jimlik
var kuylar: Array = [] # kunduzi navbat bilan chalinadiganlari
var sanoq := 0
var kuy_t := 0.0
var gapir: AudioStreamPlayer
var navbat: Array = []
var _i := 0
var _i3 := 0

func _ready() -> void:
	bu = self
	process_mode = PROCESS_MODE_ALWAYS # suhbat oynasida o'yin to'xtaydi, ovoz emas
	AudioServer.add_bus_effect(0, AudioEffectHardLimiter.new()) # gavjum jangda ovozlar yig'indisi xirillamasin
	for i in 20:
		hovuz.append(AudioStreamPlayer.new())
		add_child(hovuz[i])
	for i in 18:
		var p := AudioStreamPlayer3D.new()
		p.unit_size = 9.0
		p.max_distance = 170.0
		p.attenuation_filter_cutoff_hz = 3200.0
		p.area_mask = 0
		p.panning_strength = 0.7
		add_child(p)
		hovuz3.append(p)
	for n: String in DAVOMIY:
		var p := AudioStreamPlayer.new()
		if F[n] is AudioStreamWAV:
			F[n].loop_mode = AudioStreamWAV.LOOP_FORWARD
			F[n].loop_end = F[n].data.size() / 2 # 16 bit mono
		else: F[n].loop = true
		p.stream = F[n]
		add_child(p)
		davomiy[n] = p
		maqsad[n] = 0.0
		hozir[n] = 0.0
	gapir = AudioStreamPlayer.new()
	add_child(gapir)

func _process(dt: float) -> void: # ovozlar bir-biriga silliq almashadi
	if kuy > 0.0:
		kuy_t -= dt
		if kuy_t < 0.0:
			var tunmi: bool = H.s.soat < 5.0 or H.s.soat > 20.0
			if kuy_n != "" and dam > 0.0:
				kuy_n = ""
				kuy_t = dam * randf_range(0.7, 1.3)
			else:
				kuy_n = "kuy_tun" if tunmi else kuylar[sanoq % kuylar.size()]
				if not tunmi: sanoq += 1
				kuy_t = maxf(44.0 if dam > 0.0 else 88.0, F[kuy_n].get_length() - 1.0) # uzun musiqa oxirigacha chalinadi
		for n: String in MUSIQA: maqsad[n] = kuy if n == kuy_n else 0.0
	if gapir.playing: pass
	elif navbat.size():
		var q: Array = navbat.pop_front()
		gapir.stream = q[0]
		gapir.volume_db = linear_to_db(q[1])
		gapir.pitch_scale = q[2]
		gapir.play()
	for n: String in davomiy:
		var k: float = maqsad[n] * (H.s.musiqa * (0.4 if gapir.playing else 1.0) if n in MUSIQA else H.s.ovoz)
		hozir[n] = move_toward(hozir[n], k, dt * 0.45)
		var p: AudioStreamPlayer = davomiy[n]
		if hozir[n] < 0.01: p.stop()
		else:
			p.volume_db = linear_to_db(hozir[n])
			if not p.playing: p.play()

static func _ol(n: String, zich: float) -> AudioStream: # shu nomdagi keyingi variant; zich soniya ichida yana so'ralsa null
	var h: Array = bu.oxirgi.get(n, [-1, -1000])
	var t := Time.get_ticks_msec()
	if t - h[1] < zich * 1000.0: return null
	var k: int = h[0]
	if F[n] is Array and F[n].size() > 1: k = (k + 1 + randi() % (F[n].size() - 1)) % F[n].size() if k >= 0 else randi() % F[n].size()
	else: k = 0
	bu.oxirgi[n] = [k, t]
	return F[n][k] if F[n] is Array else F[n]

static func chal(n: String, kuch := 1.0, baland := 1.0) -> void:
	var k: float = kuch * H.s.ovoz
	var o := _ol(n, 0.0) if k >= 0.02 else null
	if not o: return
	var p: AudioStreamPlayer = bu.hovuz[bu._i]
	bu._i = (bu._i + 1) % bu.hovuz.size()
	p.stream = o
	p.volume_db = linear_to_db(k)
	p.pitch_scale = baland * randf_range(0.95, 1.06)
	p.play()

static func joyda(n: String, q: Vector3, kuch := 1.0, baland := 1.0, zich := 0.05) -> void: # dunyodagi nuqtadan chiqqan ovoz; zich: gavjum jangda bir xil ovozlar ustma-ust tushmasin
	var k: float = kuch * H.s.ovoz
	var o := _ol(n, zich) if k >= 0.02 else null
	if not o: return
	var p: AudioStreamPlayer3D = bu.hovuz3[bu._i3]
	bu._i3 = (bu._i3 + 1) % bu.hovuz3.size()
	p.stream = o
	p.position = q
	p.volume_db = linear_to_db(k)
	p.pitch_scale = baland * randf_range(0.94, 1.07)
	p.play()

static func tuyoq(f0: float, f1: float, v: float, otloq: bool, kuch: float) -> void: # f0..f1 orasida yerga tekkan har tuyoq alohida eshitiladi
	if v < 0.4 or kuch < 0.02: return
	for z: float in ZARB[0 if v < 3.9 else (1 if v < 8.2 else 2)]:
		if fposmod(z - f0, 1.0) < fposmod(f1 - f0, 1.0):
			chal("o" if otloq else "t", kuch * clampf(0.35 + v * 0.045, 0.0, 1.0) * randf_range(0.75, 1.0), randf_range(0.94, 1.08))

static func fon(n: String, kuch: float) -> void: bu.maqsad[n] = kuch

static func fonlar(d: Dictionary) -> void: # "kuy": navbatma-navbat kuylar kuchi, "kuylar": qaysilari, "dam": ular orasidagi jimlik
	for n: String in DAVOMIY: bu.maqsad[n] = d.get(n, 0.0)
	bu.dam = d.get("dam", 0.0)
	bu.kuylar = d.get("kuylar", ["dasht", "kuy1", "kuy2"])
	if bu.kuy <= 0.0 or (bu.dam <= 0.0 and bu.kuy_n == "") or bu.kuy_n not in bu.kuylar + ["", "kuy_tun"]: # joy almashdi: yangisi darrov boshlanadi
		bu.kuy_t = 0.0
		bu.kuy_n = ""
		for i in bu.kuylar.size(): if bu.hozir[bu.kuylar[i]] > 0.05: bu.sanoq = i # chalinayotgani uzilmasin
	bu.kuy = d.get("kuy", 0.0)
	if bu.kuy <= 0.0: bu.kuy_n = ""

# Kim: savdogar, chopon, soqchi, temur. Ovoz fayli matnning o'zidan topiladi (asbob/gap.py); yo'q bo'lsa jim
static func gap(kim: String, matnlar: Array, kuch := 1.0, baland := 1.0) -> void:
	var k: float = minf(1.0, kuch * 1.25) * H.s.ovoz
	if k < 0.03: return
	bu.navbat.clear()
	bu.gapir.stop()
	for m: String in matnlar:
		var f := "res://ovoz/g/%s.mp3" % (kim + m).md5_text().left(12)
		if ResourceLoader.exists(f): bu.navbat.append([load(f), k, baland])
