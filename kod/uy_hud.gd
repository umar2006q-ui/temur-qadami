extends "res://kod/saroy_hud.gd"
# Uy ichidagi tugmalar: saroydagidek, faqat reja yo'q va uy belgisi tashqariga olib chiqadi

func _joylar() -> Dictionary:
	var r := super()
	r.erase("reja")
	r.uy = [Vector2(size.x - 60, 60), 40.0]
	return r

func _belgi(c: CanvasItem, n: String, m: Vector2, r: float) -> void:
	if n != "uy": return super(c, n, m, r)
	_chiziq(c, m, r, [Vector2(0.1, -0.45), Vector2(-0.4, -0.45), Vector2(-0.4, 0.45), Vector2(0.1, 0.45)])
	_chiziq(c, m, r, [Vector2(-0.1, 0), Vector2(0.5, 0), Vector2(0.28, -0.2), Vector2(0.5, 0), Vector2(0.28, 0.2)], Ui.OLTIN, 4.0)
	_yoz(c, m + Vector2(0, r + 20), "Chiqish", 18, Ui.QOGOZ)
