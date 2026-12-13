extends "res://testy/przypadek.gd"

func test_mur_wzmacnia_dokladnie_nastepny_czar() -> void:
	var b := walka(44)
	var g := jednostka(b, 2)
	var l := jednostka(b, 5)
	var bazowa: float = b.podglad(g,b.czary(g)[0]).total
	b.rozegraj_auto(g,2,l)
	var pierwszy := b.rozegraj_auto(g,1,l)
	sprawdz(is_equal_approx(pierwszy.podglad.total,bazowa*1.2), "Impet z Muru")
	sprawdz(is_equal_approx(b.podglad(g,b.czary(g)[0]).total,bazowa), "wygaśnięcie Impetu")

func test_cala_walka_konczy_sie_wynikiem() -> void:
	var b := walka(3)
	b.rozpocznij()
	var tury := 0
	while b.wynik() == "" and tury < 400:
		var t := b.nastepna_tura()
		tury += 1
		if t.pominieta:
			continue
		var kto: Jednostka = t.kto
		var plan := b.plan_si(kto)
		if plan.is_empty():
			continue
		b.rozegraj_auto(kto, plan.nr, plan.cel, "good" if kto.bohater() else "good")
	sprawdz(b.wynik() != "", "walka bez rozstrzygnięcia po %d turach" % tury)

func test_obrona_wlasna_redukuje_bardziej_niz_brak() -> void:
	var b := walka(5)
	var st := jednostka(b, 4)
	var le := jednostka(b, 5)
	st.baza.zycie = 9999; st.hp = 9999
	var z_obrona: float = b.rozegraj_auto(le, 1, st, "good", "obrona_4").obrazenia
	le.odnowienia.clear()
	var a := b.start_czaru(le, 1, st)
	for i in range(3): b.kontakt(a, i, ["miss", "miss", "miss"], 1.0)
	sprawdz(z_obrona < a.obrazenia, "obrona %f vs miss %f" % [z_obrona, a.obrazenia])

func test_kazdy_bohater_ma_czar_obronny() -> void:
	Katalog.wczytaj()
	for id in [1, 2, 3, 4]:
		sprawdz(not Katalog.obrona_postaci(id).is_empty(), "brak obrony dla %d" % id)

func test_koszt_i_odnowienie() -> void:
	var b := walka()
	var gu := jednostka(b, 2)
	gu.sk = 9
	b.rozegraj_auto(gu, 2, jednostka(b, 7), "perfect")
	sprawdz(gu.sk == 6, "koszt 3 → %f" % gu.sk)
	sprawdz(b.blokada(gu, 2) != "", "czar w odnowieniu")

func test_przedmiot_zuzywalny_leczy_i_znika() -> void:
	var b := walka()
	var sz := jednostka(b, 1)
	sz.dodaj_przedmiot(Katalog.przedmioty["sol_gromnicza"])
	sz.stany = {"cisza": 1}
	b.uzyj_przedmiotu(sz, 0)
	sprawdz(sz.stany.is_empty(), "oczyszczenie")
	sprawdz(sz.przedmioty.is_empty(), "zużyty znika")
