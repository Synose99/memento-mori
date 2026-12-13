extends "res://testy/przypadek.gd"

func test_wladca_brodu_chroni_front_dopoki_zyje() -> void:
	var w := Wyprawa.new(34)
	w.pokoj = 5
	var b := w.nowa_walka()
	b.rozpocznij()
	var s := b.straznik()
	sprawdz(s != null and s.id == 6, "Wodnik strażnikiem")
	for j in b.potwory:
		sprawdz(j.oslona == (12.0 if j.slot >= 2 else 0.0), "przypływ")
	b.rozegraj_auto(s, 1, b.bohaterowie[2], "perfect", "unik")
	sprawdz(b.potwory[0].oslona == 0, "odpływ")
	s.hp = 0
	b.nowa_runda()
	sprawdz(b.potwory[0].oslona == 0, "koniec przypływu")

func test_cma_przeswit_wymaga_czterech_perfect() -> void:
	var w := Wyprawa.new(72)
	w.pokoj = 10
	var b := w.nowa_walka()
	b.rozpocznij()
	var s := b.straznik()
	var j := b.bohaterowie[0]
	var h := b.bohaterowie[3]
	sprawdz(s != null and s.id == 8, "Zmora strażniczką")
	sprawdz(h.sk == h.stat("skupienie")-1, "Zaćmienie")
	b.rozegraj_auto(j, 1, s, "good")
	sprawdz(h.sk == h.stat("skupienie")-1, "Good nie wystarczy")
	b.rozegraj_auto(j, 1, s, "perfect")
	sprawdz(h.sk == h.stat("skupienie"), "Prześwit")
	w.pokoj = 4
	sprawdz(w.nowa_walka().straznik() == null, "zwykły pokój")
