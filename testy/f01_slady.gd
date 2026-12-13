extends SceneTree
## Godot --headless --path . --script res://testy/f01_slady.gd
## Opcjonalny obraz w kopii roboczej wymaga -- --plansza i pustego .kopia-f01.
const SladyPola = preload("res://teatr/slady_pola.gd")
const Slad = preload("res://teatr/obrony/slad.gd")
const Pracownia = preload("res://teatr/pracownia.gd")
const Aktor = preload("res://teatr/obsada/aktor.gd")
var przypadek := preload("res://testy/przypadek.gd").new()
var licznik := 0

func _init() -> void:
	_uruchom.call_deferred()

func _test(warunek: bool, nazwa: String) -> void:
	licznik += 1
	przypadek.sprawdz(warunek, nazwa)

func _sprawdz_kotwice(slad: Slad, aktor: Aktor, czas: float, wysokosc: float) -> void:
	var p := aktor.punkt("stopa").lerp(aktor.punkt("tyl"), 0.5)
	_test(slad.to_global(slad.S).is_equal_approx(aktor.to_global(p)), "kotwica stóp")
	_test(slad.to_global(slad.T).is_equal_approx(aktor.to_global(aktor.punkt("piers"))), "kotwica piersi")
	_test(is_equal_approx(slad.f, czas * 48.0), "czas oddechu i rytm pędzla")
	_test(is_equal_approx(slad._skala_sladu, wysokosc / float(Pracownia.WYS[aktor._id - 1])), "wysokość referencyjna aktora")
	_test(is_equal_approx(slad._krycie_sladu, aktor.modulate.a), "alfa aktora")
	_test(slad.self_modulate.is_equal_approx(aktor.self_modulate), "przygaszenie przy wyborze celu")

func _uruchom() -> void:
	var b := przypadek.walka(317)
	var j := przypadek.jednostka(b, 5)
	var drugi := przypadek.jednostka(b, 2)
	var pole = load("res://skrypty/widok/pole.gd").new()
	var panel := Control.new()
	root.add_child(pole)
	root.add_child(panel)
	var slady := SladyPola.new()
	slady.podlacz(pole)
	pole.ustaw(b, 1, panel)
	await process_frame
	await process_frame
	_test(slady._slady.is_empty(), "bez stanu pole jest czyste")
	_test(slady.z_index > pole.warstwa.z_index and slady.process_priority > pole.process_priority, "kolejność względem siatki")
	var aktor: Aktor = pole.aktorzy[j]
	var stan_start := {"pokrzywa": 2, "znamie": 1, "zaduszny": 2, "zar": 1, "sen": 2}
	j.stany = stan_start.duplicate()
	pole.czas = 12.5
	aktor.modulate.a = 0.6
	aktor.self_modulate = Color(0.7, 0.6, 0.5, 0.85)
	slady.odswiez()
	_test(slady._slady.size() == 4, "cztery ślady, bez Snu")
	var id: Array = []
	for s: Slad in slady._slady.values():
		id.append(s._stan)
		_sprawdz_kotwice(s, aktor, pole.czas, pole.wysokosc(j))
	id.sort()
	_test(id == ["pokrzywa", "zaduszny", "zar", "znamie"], "identyfikatory z danych")
	_test(j.stany == stan_start, "widok nie skraca stanów")
	aktor.modulate = Color.WHITE
	aktor.self_modulate = Color.WHITE
	await process_frame
	await process_frame
	if "--plansza" in OS.get_cmdline_user_args() and FileAccess.file_exists("res://.kopia-f01") and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var wynik := root.get_texture().get_image().save_png("res://f01-slady.png")
		_test(wynik == OK, "zapis planszy")
	pole.scale = Vector2.ONE * 1.18
	pole.position = Vector2(-190.0, -120.0)
	pole.warstwa.position = Vector2(5.0, -3.0)
	aktor.position += Vector2(12.0, 0.0)
	var opcje := root.get_node_or_null("Ustawienia")
	if opcje:
		var stara_jakosc := bool(opcje.get("jakosc_lekka"))
		for lekko in [true, false]:
			opcje.set("jakosc_lekka", lekko)
			slady.odswiez()
			for s: Slad in slady._slady.values():
				_test(s.szybko == lekko, "przełączenie jakości")
		opcje.set("jakosc_lekka", stara_jakosc)
	slady.odswiez()
	for s: Slad in slady._slady.values():
		_sprawdz_kotwice(s, aktor, pole.czas, pole.wysokosc(j))
	pole.hide()
	_test(not slady.is_processing(), "ukryte pole usypia ślady")
	var czas: float = pole.czas
	j.stany.clear()
	j.rany["zaduszny"] = {"ile": 9}
	drugi.stany["zaduszny"] = 2
	await process_frame
	await process_frame
	_test(is_equal_approx(czas, pole.czas), "ukryte pole zatrzymuje zegar")
	pole.show()
	await process_frame
	await process_frame
	_test(slady.is_processing(), "powrót na pole")
	_test(slady._slady.size() == 1 and slady.get_child_count() == 1, "po przeskoku nie zostaje stara rana")
	for s: Slad in slady._slady.values():
		_test(s._stan == "zaduszny", "płomień po zmianie celu")
		_sprawdz_kotwice(s, pole.aktorzy[drugi], pole.czas, pole.wysokosc(drugi))
	drugi.stany.zaduszny = 0
	slady.odswiez()
	_test(slady._slady.is_empty(), "koniec stanu")
	drugi.stany.zar = 1
	slady.odswiez()
	_test(slady._slady.size() == 1, "nowy stan")
	drugi.hp = 0.0
	slady.odswiez()
	_test(slady._slady.is_empty(), "brak śladów po śmierci")
	j.stany.znamie = 1
	slady.odswiez()
	_test(slady._slady.size() == 1, "znamię przed zmianą pokoju")
	pole.ustaw(przypadek.walka(211), 2, panel)
	await process_frame
	await process_frame
	_test(slady._slady.is_empty() and slady.get_child_count() == 0, "po zmianie pokoju brak starych śladów")
	panel.queue_free()
	pole.queue_free()
	await process_frame
	await process_frame
	for opis in przypadek.bledy:
		printerr("F01 SLADY ", opis)
	print("F01 SLADY sprawdzenia=", licznik, " bledy=", przypadek.bledy.size())
	quit(0 if przypadek.bledy.is_empty() else 1)
