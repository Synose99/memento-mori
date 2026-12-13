extends "res://testy/przypadek.gd"

func _czar() -> Dictionary:
	Katalog.wczytaj()
	return Katalog.czary["szeptucha_1"]

func test_auto_perfect_daje_pelna_moc() -> void:
	var c := _czar()
	var r := Rytm.new(c.t, c.klawisze, true, {}, "perfect")
	r.postep(99999)
	sprawdz(is_equal_approx(r.moc, 1.0), "moc %f" % r.moc)
	sprawdz(r.ile_perfect() == 4, "4 perfect")

func test_reczny_rzut_idealny() -> void:
	var c := _czar()
	var r := Rytm.new(c.t, c.klawisze, true)
	r.wejscie(r.klawisze[0], true, r.czasy[0])
	r.wejscie(r.klawisze[0], false, r.czasy[0] + 50)
	r.wejscie(r.klawisze[1], true, r.czasy[1])
	r.postep(r.trzymaj_do + 1)
	r.wejscie(r.klawisze[2], true, r.czasy[2])
	r.wejscie(r.klawisze[1], false, r.czasy[2] + 5)
	r.wejscie(r.klawisze[3], false, r.czasy[3])
	sprawdz(r.oceny == ["perfect", "perfect", "perfect", "perfect"], "oceny %s" % str(r.oceny))

func test_spoznienie_to_miss() -> void:
	var c := _czar()
	var r := Rytm.new(c.t, c.klawisze_obrony, false)
	r.postep(r.kroki[0].end + 1)
	sprawdz(r.oceny[0] == "miss", "brak reakcji = miss")

func test_okna_poszerzaja_perfect() -> void:
	var c := _czar()
	var r := Rytm.new(c.t, c.klawisze_obrony, false, {"perfect": 28})
	sprawdz(r.jakosc(40) == "good", "40 ms bez refleksu to good")
	var r2 := Rytm.new(c.t, c.klawisze_obrony, false, {"perfect": 60, "good": 120})
	sprawdz(r2.jakosc(40) == "perfect", "40 ms z refleksem to perfect")
