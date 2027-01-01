extends Control
# Tugmalar joyi: barmoq bilan suriladi, kattalashtiriladi, chap qo'lga o'giriladi. Jangda ham, yo'lda ham shu tartib (kod/hud.gd _moslash)
const H = preload("res://kod/holat.gd")
const Ui = preload("res://kod/ui.gd")
const T := {"qilich": [0.0, 0.0, 80.0, "Zarba / Yeldirish"], "kamon": [178.0, 172.0, 54.0, "Kamon"], "qalqon": [134.0, 172.0, 54.0, "Qalqon"], "sakra": [90.0, 172.0, 46.0, "Sakrash"], "ot": [118.0, 300.0, 42.0, "Ot"]}
var tut := "" # barmoq ostidagi tugma

static func och(ota: Node) -> void:
	var t = load("res://kod/tugma_sozla.gd").new()
	t.process_mode = Node.PROCESS_MODE_ALWAYS
	ota.add_child(t)

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_to_group("oyna")
	var q := Ui.qator(10)
	q.set_anchors_and_offsets_preset(PRESET_CENTER_TOP, PRESET_MODE_MINSIZE, 30)
	q.grow_horizontal = GROW_DIRECTION_BOTH
	add_child(q)
	for x: Array in [["Kattaroq", func(): _katta(0.08)], ["Kichikroq", func(): _katta(-0.08)], ["Chap qo'l", func(): H.s.chapaqay = not H.s.chapaqay], ["Asliga", func(): H.s.merge({"tugma": {}, "tugma_k": 1.0, "chapaqay": false}, true)], ["Tayyor", func():
		H.saqla()
		queue_free()]]: q.add_child(Ui.tugma(x[0], func():
			x[1].call()
			queue_redraw(), 170))

func _katta(n: float) -> void: H.s.tugma_k = clampf(H.s.tugma_k + n, 0.76, 1.32)

func joyi(n: String) -> Vector2:
	var t: Array = H.s.tugma.get(n, [0, 0])
	var p: Vector2 = Vector2(size.x - 128, size.y - 122) + Vector2.from_angle(-deg_to_rad(T[n][0])) * T[n][1] + Vector2(t[0], t[1])
	return Vector2(size.x - p.x, p.y) if H.s.chapaqay else p

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton: # barmoq ham sichqoncha bo'lib keladi
		tut = ""
		if e.pressed: for n: String in T: if e.position.distance_to(joyi(n)) < T[n][2] * H.s.tugma_k * 1.1: tut = n
	elif e is InputEventMouseMotion and tut: sur(tut, e.position)
	accept_event()

func sur(n: String, p: Vector2) -> void: # ekranning pastki yarmidan chiqib ketmaydi
	var eski := joyi(n)
	var r: float = T[n][2] * H.s.tugma_k
	p = p.clamp(Vector2(r, size.y * 0.42 + r), size - Vector2(r, r))
	var t: Array = H.s.tugma.get(n, [0, 0])
	H.s.tugma[n] = [t[0] + (p.x - eski.x) * (-1.0 if H.s.chapaqay else 1.0), t[1] + p.y - eski.y]
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0.01, 0.04, 0.8))
	draw_string(Ui.MATN, Vector2(0, 150), "Tugmani barmoq bilan ushlab, qulay joyga suring", HORIZONTAL_ALIGNMENT_CENTER, size.x, 24, Ui.QOGOZ)
	var jm := Vector2(size.x - 150 if H.s.chapaqay else 150.0, size.y - 140)
	draw_circle(jm, 78, Color(0.1, 0.16, 0.3, 0.6))
	draw_circle(jm, 32, Color(Ui.OLTIN, 0.6))
	for n: String in T:
		var p := joyi(n)
		var r: float = T[n][2] * H.s.tugma_k
		draw_circle(p, r, Color(0.5, 0.36, 0.1, 0.9) if n == tut else Color(0.07, 0.13, 0.28, 0.95))
		draw_arc(p, r, 0, TAU, 40, Ui.OLTIN, 3.0, true)
		draw_string(Ui.MATN, p + Vector2(-90, 6), T[n][3], HORIZONTAL_ALIGNMENT_CENTER, 180, 17, Ui.QOGOZ)
