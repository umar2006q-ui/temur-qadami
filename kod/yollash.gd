extends RefCounted
# Askar yollash oynasi: qarorgohda ham, saroy qurolxonasida ham bir xil
const H = preload("res://kod/holat.gd")
const Ui = preload("res://kod/ui.gd")

static func och(ui: Control, yangila: Callable) -> void:
	var o := Ui.oyna(ui, "Askar yollash")
	var v: VBoxContainer = o[1]
	var l := Ui.yozuv("", 24)
	var yoz := func(): l.text = "Oltin: %d     Askar: %d / %d" % [H.s.oltin, H.jami(), H.sigim()]
	yoz.call()
	v.add_child(l)
	for x: Array in [["otliq", "Otliq", "Yaqin jangda kuchli. Tez kelib urganda zarbasi oshadi, botqoqda sekinlashadi."], ["kamonchi", "Otliq kamonchi", "Uzoqdan otadi, tepalikdan uzoqroqqa yetadi. Yomg'irda kuchsizroq, yaqin jangdan qochadi."],
			["nayzachi", "Nayzachi (piyoda)", "Safda tursa, chopib kelgan otliqni to'xtatadi. Sekin yuradi, ochiqda quvolmaydi."], ["qalqonchi", "Qalqonchi (piyoda)", "Katta qalqoni bilan o'zini va orqasidagilarni o'qdan to'sadi. Zarbasi kuchsizroq."]]:
		var q := Ui.qator()
		q.add_child(Ui.matn("%s\n%s" % [x[1], x[2]], 440, 21))
		for n: int in [1, 10, 100] if H.sigim() < 1000 else [10, 100, 1000]:
			q.add_child(Ui.tugma("+%d\n%d oltin" % [n, n * H.shaxs().narx(x[0])], func():
				if H.yolla(x[0], n):
					load("res://kod/ovoz.gd").chal("tanga", 0.5)
					yoz.call()
				else: l.text = "Oltin yetmaydi" if H.s.oltin < H.shaxs().narx(x[0]) else "Joy to'ldi: yangi shahar oling, u ko'proq askar boqadi"
				yangila.call(), 118))
		v.add_child(q)
	v.add_child(Ui.tugma("Tayyor", func(): o[0].queue_free(), 520))
