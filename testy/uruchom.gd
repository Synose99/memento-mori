extends SceneTree
## Uruchom: godot --headless --path . -s res://testy/uruchom.gd
const PLIKI := ["res://testy/test_rytm.gd", "res://testy/test_szyk.gd", "res://testy/test_staty.gd",
	"res://testy/test_walka.gd", "res://testy/test_wyprawa.gd", "res://testy/test_tresci.gd"]

func _init() -> void:
	var razem := 0
	var bledy := 0
	for sciezka in PLIKI:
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
