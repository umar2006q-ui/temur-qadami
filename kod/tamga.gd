extends Control
# Temur tamg'asi: uch halqa. q 0 dan 1 gacha o'zi chiziladi (ochilish animatsiyasi va yuklanish ekrani)
const OLTIN := Color(0.9, 0.74, 0.38)
var q := 1.0:
	set(x):
		q = x
		queue_redraw()
var r := 26.0

func _draw() -> void:
	var m := size / 2.0
	for i in 3:
		var a := -PI / 2 + TAU * i / 3.0
		var c := m + Vector2(cos(a), sin(a)) * r * 1.22
		var k := clampf(q * 1.6 - i * 0.3, 0.0, 1.0)
		if k <= 0.0: continue
		draw_arc(c, r, a, a + TAU * k, 40, Color(0, 0, 0, 0.4), r * 0.36, true)
		draw_arc(c, r, a, a + TAU * k, 40, OLTIN, r * 0.24, true)
		if k < 1.0: draw_circle(c + Vector2.from_angle(a + TAU * k) * r, r * 0.2, Color(1, 0.95, 0.75))
