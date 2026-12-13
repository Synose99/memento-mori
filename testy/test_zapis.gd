extends "res://testy/przypadek.gd"
const Zapis = preload("res://skrypty/rdzen/zapis.gd")

func test_wznowienie_z_miejsca_zakupu_i_losowania() -> void:
	var w := Wyprawa.new(422)
	w.pokoj = 7
	w.zloto = 320
	var j := w.druzyna[0]
	j.hp = 87
	j._przyspieszenie_zapas = 0.62
	j.dodaj_przedmiot(Katalog.przedmioty.garsc_popiolu).ladunki = 1
	w.wez_augment(Katalog.augmenty.zielnik_pelni, j)
	j.augmenty[0].set("krople", 6)
	var plik := "user://test-szlak-%d.json" % OS.get_process_id()
	sprawdz(Zapis.zapisz(w, "sklep", 0, plik), "pierwszy zapis")
	w.zloto += 17
	sprawdz(Zapis.zapisz(w, "augment", 17, plik), "aktualizacja")
	var d := Zapis.wczytaj(plik)
	Zapis.skasuj(plik)
	var kopia := Zapis.odtworz(d)
	sprawdz(kopia != null, "wczytanie")
	if kopia != null:
		var h := kopia.druzyna[0]
		sprawdz(kopia.pokoj == 7 and kopia.zloto == 337 and d.etap == "augment", "etap")
		sprawdz(h.hp == 87 and h.przedmioty[0].ladunki == 1 and h.augmenty[0].get("krople") == 6, "stan bohatera")
		sprawdz(is_equal_approx(h._przyspieszenie_zapas, j._przyspieszenie_zapas), "zapas tempa")
		sprawdz(w.oferta_augmentow() == kopia.oferta_augmentow(), "ta sama oferta")
		sprawdz(w.nowa_walka().rng.state == kopia.nowa_walka().rng.state, "następny pokój bez zmiany losowań")
		d.postacie[0].dary[0][0] = "brak"
		sprawdz(Zapis.odtworz(d) == null, "nieaktualny katalog")
		kopia.zamknij()
	w.zamknij()

func test_odrzuca_uszkodzony_zapis() -> void:
	sprawdz(Zapis.odtworz({"format":1,"etap":"walka","pokoj":11}) == null, "niepełny zapis")
