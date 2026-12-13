extends "res://testy/przypadek.gd"

func test_cala_wyprawa_pod_kontrola_gracza() -> void:
	# Używamy zwykłej ekonomii, odnawiania, zasięgów i rytmu, bez F2.
	var w := Wyprawa.new(1805)
	for pokoj in range(1, Wyprawa.POKOJE+1):
		var b := w.nowa_walka()
		b.rozpocznij()
		var ile := 0
		while b.wynik() == "" and ile < 420:
			var t := b.nastepna_tura()
			ile += 1
			if t.pominieta:
				continue
			var kto: Jednostka = t.kto
			var z := b.plan_si(kto) if kto.bohater() else b.zamiar(kto)
			sprawdz(not z.is_empty() and b.blokada(kto, z.nr) == "" and z.cel in b.cele(kto), "legalna akcja %d: %d" % [pokoj,ile])
			var a := b.rozegraj_auto(kto, z.nr, z.cel)
			sprawdz(a.widziane == 3 and kto.sk >= 0 and a.cel.sk >= 0, "kontakty i zasoby")
		sprawdz(b.wynik() == "wygrana", "brak zwycięstwa w %d po %d turach" % [pokoj,ile])
		if b.wynik() != "wygrana":
			break
		w.po_wygranej()
		if pokoj == Wyprawa.POKOJE:
			break
		if w.czas_na_augment():
			var dar: Dictionary = w.oferta_augmentow()[0]
			w.wez_augment(dar, w.druzyna[maxi(0,int(dar.dla)-1)])
		var bohater := w.druzyna[(pokoj-1)%4]
		for d in w.oferta_sklepu():
			if w.moze_kupic(d, bohater).is_empty() and d.typ == "pasywny":
				w.kup(d, bohater)
				break
		w.nastepny_pokoj()
	sprawdz(w.historia.size() == 10 and w.wybrane_augmenty.size() == 5, "dziesięć walk, pięć darów")
	w.zamknij()
