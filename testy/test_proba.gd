extends "res://testy/przypadek.gd"
const Proba = preload("res://f01/proba_gry.gd")

func test_pauza_tempo_i_ciaglosc_zegara() -> void:
	var zegar := Proba.Zegar.new()
	zegar.start(1000, 0.5)
	zegar.zmien(401000, 0)
	sprawdz(zegar.ms(2401000) == 200.0, "czas nie biegnie na pauzie")
	zegar.zmien(2401000, 2.0)
	sprawdz(zegar.ms(2501000) == 400.0, "zmiana tempa nie skaluje historii")

func test_wiezy_bez_skupienia_pozwalaja_dokonczyc_ture() -> void:
	var b := walka()
	var j := b.bohaterowie[0]
	j.stany.wiezy = 1
	sprawdz(b.dostepne_obrony(j)[1].powod != "", "Więzy blokują unik, gdy stać na Q")
	j.sk = 0
	var o := b.dostepne_obrony(j)
	sprawdz(o[1].awaryjny and o[1].powod == "" and o[0].powod != "", "jedna legalna decyzja")

func test_kopia_z_efektami_i_rana_nie_odwoluje_sie_do_kampanii() -> void:
	var w := Wyprawa.new(6)
	var b := w.nowa_walka()
	var j := w.druzyna[0]
	j.dodaj_przedmiot(Katalog.przedmioty.zywa_woda)
	j.dodaj_augment(Katalog.augmenty.zywa_woda)
	b.nadaj_rane(j, b.potwory[0], "zar", 15)
	var kopia := Proba.projekt(1, w, true)
	var p := kopia.bitwa as Proba.Model
	var h := p.osoba(1)
	sprawdz(h != j and h.rany.zar.zrodlo == p.osoba(5), "osobne jednostki")
	sprawdz(h.augmenty[0].wlasciciel == h and h.przedmioty[0].efekt.wlasciciel == h, "nowi właściciele")
	sprawdz(p.dodaj(1, "serce_pieca", true) != "", "odmowa obcego daru")
	sprawdz(p.stan(1, "wiezy", 2) == "" and not j.stany.has("wiezy"), "odrębne stany")
	p.darmowe = true
	p.bez_odnowien = true
	p.niesmiertelne_potwory = true
	p.niesmiertelni_bohaterowie = true
	p.rozpocznij()
	p.ustaw(1, {"sk":0, "hp":1})
	p.ustaw(5, {"hp":1})
	var koszt: int = p.czary(h)[1].koszt
	p.rozegraj_auto(h, 2, p.osoba(5))
	sprawdz(p.osoba(5).zyje() and p.blokada(h, 2).is_empty() and h.sk == 0, "nieśmiertelność, darmowe czary i odnowienia")
	sprawdz(koszt > 0 and b.czary(j)[1].koszt == koszt, "katalog niezmieniony")
	sprawdz(p.zaplanuj(5, 3, 1) != "" and p.zaplanuj(5, 3, 4, true) == "", "zasięg wymuszenia")
	p.nastepny(5, true)
	sprawdz(p.nastepna_tura().kto == p.osoba(5) and p.zamiar(p.osoba(5)).nr == 3, "wymuszona tura")
	kopia.zamknij()
	w.zamknij()
