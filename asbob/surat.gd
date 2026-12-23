extends SceneTree
# xvfb-run godot --script asbob/surat.gd -- <papka> : ekranlarni rasmga oladi (saqlovni diskka yozmaydi)
var d: String
var A: Node
func _initialize() -> void: _yur.call_deferred()
func _kut(n: int) -> void:
	for i in n: await process_frame
func _ol(n: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(d + "/" + n + ".jpg", 0.88)
	print("rasm ", n)
func _yur() -> void:
	d = OS.get_cmdline_user_args()[0]
	var faqat := OS.get_cmdline_user_args().slice(1)
	A = load("res://asosiy.tscn").instantiate()
	root.add_child(A)
	var H = load("res://kod/holat.gd")
	H.s = H.YANGI.duplicate(true)
	A.set_process(false)
	await _kut(14)
	if faqat.is_empty() or "ui" in faqat:
		await _ol("1menyu")
		H.s.merge({"otliq": 22, "kamonchi": 9, "obro": 40, "oltin": 300}, true)
		A.och("qarorgoh")
		await _kut(20)
		await _ol("2qarorgoh")
		A.och("xarita")
		await _kut(4)
		await _ol("3xarita")
		A.joriy._joy("husayn")
		await _kut(3)
		await _ol("3b")
		A.och("qarorgoh")
		await _kut(3)
		A.joriy._yollash()
		await _kut(3)
		await _ol("3c")
	if "ui" in faqat: return quit()
	H.s.merge({"otliq": 66, "kamonchi": 24, "obro": 60, "ittifoq": true, "husayn": 70}, true)
	A.och("jang", {"joy": "ilyos"})
	var j: Node = A.joriy
	await _kut(4)
	for x: Array in [[0, [Vector2(-34, 58), Vector2(-60, 40), Vector2(-62, 10), Vector2(-50, -30), Vector2(-20, -56)]], [2, [Vector2(34, 58), Vector2(46, 30), Vector2(40, 0)]]]:
		j.guruh[x[0]].yol = PackedVector2Array(x[1])
		j._tasma(j.guruh[x[0]])
	await _kut(4)
	await _ol("4reja")
	if "reja" in faqat:
		j._natija(true, {"yaralandi": true}, {"yoqotish": 12, "oltin": 450, "obro": 40, "asir": 26, "ketdi": 0})
		await _kut(3)
		await _ol("4b")
		return quit()
	j.boshla()
	await _kut(50)
	await _ol("5boshlanish")
	j.hud.joy = Vector2(0.0, -1)
	await _kut(60)
	await _ol("6yugurish")
	for i in 5:
		for k in 45:
			if j.mol: # eng yaqin dushmanga burilamiz
				var m: Vector2 = j.mol.p - j.tp
				j.kyon = lerp_angle(j.kyon, atan2(-m.x, -m.y), 0.1)
				j.hud.joy = Vector2(0, -1) if m.length() > 3.0 else Vector2(0, -0.2)
				if m.length() < 5.0: j.zarba_ber()
				elif k == 20: j.kamon_ot()
			await process_frame
		await _ol("7jang%d" % i)
	quit()
