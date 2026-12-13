extends "res://testy/przypadek.gd"

func test_sklep_kupno_i_sprzedaz() -> void:
	var w := Wyprawa.new(9)
	w.zloto = 500
	var j := w.druzyna[0]
	sprawdz(w.kup(Katalog.przedmioty["pierscien_bursztynu"], j), "kupno")
	sprawdz(j.stat("moc") == 18 + 8, "moc z pierścienia")
	sprawdz(w.zloto == 415, "złoto %d" % w.zloto)
	w.sprzedaj(j, 0)
	sprawdz(w.zloto == 466, "sprzedaż 60%%: %d" % w.zloto)

func test_potwory_rosna_z_pokojem() -> void:
	var w := Wyprawa.new(9)
	var hp1 := w.nowa_walka().potwory[0].stat("zycie")
	w.pokoj = 8
	var hp8 := w.nowa_walka().potwory[0].stat("zycie")
	sprawdz(hp8 > hp1, "skala wrogów")
