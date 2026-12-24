extends Node
# Ilova ochilishi: yuklovchi.gd (APK ichidagi eskisi ham) shuni ochadi. O'yin fonda yuklanadi, ekranda "Yuklanmoqda" turadi. Bu yerda og'ir narsa preload qilinmasin
const OYIN := "res://oyin.tscn"
const Yuklash = preload("res://kod/yuklash.gd")
var yuk := Yuklash.new()

func _ready() -> void:
	add_child(yuk)
	yuk.ochil("O'yin ochilmoqda")
	yuk.qoy(0.9, "Modellar va ovozlar") # aniq foiz noma'lum: chiziq 90 foizga sekin yaqinlashadi
	for i in 2: await get_tree().process_frame # avval ekran chiziladi
	if ResourceLoader.load_threaded_request(OYIN) == OK:
		while ResourceLoader.load_threaded_get_status(OYIN) == ResourceLoader.THREAD_LOAD_IN_PROGRESS: await get_tree().process_frame
	var p: PackedScene = ResourceLoader.load_threaded_get(OYIN)
	if not p: p = load(OYIN)
	var a := p.instantiate()
	remove_child(yuk)
	a.yuk = yuk
	a.add_child(yuk)
	get_tree().root.add_child(a)
	get_tree().current_scene = a
	queue_free()
