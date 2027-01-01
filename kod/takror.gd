extends Node
# Jangni qayta ko'rish: har 0,25 soniyada hamma askarning o'rni yozib boriladi, jangdan keyin uch barobar tezlikda aylanma kamerada ko'rsatiladi.
# shortcut: devor va binolar jang oxiridagi holatida turadi, o'qlar ko'rinmaydi; kerak bo'lsa ular ham yoziladi.
const Ui = preload("res://kod/ui.gd")
const QAD := 0.25
const N := 6 # x, z, balandlik, yo'nalish, zarba, yiqilish
const KOP := 1200 # 5 daqiqa
var j: Node3D # jang.gd
var k: Array[PackedFloat32Array] = [] # oxirgi o'rin - Temur
var t := 0.0
var fz := PackedFloat32Array()
var mar := Vector2.ZERO
var ui: Control
var chiziq: ProgressBar

func yoz(dt: float) -> void:
	t -= dt
	if t > 0.0 or k.size() >= KOP: return
	t = QAD
	var b := PackedFloat32Array()
	b.resize((j.hamma.size() + 1) * N)
	var i := N
	for a in j.hamma:
		b[i] = a.p.x
		b[i + 1] = a.p.y
		b[i + 2] = a.h
		b[i + 3] = a.yon
		b[i + 4] = a.zarba + a.usl if a.zarba > 0.0 else 0.0
		b[i + 5] = 9.0 if a.ketdi else a.olim
		i += N
	b[0] = j.tp.x # Temur birinchi: askarlar soni jangda ko'payishi mumkin
	b[1] = j.tp.y
	b[2] = j.tdevh + j.th
	b[3] = j.tyon
	b[4] = j.tzarba + j.tusl if j.tzarba > 0.0 else 0.0
	b[5] = j.tolim
	k.append(b)

func och(natija: Control) -> void:
	natija.hide()
	j.kut()
	j.set_process(false)
	t = 0.0
	mar = Vector2(k[0][0], k[0][1])
	fz.resize(j.hamma.size() + 1)
	ui = Ui.ildiz(self)
	chiziq = ProgressBar.new()
	chiziq.show_percentage = false
	chiziq.max_value = k.size() - 1
	chiziq.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE, Control.PRESET_MODE_MINSIZE, 24)
	chiziq.custom_minimum_size.y = 10
	chiziq.offset_top = -34
	ui.add_child(chiziq)
	var b := Ui.tugma("Yopish", func():
		ui.get_parent().queue_free()
		ui = null
		natija.show()
		j.set_process(true), 190)
	b.position = Vector2(28, 28)
	ui.add_child(b)
	set_process(true)

func _ready() -> void: set_process(false)

func _process(dt: float) -> void:
	if not ui: return set_process(false)
	t = fmod(t + dt * 3.0 / QAD, maxf(1.0, k.size() - 1.0))
	chiziq.value = t
	var A := k[int(t)]
	var B := k[mini(int(t) + 1, k.size() - 1)]
	var u := fmod(t, 1.0)
	var om := Vector2.ZERO # jang qizigan joy
	var on := 0.0
	for i in range(0, A.size(), N): if A[i + 4] > 0.0 and A[i + 5] < 0.0:
		om += Vector2(A[i], A[i + 1])
		on += 1.0
	mar = mar.lerp(om / on if on else Vector2(A[0], A[1]), minf(1.0, dt * 0.9))
	var ay := Time.get_ticks_msec() * 0.00012
	var kp := mar + Vector2.from_angle(ay) * 26.0
	if j.qm: kp = j.qm.tosiq(mar, kp)
	j.kam.position = j.kam.position.lerp(Vector3(kp.x, maxf(j.yer.bal(mar.x, mar.y) + 11.0, j.yer.bal(kp.x, kp.y) + 4.0), kp.y), minf(1.0, dt * 2.0))
	j.kam.look_at(Vector3(mar.x, j.yer.bal(mar.x, mar.y) + 1.0, mar.y))
	j.kam.fov = 55.0
	j.jch.boshla(j.kam)
	for i in mini(A.size(), B.size()) / N:
		var o := i * N
		if A[o + 5] > 8.0: continue
		var p := Vector2(A[o], A[o + 1])
		var q := Vector2(B[o], B[o + 1])
		if p.distance_squared_to(q) > 36.0: q = p # yangi chiqqan to'ldiruvchi
		var v := p.distance_to(q) / QAD
		p = p.lerp(q, u)
		var a = j.hamma[i - 1] if i else null
		var pi: bool = a.piyoda if a else j.tpiy
		fz[i] = fmod(fz[i] + dt * 3.0 * (j.Jangchilar.odam(v) if pi else j.Jangchilar.qadam(v)), 64.0)
		var uz := p.distance_to(Vector2(j.kam.position.x, j.kam.position.z))
		var z := A[o + 4]
		if z > 0.0 and B[o + 4] > z: z = lerpf(z, B[o + 4], u)
		j.jch.chiz(a.kal if a else (j.tkalp if pi else j.tkal), j.Jangchilar.daraja(uz) if a else j.Jangchilar.temur_d(uz), p.x, j.yer.bal(p.x, p.y) + lerpf(A[o + 2], B[o + 2], u) + (j.qm.tepa(p) if j.qm and A[o + 2] < 0.5 else 0.0), p.y, lerp_angle(A[o + 3], B[o + 3], u), a.olcham if a else 1.03, 0.0, 0.0,
			a.rang if a else 1.0, fz[i], minf(1.0, v / (4.4 if pi else 7.5)), z, maxf(0.0, lerpf(A[o + 5], B[o + 5], u) if B[o + 5] < 8.0 else A[o + 5]))
	j.jch.tugat()
