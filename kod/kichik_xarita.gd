extends Control
# Yo'ldagi kichik xarita (yuqori o'ng burchak): Temur doim o'rtada, shimol tepada, o'q qayoqqa ketayotganini ko'rsatadi
const H = preload("res://kod/holat.gd")
const Ui = preload("res://kod/ui.gd")
const Olam = preload("res://kod/olam.gd")
const YARIM := 620.0 # chetigacha necha metr ko'rinadi
const EN := 188.0
const TOMON := ["shimol", "shimoli-g'arb", "g'arb", "janubi-g'arb", "janub", "janubi-sharq", "sharq", "shimoli-sharq"]
var j: Node3D # dunyo sahnasi
var _x := TextureRect.new()
var _u := Control.new()
var _yollar: Array = [] # [chegarasi, nuqtalari]
var _n := 0

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	size = Vector2(EN, EN)
	var q := Control.new()
	q.clip_contents = true
	q.size = size
	q.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(q)
	_x.texture = Olam.Siqiq.rasm("dunyo_x.jpg")
	_x.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_x.size = Olam.CHEKKA.size * EN / (YARIM * 2.0)
	_x.mouse_filter = MOUSE_FILTER_IGNORE
	_x.material = ShaderMaterial.new()
	_x.material.shader = preload("res://shader/xarita.gdshader")
	_x.material.set_shader_parameter("viloyat", preload("res://rasm/viloyat.png"))
	_x.material.set_shader_parameter("yaqin", 9.0)
	q.add_child(_x)
	_u.size = size
	_u.mouse_filter = MOUSE_FILTER_IGNORE
	_u.draw.connect(_belgilar)
	q.add_child(_u)
	for y: Array in Olam.J.yol:
		var p := PackedVector2Array()
		var r := Rect2(Vector2(y[2][0], y[2][1]), Vector2.ZERO)
		for i in range(2, y.size()):
			p.append(Vector2(y[i][0], y[i][1]))
			r = r.expand(p[-1])
		_yollar.append([r, p])

func _process(_dt: float) -> void:
	if _n % 300 == 0: _x.material.set_shader_parameter("rang", rang())
	if _n % 4 == 0: # sekundiga 15 marta yetarli
		_x.position = _e(Olam.CHEKKA.position)
		_u.queue_redraw()
		queue_redraw()
	_n += 1

static func rang() -> ImageTexture: # har joy egasining rangi (shader/xarita.gdshader)
	var r := Image.create_empty(Olam.J.joy.size() + 1, 1, false, Image.FORMAT_RGBA8)
	var i := 0
	for n: String in Olam.J.joy:
		i += 1
		r.set_pixel(i, 0, Color(0.12, 0.3, 0.85) if H.meniki(n) else Color(Olam.J.davlat[H.egasi(n)].rang))
	return ImageTexture.create_from_image(r)

static func tomon(yon: float) -> String: return TOMON[posmod(roundi(yon / (PI / 4.0)), 8)]

func _e(p: Vector2) -> Vector2: return (p - j.tp) * EN / (YARIM * 2.0) + size * 0.5
func _yov(d: String) -> bool: return d == "qaroqchi" or H.dushmanmi(d)

func _belgilar() -> void:
	var oyna := Rect2(j.tp - Vector2(YARIM, YARIM), Vector2(YARIM, YARIM) * 2.0)
	for y: Array in _yollar:
		if not y[0].intersects(oyna): continue
		var p := PackedVector2Array()
		for q: Vector2 in y[1]: p.append(_e(q))
		_u.draw_polyline(p, Color(0.93, 0.86, 0.68, 0.8), 2.0, true)
	if j.yol_ch.size(): # tanlangan manzilgacha yo'l
		var p := PackedVector2Array([size * 0.5])
		for q: Vector2 in j.yol_ch.slice(0, 40): p.append(_e(q))
		_u.draw_polyline(p, Color(1.0, 0.78, 0.15), 3.5, true)
	for k: String in j.qishloqlar:
		var q: Vector2 = j.qishloqlar[k][0]
		if oyna.has_point(q): _u.draw_rect(Rect2(_e(q) - Vector2(2, 2), Vector2(4, 4)), Color(0.25, 0.16, 0.08))
	var keng := oyna.grow(60.0)
	for k: String in Olam._joy:
		var q: Vector2 = Olam._joy[k]
		if not keng.has_point(q) or H.yoqolgan(k): continue
		var e := _e(q)
		_u.draw_rect(Rect2(e - Vector2(5, 5), Vector2(10, 10)), Color(0.05, 0.05, 0.08))
		_u.draw_rect(Rect2(e - Vector2(3.5, 3.5), Vector2(7, 7)), _rang(k))
		var en := Ui.MATN.get_string_size(Olam.J.joy[k].nom, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		var t := Vector2(clampf(e.x - en / 2, 3.0, maxf(3.0, EN - en - 3.0)), e.y - 8 if e.y > 24 else e.y + 19)
		_u.draw_string_outline(Ui.MATN, t, Olam.J.joy[k].nom, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 5, Color(0, 0, 0, 0.8))
		_u.draw_string(Ui.MATN, t, Olam.J.joy[k].nom, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
	for q: Array in j.qissalar:
		var e := _e(q[1]).clamp(Vector2(7, 9), size - Vector2(7, 9)) # chetdan tashqarida bo'lsa, tomonini ko'rsatadi
		_u.draw_colored_polygon(PackedVector2Array([e + Vector2(0, -8), e + Vector2(6, 0), e + Vector2(0, 8), e + Vector2(-6, 0)]), Color(1.0, 0.82, 0.25))
	for t: Dictionary in H.s.karvon: # karvonlar: uchta mayda nuqta qator
		var p := H.karvon().joyi(t) as Vector2
		if oyna.has_point(p): for i: float in [-5.0, 0.0, 5.0]: _u.draw_circle(_e(p) + Vector2(i, 0), 2.2, Color(1.0, 0.72, 0.2))
	for t: Dictionary in j.todalar:
		if oyna.has_point(t.p): _u.draw_circle(_e(t.p), 4.0, Color(0.95, 0.2, 0.15) if _yov(t.davlat) else Color(0.45, 0.85, 0.5))
	if j.piyoda: _u.draw_circle(_e(j.otp), 3.5, Color(0.6, 0.35, 0.15))
	var m := size * 0.5
	var k := Vector2(-sin(j.kyon), -cos(j.kyon)) # qaragan tomoni
	_u.draw_colored_polygon(PackedVector2Array([m, m + k.rotated(-0.5) * 46.0, m + k.rotated(0.5) * 46.0]), Color(1, 1, 1, 0.16))
	var f := Vector2(-sin(j.tyon), -cos(j.tyon))
	var uch := PackedVector2Array([m + f * 11, m - f * 7 + f.orthogonal() * 7, m - f * 3, m - f * 7 - f.orthogonal() * 7])
	_u.draw_colored_polygon(uch, Color(1.0, 0.86, 0.3))
	uch.append(uch[0])
	_u.draw_polyline(uch, Color(0.1, 0.05, 0.0), 1.5, true)

func _rang(k: String) -> Color: return Color(0.35, 0.62, 1.0) if H.meniki(k) else (Color(0.95, 0.3, 0.2) if H.dushmanmi(H.egasi(k)) else Color(0.95, 0.88, 0.7))

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size).grow(1.5), Ui.OLTIN, false, 3.0)
	draw_rect(Rect2(EN / 2 - 13, -4, 26, 19), Color(0.03, 0.06, 0.14, 0.9))
	draw_string(Ui.MATN, Vector2(EN / 2 - 8, 11), "Sh", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Ui.OLTIN)
	var y: String = Olam.yaqin_joy(j.tp)
	var d: String = H.egasi(y)
	draw_rect(Rect2(-1.5, EN + 2, EN + 3, 60), Color(0.03, 0.06, 0.14, 0.72))
	for x: Array in [[18, "%s hududi" % Olam.J.joy[y].nom, 17, Ui.OLTIN], [36, "Sizniki" if d == "temur" else Olam.J.davlat[d].nom, 15, _rang(y)], [54, "%s tomon" % tomon(j.tyon), 15, Ui.QOGOZ]]:
		var en: float = Ui.MATN.get_string_size(x[1], HORIZONTAL_ALIGNMENT_LEFT, -1, x[2]).x
		var o: int = x[2] if en < EN - 8 else int(x[2] * (EN - 8) / en)
		draw_string(Ui.MATN, Vector2(0, EN + x[0]), x[1], HORIZONTAL_ALIGNMENT_CENTER, EN, o, x[3])
