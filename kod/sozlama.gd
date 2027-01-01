extends RefCounted
# Sozlamalar oynasi: bosh menyuda, yo'lda, saroyda va jangda bir xil. Hammasi darrov kuchga kiradi
const H = preload("res://kod/holat.gd")
const Ui = preload("res://kod/ui.gd")

static func och(ui: Control) -> void:
	var o := Ui.oyna(ui, "Sozlamalar")
	var v: VBoxContainer = o[1]
	for x: Array in [["Musiqa", "musiqa"], ["Tovush", "ovoz"], ["Qarash tezligi", "sezgir"]]:
		var q := Ui.qator()
		var l := Ui.yozuv(x[0])
		l.custom_minimum_size.x = 170
		q.add_child(l)
		var s := HSlider.new()
		s.min_value = 0.3 if x[1] == "sezgir" else 0.0
		s.max_value = 2.0 if x[1] == "sezgir" else 1.0
		s.step = 0.05
		s.value = H.s[x[1]]
		s.custom_minimum_size = Vector2(380, 56)
		s.value_changed.connect(func(k): H.s[x[1]] = k)
		q.add_child(s)
		v.add_child(q)
	var masofa: Array[Callable] = [] # ko'rish va hisob masofasi bir-biridan mustaqil
	var q := Ui.qator()
	q.add_child(Ui.yozuv("Grafika"))
	var tg: Array[Button] = []
	var rang := func() -> void: # Avto yoqiq bo'lsa u ham, tanlagan darajasi ham yonadi
		for k in 5: tg[k].modulate = Color.WHITE if k == H.s.grafika or k == 4 and H.s.avto else Color(0.6, 0.6, 0.6)
	for i in 5:
		tg.append(Ui.tugma(["Tejamkor", "O'rta", "Yuqori", "Ultra", "Avto"][i], func():
			H.s.avto = false
			H.s.grafika = mini(i, 3)
			if i == 4: H.asosiy.avto_sozla()
			for f: Callable in masofa: f.call()
			rang.call()
			H.asosiy.sozlandi(), [125, 95, 105, 95, 95][i]))
		q.add_child(tg[i])
	rang.call()
	v.add_child(q)
	for x: Array in [["Ko'rish masofasi", "korish", ["Yaqin", "O'rta", "Uzoq", "Juda uzoq"]], ["Hisob masofasi", "hisob", ["Yaqin", "O'rta", "Uzoq"]]]:
		var qm := Ui.qator()
		var lm := Ui.yozuv(x[0])
		lm.custom_minimum_size.x = 230
		qm.add_child(lm)
		var tm: Array[Button] = []
		masofa.append(func() -> void: for i in tm.size(): tm[i].modulate = Color.WHITE if i == H.s[x[1]] else Color(0.6, 0.6, 0.6))
		var yangila: Callable = masofa[-1]
		for i in x[2].size():
			tm.append(Ui.tugma(x[2][i], func():
				H.s[x[1]] = i
				yangila.call(), 125 if i == 3 else 100))
			qm.add_child(tm[i])
		yangila.call()
		v.add_child(qm)
	var qk := Ui.qator()
	v.add_child(qk)
	for x: Array in [["Tejash (30 FPS)", "tejash", 250], ["Tebranish", "titra", 200], ["FPS ko'rsat", "fps", 220]]:
		var c := CheckButton.new()
		c.text = x[0]
		c.button_pressed = H.s[x[1]]
		c.custom_minimum_size = Vector2(x[2], 56)
		c.toggled.connect(func(k): H.s[x[1]] = k)
		qk.add_child(c)
	var oxir := Ui.qator()
	v.add_child(oxir)
	oxir.add_child(Ui.tugma("Mualliflar", func():
		var m := Ui.oyna(ui, "Mualliflar")
		m[1].add_child(Ui.matn(FileAccess.get_file_as_string("res://litsenziya.txt"), 860, 15))
		m[1].add_child(Ui.tugma("Yopish", func(): m[0].queue_free(), 860)), 270))
	oxir.add_child(Ui.tugma("Sinov (1 daqiqa)", func():
		o[0].queue_free()
		load("res://kod/olchov.gd").new().boshla(H.asosiy), 270))
	oxir.add_child(Ui.tugma("Tayyor", func():
		H.saqla()
		o[0].queue_free(), 270))
