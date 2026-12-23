extends Node
# APK ichida qoladigan kichik qism: yuklab olingan yangilanishni (pck) ulab, o'yinni ochadi.
# Bu fayl APK bilan keladi, shuning uchun o'yinning boshqa kodini preload QILMASIN.
const PCK := "user://yangilanish.pck"
const HOLAT := "user://yangilanish.json"
const SINOV := "user://sinov.belgi"

func _ready() -> void:
	var ichki: int = JSON.parse_string(FileAccess.get_file_as_string("res://versiya.json")).versiya
	if FileAccess.file_exists(PCK) and FileAccess.file_exists(HOLAT):
		var h = JSON.parse_string(FileAccess.get_file_as_string(HOLAT))
		# Belgi qolgan bo'lsa, yangilanish oldingi safar ochilmagan: APK ichidagi nusxaga qaytamiz
		var yaroqli: bool = h is Dictionary and int(h.get("versiya", 0)) > ichki and not FileAccess.file_exists(SINOV)
		if yaroqli:
			FileAccess.open(SINOV, FileAccess.WRITE).store_string("1")
			yaroqli = ProjectSettings.load_resource_pack(PCK)
		if not yaroqli:
			for f in [PCK, HOLAT, SINOV]: DirAccess.remove_absolute(f)
	get_tree().change_scene_to_file.call_deferred("res://asosiy.tscn")
