extends SceneTree
## Uruchom: godot --headless --path . -s res://testy/uruchom.gd
## Wykrywa wszystkie pliki testy/test_*.gd.

func _pliki() -> Array[String]:
	var lista: Array[String] = []
	for f in DirAccess.get_files_at("res://testy"):
		if f.begins_with("test_") and f.ends_with(".gd"):
			lista.append("res://testy/" + f)
	lista.sort()
	return lista

func _init() -> void:
	var razem := 0
	var bledy := 0
	for sciezka in _pliki():
		if not ResourceLoader.exists(sciezka):
			continue
		var t: Object = load(sciezka).new()
		for m in t.get_method_list():
			var n: String = m.name
			if not n.begins_with("test_"):
				continue
			razem += 1
			t.set("bledy", [])
			t.call(n)
			var b: Array = t.get("bledy")
			if b.is_empty():
				print("  ok   ", sciezka.get_file(), " · ", n)
			else:
				bledy += 1
				print("  BŁĄD ", sciezka.get_file(), " · ", n, " → ", "; ".join(b))
	print("TESTY: %d, błędne: %d" % [razem, bledy])
	quit(1 if bledy > 0 else 0)
