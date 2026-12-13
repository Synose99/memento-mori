extends SceneTree
func _init() -> void:
	var Aktor = load("res://teatr/obsada/aktor.gd")
	var Odruch = load("res://teatr/odruch.gd")
	var a := []
	var r := []
	for id in range(1,9):
		var x = Aktor.new(); x.ustaw(id, 230.0); a.append(x); var o = Odruch.new(); r.append(o)
	var t0 := Time.get_ticks_usec()
	for k in range(48):
		for i in range(8):
			a[i].naloz(r[i].oblicz(i+1, {}, 0.0, 1.0, "none", [], [], k/48.0, true))
	print("8 aktorów, ms/klatkę: ", (Time.get_ticks_usec()-t0)/48000.0, "  wierzchołki: ", a[0]._model.size())
	quit()
