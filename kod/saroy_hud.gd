extends "res://kod/hud.gd"
# Saroy ichida yurish tugmalari va xonalar rejasi
var reja := false

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	add_child(qatlam)

func _joylar() -> Dictionary:
	var w := size.x
	var h := size.y
	var r := {"chop": [Vector2(w - 128, h - 122), 76.0], "reja": [Vector2(w - 60, 60), 40.0], "uy": [Vector2(w - 158, 60), 40.0]}
	if j.yaqin or j.yaqin_ish: r["ish"] = _yoy(134, 190, 58)
	return r

func _kalit() -> Array: return [_tugma.keys(), bosilgan.values(), j.chop, size, j.yaqin.get("nom", ""), j.yaqin_ish]
func _olcham() -> float: return minf((size.y - 150.0) / 142.0, 4.6)
func _joyi(p: Vector2) -> Vector2: return Vector2(size.x / 2 - 7.0 * _olcham(), 105.0) + (p + Vector2(0, 74)) * _olcham()

func _input(e: InputEvent) -> void:
	if reja and is_visible_in_tree() and e is InputEventScreenTouch and e.pressed: # rejadan xona tanlansa, o'sha yerga tez o'tadi
		var p: Vector2 = get_global_transform_with_canvas().affine_inverse() * e.position
		reja = false
		for n: String in j.Bino.XONA.keys() + j.Bino.OCHIQ.keys():
			var x: Array = j.Bino.XONA.get(n, j.Bino.OCHIQ.get(n))
			var r := Rect2(_joyi(x[1].position), x[1].size * _olcham())
			if not r.has_point(p) or n == "hovli" and Rect2(_joyi(Vector2(-11, -46)), Vector2(22, 25.5) * _olcham()).has_point(p): continue
			j.tp = {"zal": Vector2(0, -24), "ziyofat": Vector2(14.2, -31), "xobgoh": Vector2(-13.6, -31), "hovli": Vector2(0, 16), "yolak": Vector2(0, 40), "bog": Vector2(22, -40), "maydon": Vector2(0, 56)}.get(n, Vector2(signf(x[1].position.x) * 22.4, x[1].get_center().y))
			j.kyon = {"xobgoh": PI / 2, "ziyofat": -PI / 2, "maydon": PI}.get(n, 0.0 if n in ["zal", "hovli", "yolak", "bog"] else -signf(x[1].position.x) * PI / 2)
			j.tyon = j.kyon
			j.kqis = 1.0
			break
		get_viewport().set_input_as_handled()
		return
	super(e)
	if e is InputEventScreenTouch and e.pressed and bosilgan.has(e.index):
		match bosilgan[e.index]:
			"chop": j.chop = not j.chop
			"ish":
				bosilgan.erase(e.index)
				j.bajar()
			"uy":
				bosilgan.erase(e.index)
				j.orqaga()
			"reja":
				bosilgan.erase(e.index)
				reja = true

func _belgi(c: CanvasItem, n: String, m: Vector2, r: float) -> void:
	match n:
		"chop":
			if j.chop: c.draw_circle(m, r - 4.0, Color(0.5, 0.36, 0.1, 0.8))
			for x: float in [-0.35, 0.0, 0.35]: _chiziq(c, m, r, [Vector2(x - 0.18, -0.35), Vector2(x + 0.14, 0), Vector2(x - 0.18, 0.35)], Ui.QOGOZ, 6.0)
			_yoz(c, m + Vector2(0, r + 20), "Yugurish", 18, Ui.QOGOZ)
		"reja":
			_chiziq(c, m, r, [Vector2(-0.45, -0.45), Vector2(0.45, -0.45), Vector2(0.45, 0.45), Vector2(-0.45, 0.45), Vector2(-0.45, -0.45)], Ui.QOGOZ, 3.0)
			_chiziq(c, m, r, [Vector2(-0.1, -0.45), Vector2(-0.1, 0.1), Vector2(0.45, 0.1)], Ui.OLTIN, 3.0)
			_yoz(c, m + Vector2(0, r + 20), "Reja", 18, Ui.QOGOZ)
		"uy":
			_chiziq(c, m, r, [Vector2(-0.5, 0.4), Vector2(-0.42, -0.05), Vector2(0, -0.45), Vector2(0.42, -0.05), Vector2(0.5, 0.4), Vector2(-0.5, 0.4)])
			_yoz(c, m + Vector2(0, r + 20), "Chiqish", 18, Ui.QOGOZ)
		"ish":
			_chiziq(c, m, r, [Vector2(-0.5, -0.38), Vector2(0.5, -0.38), Vector2(0.5, 0.18), Vector2(0.0, 0.18), Vector2(-0.24, 0.45), Vector2(-0.24, 0.18), Vector2(-0.5, 0.18), Vector2(-0.5, -0.38)] if j.yaqin and (not j.yaqin_ish or j.yaqin.p.distance_to(j.tp) < j.yaqin_ish[1].distance_to(j.tp)) else [Vector2(-0.3, -0.1), Vector2(-0.3, 0.45), Vector2(0.35, 0.45), Vector2(0.42, -0.05), Vector2(0.0, -0.1), Vector2(0.0, -0.5), Vector2(-0.12, -0.5), Vector2(-0.12, 0.1)], Ui.OLTIN, 5.0)

func _draw() -> void:
	var w := size.x
	if reja: return _reja()
	_joystik()
	draw_rect(Rect2(w / 2 - 230, 4, 460, 70), Color(0.03, 0.06, 0.14, 0.72)) # koshin ustida ham o'qiladi
	draw_line(Vector2(w / 2 - 230, 74), Vector2(w / 2 + 230, 74), Color(Ui.OLTIN, 0.8), 2.0)
	_yoz(self, Vector2(w / 2, 36), j.bino.nomi(j.xona), 28, Ui.OLTIN, Ui.SARLAVHA)
	_yoz(self, Vector2(w / 2, 64), "%d-kun  %02d:%02d    Qo'shin %d    Oltin %d" % [H.s.kun, int(H.s.soat), int(fmod(H.s.soat, 1.0) * 6.0) * 10, H.jami(), H.s.oltin], 20, Ui.QOGOZ)
	if "ish" in _tugma:
		var o: bool = j.yaqin and (not j.yaqin_ish or j.yaqin.p.distance_to(j.tp) < j.yaqin_ish[1].distance_to(j.tp))
		_yoz(self, _tugma.ish[0] - Vector2(0, 76), j.yaqin.nom if o else j.yaqin_ish[2], 22, Ui.QOGOZ)
	var k: Camera3D = j.kam
	var band: Array[Rect2] = [] # ismlar bir-birining ustiga tushmasin: yaqinrog'iniki qoladi
	var tart: Array = j.odam.duplicate()
	tart.sort_custom(func(a, b): return a.p.distance_squared_to(j.tp) < b.p.distance_squared_to(j.tp))
	for o: Dictionary in tart: # yaqindagi odamlar ismi
		var uz: float = o.p.distance_to(j.tp)
		if uz > 7.0 or o.kim in ["soqchi", "xizmatkor", "kanizak"]: continue
		var p := Vector3(o.p.x, o.h + (1.45 if o.amal == "otir" else 2.05), o.p.y)
		if k.is_position_behind(p): continue
		var e: Vector2 = get_global_transform_with_canvas().affine_inverse() * k.unproject_position(p)
		var en := Ui.MATN.get_string_size(o.nom, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
		var qut := Rect2(e.x - en / 2.0, e.y - 17.0, en, 22.0).grow(4.0)
		if band.any(func(b): return b.intersects(qut)): continue
		band.append(qut)
		_yoz(self, e, o.nom, 17, Color(Ui.QOGOZ, clampf((7.0 - uz) * 0.5, 0.0, 1.0)))
	_xabarlar()

func _reja() -> void: # saroy rejasi: xonaga bosilsa, o'sha yerga o'tadi
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.04, 0.1, 0.88))
	_yoz(self, Vector2(size.x / 2, 48), "SAROY REJASI", 32, Ui.OLTIN, Ui.SARLAVHA)
	_yoz(self, Vector2(size.x / 2, 78), "Xonani bossangiz, o'sha yerga borasiz", 19, Ui.QOGOZ)
	var m := _olcham()
	for n: String in j.Bino.OCHIQ.keys() + j.Bino.XONA.keys():
		var x: Array = j.Bino.XONA.get(n, j.Bino.OCHIQ.get(n))
		var r := Rect2(_joyi(x[1].position), x[1].size * m)
		draw_rect(r, Color(0.10, 0.2, 0.42, 0.95) if j.Bino.XONA.has(n) else Color(0.16, 0.24, 0.2, 0.9))
		draw_rect(r, Ui.OLTIN if n != j.xona else Color(1, 1, 1), false, 2.0 if n != j.xona else 4.0)
	draw_rect(Rect2(_joyi(j.Bino.HOVUZ.position), j.Bino.HOVUZ.size * m), Color(0.1, 0.45, 0.55))
	for n: String in j.Bino.OCHIQ.keys() + j.Bino.XONA.keys(): # yozuvlar: yon xonalarniki tashqarida
		var x: Array = j.Bino.XONA.get(n, j.Bino.OCHIQ.get(n))
		var r := Rect2(_joyi(x[1].position), x[1].size * m)
		var f := Ui.MATN
		var en := f.get_string_size(x[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x
		var p := r.get_center() + Vector2(0, 7)
		if n in ["devon", "xazina", "qurol", "xobgoh"]: p.x = r.position.x - en / 2 - 12
		elif n in ["lashkar", "elchi", "kitob", "ziyofat"]: p.x = r.end.x + en / 2 + 12
		elif n == "hovli": p.y = r.end.y - 14
		_yoz(self, p, x[0], 19, Ui.QOGOZ)
	draw_circle(_joyi(j.tp), 6.0, Color(1, 0.35, 0.25))
