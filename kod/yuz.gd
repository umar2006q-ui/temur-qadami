extends RefCounted
# Yaqindan ko'rinadigan to'rtta yuz: lab-sinxron (malumot/lab.json, asbob/lab.py), hissiyot, nigoh, bosh qimirlashi. Hisobi shader/odam.gdshader (mv, mx, mb)
const O = preload("res://kod/ovoz.gd")
enum {YUML, YUMR, KAT, QIS, QOSHP, QOSHI, QOSHT, BURUN, KULL, KULR, GAM, JAG, IYAK, LAB, FV, OO, UU, II, SH, SS, TIL, TILORQ, KOZX, KOZY, NAFAS, USTLAB, OSTLAB, YON} # tartibi: asbob/odam/mimika.py KANAL
const TOVUSH := {"_": {}, "a": {JAG: 0.55}, "e": {JAG: 0.4, II: 0.35}, "i": {JAG: 0.18, II: 0.6}, "o": {JAG: 0.42, OO: 0.8}, "w": {JAG: 0.18, UU: 0.65}, "u": {JAG: 0.1, UU: 0.9}, "m": {LAB: 1.0}, "f": {FV: 1.0},
	"t": {JAG: 0.16, TIL: 0.8}, "r": {JAG: 0.24, TIL: 0.5}, "s": {JAG: 0.06, SS: 0.9}, "x": {JAG: 0.1, SH: 0.9}, "k": {JAG: 0.24, TILORQ: 0.8}, "h": {JAG: 0.32}, "y": {JAG: 0.12, II: 0.5}}
const HISS := {"tinch": {}, "jiddiy": {QOSHP: 0.35, IYAK: 0.2}, "jahl": {QOSHP: 0.95, QIS: 0.35, BURUN: 0.3, IYAK: 0.25}, "quvonch": {KULL: 0.6, KULR: 0.6, QIS: 0.25}, "gam": {QOSHI: 0.9, GAM: 0.6}, "hayrat": {QOSHT: 0.9, KAT: 0.6, JAG: 0.12},
	"qorquv": {QOSHI: 0.7, QOSHT: 0.5, KAT: 0.8, GAM: 0.25}, "ogriq": {QOSHP: 0.7, QOSHI: 0.5, QIS: 0.8, GAM: 0.4}, "shubha": {QOSHP: 0.45, QIS: 0.4, YON: 0.3}, "gurur": {QOSHT: 0.2, KULL: 0.18, KULR: 0.18, IYAK: 0.3}}
const HARF := {"a": "a", "e": "e", "i": "i", "o": "o", "u": "u", "b": "m", "p": "m", "m": "m", "f": "f", "v": "f", "w": "f", "t": "t", "d": "t", "n": "t", "l": "t", "r": "r", "s": "s", "z": "s", "c": "x", "j": "x", "k": "k", "g": "k", "q": "k", "x": "k", "h": "h", "y": "y"}
static var lab := {}

var jch: Node3D
var kishi: Array = [] # {kalit, xos, hiss, tomon, k: 28 kuch, b: bosh, faza, matn: ["tovushlar", boshi, tezligi]}
var _ozgardi := {} # materiali tozalanishi kerak bo'lganlar

func _init(j: Node3D) -> void:
	jch = j
	if lab.is_empty(): lab = JSON.parse_string(FileAccess.get_file_as_string("res://malumot/lab.json"))

static func tovushlar(m: String) -> String: # ovozi yo'q gap uchun: harflardan og'iz shakllari
	m = m.to_lower().replace("‘", "'").replace("ʻ", "'").replace("’", "'")
	var r := ""
	var i := 0
	while i < m.length():
		var d := m.substr(i, 2)
		if d == "o'" or d == "g'" or d == "sh" or d == "ch":
			r += {"o'": "w", "g'": "k", "sh": "x", "ch": "x"}[d]
			i += 1
		elif HARF.has(m[i]): r += HARF[m[i]]
		elif m[i] in ",.!?:;—": r += "___"
		i += 1
	return r

func qoy(l: Array) -> void: # l: [[tur kaliti, xos], ...], ko'pi bilan 4 kishi. Shu odamlarning yuzi endi shu yerdan boshqariladi
	kishi = l.slice(0, 4).map(func(x: Array) -> Dictionary:
		var k := PackedFloat32Array()
		k.resize(28)
		return {"mat": jch.mat[jch.kim(x[0], x[1])], "xos": x[1], "hiss": "tinch", "tomon": Vector2.ZERO, "k": k, "b": Vector3.ZERO, "faza": randf() * 9.0, "gap": false, "matn": "", "t": 0.0})
	for m: ShaderMaterial in _ozgardi: m.set_shader_parameter("mx", Vector4(-1, -1, -1, -1))
	_ozgardi.clear()
	for q in kishi: _ozgardi[q.mat] = true

func gapir(i: int, matn: String, hiss := "") -> void: # shu kishi gapiradi, qolganlar tinglaydi
	for j in kishi.size(): kishi[j].gap = j == i
	if i < 0 or i >= kishi.size(): return
	kishi[i].matn = tovushlar(matn)
	kishi[i].t = 0.0
	if hiss: kishi[i].hiss = hiss

static func ovoz_lab(nom: String, t: float) -> Dictionary: # yozuvning t soniyasida og'iz: qo'shni tovushlar bir-biriga silliq o'tadi
	var y: Array = lab[nom]
	var q: Array = y[2]
	var u := t * 100.0 + 4.0 # lab tovushdan 40 ms oldin shakl oladi
	var i := q.bsearch(u, false) - 1
	if i < 0 or t * 1000.0 > float(y[0]): return {}
	var ol: Dictionary = TOVUSH[y[1][i]]
	var ke: Dictionary = TOVUSH[y[1][i + 1]] if i + 1 < q.size() else {}
	var w := smoothstep(0.45, 1.0, (u - q[i]) / maxf(1.0, (q[i + 1] if i + 1 < q.size() else y[0] / 10.0) - q[i]))
	var kuch := 0.65 + 0.05 * float(y[3][i])
	var r := {}
	for k: int in ol: r[k] = ol[k] * (1.0 - w) * (1.0 if k == LAB or k == FV else kuch)
	for k: int in ke: r[k] = r.get(k, 0.0) + ke[k] * w * (1.0 if k == LAB or k == FV else kuch)
	return r

func ogiz(q: Dictionary, dt: float) -> Dictionary:
	var p: AudioStreamPlayer = O.bu.gapir if O.bu else null
	if p and p.playing and p.stream and lab.has(p.stream.resource_path.get_file().get_basename()):
		q.matn = ""
		return ovoz_lab(p.stream.resource_path.get_file().get_basename(), p.get_playback_position())
	if q.matn == "": return {}
	q.t += dt * 12.5 # soniyasiga shuncha tovush
	if int(q.t) >= q.matn.length():
		q.matn = ""
		return {}
	return TOVUSH[q.matn[int(q.t)]]

func yur(dt: float) -> void: # har kadrda bir marta
	if kishi.is_empty(): return
	var mv := PackedVector4Array()
	mv.resize(28)
	var mb := PackedVector3Array()
	mb.resize(4)
	var mx := Vector4(-1, -1, -1, -1)
	for i in kishi.size():
		var q: Dictionary = kishi[i]
		q.faza += dt
		var f: float = q.faza
		var og: Dictionary = ogiz(q, dt) if q.gap else {}
		var h: Dictionary = HISS[q.hiss]
		var kp := fposmod(f, 3.7) # ko'z qisish
		var yum := smoothstep(0.0, 0.06, kp) * smoothstep(0.18, 0.09, kp)
		var qadam := floorf(f * 0.7)
		for c in 28:
			var m: float = og.get(c, 0.0) + h.get(c, 0.0) * (0.55 if q.gap and c in [KULL, KULR, GAM, IYAK] else 1.0)
			if c < 2: m = maxf(m, yum)
			elif c == KOZX: m = q.tomon.x + (fposmod(sin(qadam * 12.9) * 43758.5, 1.0) - 0.5) * 0.16
			elif c == KOZY: m = q.tomon.y + (fposmod(sin(qadam * 78.2) * 43758.5, 1.0) - 0.5) * 0.08
			elif c == NAFAS: m = 0.5 + 0.5 * sin(f * 1.6)
			q.k[c] = m if c < 2 else lerpf(q.k[c], m, 1.0 - exp(-dt * (26.0 if c in [KOZX, KOZY] or c >= JAG and c <= TILORQ else 6.0)))
			mv[c][i] = q.k[c]
		# gapirganda bosh gap ohangi bilan qimirlaydi, tinglovchi ahyonda bosh irg'aydi
		var b := Vector3(0.05 * sin(f * 2.3) + 0.03 * sin(f * 5.1), 0.05 * sin(f * 1.3), 0.03 * sin(f * 1.7)) if q.gap and og else Vector3(-0.09 * maxf(0.0, sin(f * 5.0)) * smoothstep(0.8, 0.95, sin(f * 0.6)), 0.02 * sin(f * 0.5), 0.0)
		q.b = q.b.lerp(b, 1.0 - exp(-7.0 * dt))
		mb[i] = q.b
		mx[i] = q.xos
	for m: ShaderMaterial in _ozgardi:
		m.set_shader_parameter("mv", mv)
		m.set_shader_parameter("mx", mx)
		m.set_shader_parameter("mb", mb)
		if jch.zirh and m == jch.mat.temur: # dubulg'a bosh bilan birga buriladi
			jch.mat.zirh.set_shader_parameter("mx", mx)
			jch.mat.zirh.set_shader_parameter("mb", mb)
