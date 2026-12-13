extends Node2D
## Prowadzi jedną walkę: tury, wybór czaru i celu, obrona, przejście
## z pola bitwy do zbliżenia i z powrotem. Zasady liczy Bitwa.

signal koniec(wynik: String)
signal pauza
signal koniec_rytualu
signal otworz_probe

const Pole = preload("res://skrypty/widok/t155/pole_t155.gd")
const Zblizenie = preload("res://f01/zblizenie_f01.gd")
const CzaryF01 = preload("res://teatr/warianty.gd")
const Hud = preload("res://skrypty/widok/t155/hud_t155.gd")
const Dzwieki = preload("res://skrypty/widok/dzwieki.gd")
const ModelF01 = preload("res://f01/bitwa_probna.gd")
const SesjaF01 = preload("res://f01/proba_gry.gd")
const Krag = preload("res://skrypty/siec/krag.gd")

var bitwa: Bitwa
var siec: Krag
var _odbiera := false
var wyprawa: Wyprawa
var pole
var zblizenie
var hud
var nakladki := CanvasLayer.new()
var nakladka_pola := Control.new()
var zaslona := ColorRect.new()
var dzwieki
var stan := "czekaj"
var aktywny: Jednostka
var akcja: Dictionary
var rytm: Rytm
var wybrany_nr := 0
var przedmiot_do_uzycia := -1
var autopilot := false
var auto_ocena := "perfect"
var _zegar := SesjaF01.Zegar.new()
var tempo := 1.0
var _zamrozony := false
var _ostatni_cel: Jednostka
var _pomiar := Label.new()
var czeka_proba := false
var trening := 0
var _wstep: Control
var _koniec_ms := 0.0
var _czas := 0.0
var _kamera := Node2D.new()

func _ready() -> void:
	add_child(_kamera)
	pole = Pole.new()
	_kamera.add_child(pole)
	preload("res://teatr/slady_pola.gd").new().podlacz(pole)
	zblizenie = Zblizenie.new()
	zblizenie.visible = false
	add_child(zblizenie)
	add_child(nakladki)
	nakladka_pola.set_anchors_preset(Control.PRESET_FULL_RECT)
	nakladka_pola.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nakladki.add_child(nakladka_pola)
	hud = Hud.new()
	nakladki.add_child(hud)
	hud.powiaz_pole(pole)
	hud.belka.pauza.connect(pauza.emit)
	hud.belka.proba.connect(otworz_probe.emit)
	zaslona.color = Color(0.02, 0.015, 0.01, 0)
	zaslona.set_anchors_preset(Control.PRESET_FULL_RECT)
	zaslona.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nakladki.add_child(zaslona)
	if dzwieki == null:
		dzwieki = Dzwieki.new()
		add_child(dzwieki)
	pole.klik.connect(_klik_pola)
	pole.najechano.connect(_najechano)
	hud.karta_pod_kursorem.connect(func() -> void: dzwieki.ui("karta"))
	hud.czar_wybrany.connect(_wybierz_czar)
	hud.obrona_wybrana.connect(_wybierz_obrone)
	hud.przedmiot_wybrany.connect(_wybierz_przedmiot)
	for panel: Control in [hud.karta, hud.dziennik]:
		panel.visibility_changed.connect(_okno.bind(panel))
	_pomiar.add_theme_font_override("font", Styl.sans(true))
	_pomiar.add_theme_font_size_override("font_size", 15)
	_pomiar.add_theme_color_override("font_color", Styl.PAPIER)
	_pomiar.add_theme_constant_override("outline_size", 5)
	_pomiar.position = Vector2(22, 202)
	_pomiar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pomiar.hide()
	nakladki.add_child(_pomiar)

func _okno(panel: Control) -> void:
	if is_inside_tree() and hud.is_visible_in_tree() and stan in ["wybor_czaru", "wybor_celu", "wybor_obrony"]:
		dzwieki.ui("otworz" if panel.visible else "zamknij")

func rozpocznij(w: Wyprawa, gotowa: ModelF01 = null) -> void:
	wyprawa = w
	bitwa = w.nowa_walka() if gotowa == null else gotowa
	var straznik := bitwa.straznik()
	if straznik and not gotowa:
		stan = "wstep"
		zaslona.color.a = 1
		dzwieki.scena("boss", w.pokoj, 1 if w.pokoj == 10 else 0)
		_wstep = preload("res://skrypty/widok/t155/straznik.gd").new()
		nakladki.add_child(_wstep)
		_wstep.ustaw(straznik,w)
		await _wstep.dalej
		_wstep = null
		stan = "czekaj"
	dzwieki.scena("walka", w.pokoj, 1 if w.pokoj == 10 else 0)
	pole.ustaw(bitwa, w.pokoj, nakladka_pola)
	preload("res://skrypty/szlak_t155/szlak.gd").podlacz(self, pole, zblizenie, w.pokoj)
	hud.ustaw(bitwa, w)
	if gotowa == null:
		tempo = siec.tempo if siec else Ustawienia.tempo_rytualow
		if siec:
			hud.belka.siec = siec
			siec.odblokowano.connect(_oddaj_ture)
		var przed: Dictionary = dzwieki.migawka(bitwa)
		bitwa.rozpocznij()
		dzwieki.poczatek_walki(przed)
	else:
		tempo = gotowa.tempo
		hud.belka.tryb_proby = true
	pole.odswiez()
	hud.odswiez()
	hud.pokaz_bohatera(null, false)
	zaslona.color.a = 1.0
	var tw := create_tween()
	tw.tween_property(zaslona, "color:a", 0.0, 0.55 if gotowa == null else 0.2)
	await tw.finished
	if gotowa == null:
		hud.baner_pokaz("Pokój %d · %s" % [w.pokoj, w.nazwa_pokoju()], Styl.ZLOTO, 1.05)
		await create_tween().tween_interval(0.85).finished
	_tura()

## Tweeny są związane z widokiem, więc wyłączenie jego przetwarzania
## wstrzymuje też przejścia, autopilota i zapowiedzi między turami.
func zatrzymaj(wstrzymaj: bool) -> void:
	if _zamrozony == wstrzymaj:
		return
	_zamrozony = wstrzymaj
	dzwieki.pauza(wstrzymaj)
	if stan == "zblizenie":
		_zegar.zmien(Time.get_ticks_usec(), 0.0 if wstrzymaj else tempo)
	process_mode = PROCESS_MODE_DISABLED if wstrzymaj else PROCESS_MODE_INHERIT
	if wstrzymaj:
		hud.opis.hide()

func ustaw_tempo(mnoznik: float) -> void:
	tempo = clampf(mnoznik, 0.25, 2.0)
	if stan == "zblizenie" and not _zamrozony:
		_zegar.zmien(Time.get_ticks_usec(), tempo)

func przerwij() -> void:
	dzwieki.anuluj_akcje()
	stan = "koniec"
	process_mode = PROCESS_MODE_DISABLED
	nakladki.hide()
	hide()

# --------------------------------------------------------------- tury

func _tura() -> void:
	stan = "czekaj"
	_ostatni_cel = null
	wybrany_nr = 0
	przedmiot_do_uzycia = -1
	pole.zaznaczalne = []
	pole.podswietlony = null
	var w := bitwa.wynik()
	if w != "":
		_zakoncz_walke(w)
		return
	var runda := bitwa.runda
	var przed_tura: Dictionary = dzwieki.migawka(bitwa)
	var t := bitwa.nastepna_tura()
	if t.is_empty():
		_zakoncz_walke(bitwa.wynik())
		return
	if bitwa.runda != runda:
		hud.baner_pokaz("Runda %d" % bitwa.runda, Styl.PERGAMIN, 0.7)
	dzwieki.tura(t, przed_tura)
	aktywny = t.kto
	pole.aktywny = aktywny
	pole.odswiez()
	hud.odswiez()
	if t.pominieta:
		hud.baner_pokaz("%s traci turę · %s" % [aktywny.nazwa(), t.powod], Color("#c8a0e0"))
		hud.pokaz_bohatera(null, false)
		await create_tween().tween_interval(1.1).finished
		_tura()
		return
	if aktywny.bohater():
		stan = "wybor_czaru"
		hud.pokaz_bohatera(aktywny, siec == null)
		hud.podpowiedz_ustaw("Wybierz czar  1–5" + ("     ·     Przedmiot  Z–N" if not aktywny.przedmioty.is_empty() else ""))
		if siec:
			hud.podpowiedz_ustaw("Czekasz na drużynę…")
			siec.tura(aktywny, wyprawa, {})
		elif autopilot:
			_tura_autopilota()
		elif trening:
			_wybierz_czar(trening)
			hud.podpowiedz_ustaw("Trening    ·    Enter lub kliknij cel    ·    Esc cofa wybór")
	else:
		stan = "czekaj"
		hud.pokaz_bohatera(null, false)
		hud.podpowiedz_ustaw("")
		var z := bitwa.zamiar(aktywny)
		if z.is_empty():
			_tura()
			return
		pole.zaznaczalne = [z.cel]
		pole.podswietlony = z.cel
		hud.baner_pokaz("%s: %s → %s" % [aktywny.nazwa(), bitwa.czary(aktywny)[z.nr - 1].nazwa, z.cel.nazwa()], Color("#f0b080"), 0.9)
		await create_tween().tween_interval(0.65).finished
		akcja = bitwa.start_czaru(aktywny, z.nr, z.cel)
		stan = "wybor_obrony"
		hud.pokaz_bohatera(z.cel, false)
		hud.pokaz_obrone(akcja)
		hud.podpowiedz_ustaw("Wybierz obronę     ·     Q lub E")
		if siec:
			hud.podpowiedz_ustaw("Czekasz na drużynę…")
			siec.tura(z.cel, wyprawa, akcja)
		elif autopilot:
			_tura_autopilota()

func _oddaj_ture() -> void:
	if is_queued_for_deletion() or stan not in ["wybor_czaru","wybor_obrony"]:
		return
	var moja := siec.moja_tura()
	if stan == "wybor_czaru":
		hud.pokaz_bohatera(aktywny, moja)
	else:
		hud.obrona_panel.modulate.a = 1.0 if moja else 0.74
	var napis := "Wybierz czar 1–5" if stan == "wybor_czaru" else "Wybierz obronę Q lub E"
	if moja:
		hud.podpowiedz_ustaw("Twoja tura    ·    " + napis)
	else:
		hud.podpowiedz_ustaw("Gracz %d    ·    %s" % [siec.numer_gracza(siec.steruje), "wybiera czar" if stan == "wybor_czaru" else "wybiera obronę"])

func _moge() -> bool:
	return not siec or _odbiera or siec.moja_tura()

## Zdalna decyzja musi przejść te same reguły co kliknięcie miejscowe.
## W szczególności indeks rzeczy nie może wskazać slotu po jego zużyciu.
func powtorz(typ: String, nr: int, cel: String) -> bool:
	if not siec or siec.moja_tura() or stan not in ["wybor_czaru","wybor_obrony"]:
		return false
	var osoba: Jednostka
	if typ != "obrona" and cel.is_valid_int():
		for j in bitwa.wszyscy():
			if j.id == int(cel):
				osoba = j
	match typ:
		"czar":
			if stan != "wybor_czaru" or nr < 1 or nr > 5 or bitwa.blokada(aktywny,nr) != "" or not osoba in bitwa.cele(aktywny):
				return false
		"rzecz":
			if stan != "wybor_czaru" or bitwa.mozna_uzyc(aktywny,nr) != "" or not osoba in bitwa.cele_przedmiotu(aktywny,nr):
				return false
		"obrona":
			if stan != "wybor_obrony" or not bitwa.dostepne_obrony(akcja.cel).any(func(o: Dictionary) -> bool: return o.obrona.id == cel and o.powod == ""):
				return false
		_:
			return false
	hud.karta.hide()
	hud.dziennik.hide()
	_odbiera = true
	if typ == "obrona":
		_wybierz_obrone(cel)
	else:
		if typ == "czar":
			_wybierz_czar(nr)
		else:
			_wybierz_przedmiot(nr)
		if stan == "wybor_celu":
			_klik_pola(osoba)
		if stan == "wybor_czaru":
			_oddaj_ture()
	_odbiera = false
	return true

func _wybierz_czar(nr: int) -> void:
	if not _moge() or stan not in ["wybor_czaru", "wybor_celu"] or aktywny == null:
		return
	if bitwa.blokada(aktywny, nr) != "":
		hud.baner_pokaz(bitwa.blokada(aktywny, nr), Color("#e09080"), 0.6)
		dzwieki.ui("odmowa")
		return
	wybrany_nr = nr
	przedmiot_do_uzycia = -1
	hud._wybrany_czar = nr
	hud.odswiez()
	stan = "wybor_celu"
	pole.zaznaczalne = bitwa.cele(aktywny)
	var czar: Dictionary = bitwa.czary(aktywny)[nr - 1]
	hud.podpowiedz_ustaw("%s    ·    Wskaż cel    ·    ← → i Enter" % czar.nazwa)
	if pole.zaznaczalne.size() > 0 and not pole.zaznaczalne.has(pole.podswietlony):
		pole.podswietlony = pole.zaznaczalne[0]
	_ostatni_cel = pole.podswietlony
	dzwieki.ui("wybor_karty")

func _wybierz_przedmiot(indeks: int) -> void:
	if not _moge() or stan not in ["wybor_czaru", "wybor_celu"] or aktywny == null:
		return
	var powod := bitwa.mozna_uzyc(aktywny, indeks)
	if powod != "":
		dzwieki.ui("odmowa")
		hud.baner_pokaz(powod, Color("#e09080"), 0.6)
		return
	var wpis: Dictionary = aktywny.przedmioty[indeks].wpis
	var rodzaj_celu: String = wpis.get("cel", "ja")
	var cele := bitwa.cele_przedmiotu(aktywny, indeks)
	if cele.is_empty():
		dzwieki.ui("odmowa")
		return
	if rodzaj_celu == "ja" or (cele.size() == 1 and cele[0] == aktywny):
		if siec and not _odbiera:
			siec.wyslij("rzecz", indeks, str(aktywny.id))
		var przed: Dictionary = dzwieki.migawka(bitwa)
		var txt := bitwa.uzyj_przedmiotu(aktywny, indeks)
		hud.baner_pokaz("%s%s" % [wpis.nazwa, (" · " + txt) if txt != "" else ""], Color("#a0d0f0"), 0.9)
		dzwieki.uzycie(wpis, przed, aktywny)
		# Zużycie ostatniego ładunku może przesunąć indeks poprzednio wybranej rzeczy.
		if stan == "wybor_celu":
			przedmiot_do_uzycia = -1
			wybrany_nr = 0
			stan = "wybor_czaru"
			pole.zaznaczalne = []
			hud.podpowiedz_ustaw("Tura: %s · wybierz czar 1–5" % aktywny.nazwa())
		pole.odswiez()
		hud.pokaz_bohatera(aktywny, true)
		hud.odswiez()
		_po_przedmiocie()
		return
	przedmiot_do_uzycia = indeks
	hud._wybrany_czar = 0
	hud.odswiez()
	stan = "wybor_celu"
	pole.zaznaczalne = cele
	pole.podswietlony = cele[0]
	_ostatni_cel = cele[0]
	dzwieki.ui("wybor_karty")
	hud.podpowiedz_ustaw("%s · wybierz cel · Esc cofa" % wpis.nazwa)

## Przedmiot nie kończy tury, ale może zakończyć walkę (np. Sól gromnicza dobija).
func _po_przedmiocie() -> void:
	if bitwa.wynik() != "":
		_zakoncz_walke(bitwa.wynik())

func _najechano(j: Jednostka) -> void:
	if stan == "wybor_celu" and j != null and pole.zaznaczalne.has(j):
		if _ostatni_cel != j:
			dzwieki.ui("karta")
			_ostatni_cel = j
		pole.podswietlony = j

func _klik_pola(j: Jednostka) -> void:
	if hud.karta.visible or hud.dziennik.visible:
		return
	if stan == "wybor_celu" and pole.zaznaczalne.has(j):
		if not _moge():
			return
		if przedmiot_do_uzycia >= 0:
			if bitwa.mozna_uzyc(aktywny, przedmiot_do_uzycia) != "" or not bitwa.cele_przedmiotu(aktywny, przedmiot_do_uzycia).has(j):
				dzwieki.ui("odmowa")
				przedmiot_do_uzycia = -1
				stan = "wybor_czaru"
				pole.zaznaczalne = []
				hud.podpowiedz_ustaw("Tura: %s · wybierz czar 1–5" % aktywny.nazwa())
				return
			var wpis: Dictionary = aktywny.przedmioty[przedmiot_do_uzycia].wpis
			if siec and not _odbiera:
				siec.wyslij("rzecz", przedmiot_do_uzycia, str(j.id))
			var przed: Dictionary = dzwieki.migawka(bitwa)
			var txt := bitwa.uzyj_przedmiotu(aktywny, przedmiot_do_uzycia, j)
			hud.baner_pokaz("%s → %s%s" % [wpis.nazwa, j.nazwa(), (" · " + txt) if txt != "" else ""], Color("#a0d0f0"), 0.9)
			dzwieki.uzycie(wpis, przed, aktywny)
			przedmiot_do_uzycia = -1
			stan = "wybor_czaru"
			pole.zaznaczalne = []
			pole.odswiez()
			hud.pokaz_bohatera(aktywny, true)
			hud.podpowiedz_ustaw("Wybierz czar  1–5")
			_po_przedmiocie()
			return
		pole.zaznaczalne = []
		if siec and not _odbiera:
			siec.wyslij("czar", wybrany_nr, str(j.id))
		akcja = bitwa.start_czaru(aktywny, wybrany_nr, j)
		_do_zblizenia()
	elif stan in ["wybor_czaru", "wybor_obrony"] and j != null and Input.is_key_pressed(KEY_SHIFT):
		hud.pokaz_karte(j)

func _wybierz_obrone(id: String) -> void:
	if not _moge() or stan != "wybor_obrony":
		return
	var powod := "Niedostępna obrona"
	for o in bitwa.dostepne_obrony(akcja.cel):
		if o.obrona.id == id:
			powod = o.powod
	if powod != "":
		dzwieki.ui("odmowa")
		hud.baner_pokaz(powod, Styl.ZAR, 0.6)
		return
	if siec and not _odbiera:
		siec.wyslij("obrona", 0, id)
	bitwa.wybierz_obrone(akcja, id)
	hud.ukryj_obrone()
	pole.zaznaczalne = []
	_do_zblizenia()

# ------------------------------------------------------------ zbliżenie

func _do_zblizenia() -> void:
	stan = "przejscie"
	hud.zblizenie_start()
	hud.podpowiedz_ustaw("")
	var kto: Jednostka = akcja.kto
	var cel: Jednostka = akcja.cel
	var okn := bitwa.okna(akcja)
	var klawisze: Array = akcja.czar.klawisze if akcja.atak else akcja.czar.klawisze_obrony
	var lustro: bool = not akcja.atak and akcja.tryb == "unik" and bitwa.rng.randf() < 0.5
	var proba := bitwa as ModelF01
	var tryb := proba.ocena if proba != null else (auto_ocena if autopilot else "manual")
	rytm = Rytm.new(akcja.czar.t, klawisze, akcja.atak, okn, tryb, lustro, okn.opanowanie)
	# Kamera najeżdża na parę, reszta pola gaśnie.
	var srodek: Vector2 = (pole.pozycja(kto) + pole.pozycja(cel)) * 0.5 + Vector2(0, -130)
	var s := 1.0 if Ustawienia.ogranicz_ruch else 1.6
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_property(_kamera, "scale", Vector2.ONE * s, 0.55)
	tw.tween_property(_kamera, "position", Vector2.ZERO if Ustawienia.ogranicz_ruch else Vector2(800, 450) - srodek * s, 0.55)
	for j in pole.aktorzy:
		if j != kto and j != cel:
			tw.tween_property(pole.aktorzy[j], "modulate:a", 0.0, 0.35)
			tw.tween_property(pole.cienie[j], "modulate:a", 0.0, 0.35)
	tw.tween_property(hud.dol, "modulate:a", 0.0, 0.3)
	tw.tween_property(hud.gora, "modulate:a", 0.0, 0.3)
	tw.tween_property(nakladka_pola, "modulate:a", 0.0, 0.3)
	tw.tween_property(zaslona, "color:a", 1.0, 0.55)
	dzwieki.ui("zmiana")
	pole.set_process(false)
	await tw.finished
	zblizenie.gesty.obserwator = siec != null and not siec.moja_tura()
	zblizenie.przygotuj(akcja, rytm, wyprawa.pokoj, Ustawienia.jakosc_lekka)
	pole.visible = false
	zblizenie.visible = true
	var tw2 := create_tween()
	tw2.tween_property(zaslona, "color:a", 0.0, 0.35)
	await tw2.finished
	dzwieki.start_akcji(akcja, rytm, bitwa, tempo, not zblizenie.gesty.obserwator)
	_zegar.start(Time.get_ticks_usec(), tempo)
	_koniec_ms = 0.0
	stan = "zblizenie"

func _ms() -> float:
	return _zegar.ms(Time.get_ticks_usec())

func pomiary() -> String:
	var wpisy := PackedStringArray(["%d FPS  ·  ×%.2f  ·  Runda %d" % [Engine.get_frames_per_second(), tempo, bitwa.runda]])
	if rytm != null:
		if stan == "zblizenie":
			wpisy.append("%d ms  ·  klatka %.1f / 288" % [_ms(), rytm.klatka(_ms())])
		for w in rytm.wiersze:
			if w != null:
				wpisy.append("%s   %s   %+d ms" % [Rytm.etykieta(w.key), Styl.NAZWY_OCEN[w.grade], w.offset])
		if akcja.has("widziane"):
			wpisy.append("Kontakty %d / 3   ·   %d obr." % [akcja.widziane, akcja.obrazenia])
	return "\n".join(wpisy)

func _process(delta: float) -> void:
	_czas += delta
	_pomiar.visible = czeka_proba or (bitwa is ModelF01 and bitwa.pomiary)
	if czeka_proba:
		_pomiar.position = Vector2(24, 20)
		_pomiar.text = "Pracownia otworzy się po rytuale  ·  F2 anuluje"
	elif _pomiar.visible:
		_pomiar.position = Vector2(18, 20) if stan == "zblizenie" else Vector2(400, 78)
		_pomiar.text = pomiary() if stan == "zblizenie" else "%d FPS   ×%.2f" % [Engine.get_frames_per_second(), tempo]
	if stan != "zblizenie":
		return
	var ms := _ms()
	if siec:
		if siec.moja_tura():
			siec.gest(ms)
		else:
			ms = siec.odtworz(rytm, delta)
	rytm.postep(ms)
	if akcja.atak and rytm.czeka_na_puszczenie(ms) and ms > rytm.czasy[3] + 2600.0:
		rytm.wymus_puszczenie(ms)
		dzwieki.po_limicie()
	dzwieki.klatka(rytm, ms, tempo)
	for w in rytm.zabierz_nowe():
		zblizenie.znaki.ocena(w)
		hud.ocen_gest(w)
	var f := rytm.klatka(ms)
	# Kontakty: w ataku według klatki, w obronie gdy ocena jest pewna.
	var t: Array = akcja.czar.t
	for i in range(3):
		if akcja.widziane != i:
			continue
		var gotowe := f >= float(t[4 + i])
		if not akcja.atak:
			gotowe = gotowe and rytm.rozstrzygniety(i, ms)
		if gotowe:
			var w := bitwa.kontakt(akcja, i, rytm.oceny, rytm.moc)
			if not w.is_empty():
				zblizenie.trafienie(i, w)
				dzwieki.kontakt(akcja, w)
	CzaryF01.po_kontaktach(bitwa, akcja, rytm.oceny)
	zblizenie.klatka(minf(f, 288.0), ms, _czas)
	if f >= 288.0 and akcja.widziane >= 3:
		if _koniec_ms == 0.0:
			_koniec_ms = ms
		elif ms - _koniec_ms > 250.0 and (not siec or siec.moja_tura() or siec._koniec):
			if siec and siec.moja_tura():
				siec.gest(ms, "", false, true)
			_z_powrotem()

func _z_powrotem() -> void:
	stan = "przejscie"
	var podsumowanie := CzaryF01.podsumowanie(bitwa, akcja, rytm.oceny)
	dzwieki.koniec_akcji(akcja)
	koniec_rytualu.emit()
	var tw := create_tween()
	tw.tween_property(zaslona, "color:a", 1.0, 0.3)
	await tw.finished
	zblizenie.visible = false
	for plotno: SubViewport in zblizenie.obraz.plotna:
		plotno.render_target_update_mode = SubViewport.UPDATE_DISABLED
	pole.visible = true
	pole.set_process(true)
	for j in pole.aktorzy:
		pole.aktorzy[j].modulate.a = 1.0 if j.zyje() else pole.aktorzy[j].modulate.a
		pole.cienie[j].modulate.a = pole.aktorzy[j].modulate.a
	_kamera.scale = Vector2.ONE
	_kamera.position = Vector2.ZERO
	pole.odswiez()
	hud.odswiez()
	var tw2 := create_tween().set_parallel(true)
	tw2.tween_property(zaslona, "color:a", 0.0, 0.4)
	tw2.tween_property(hud.dol, "modulate:a", 1.0, 0.4)
	tw2.tween_property(hud.gora, "modulate:a", 1.0, 0.4)
	tw2.tween_property(nakladka_pola, "modulate:a", 1.0, 0.4)
	await tw2.finished
	hud.podpowiedz_ustaw(podsumowanie)
	await create_tween().tween_interval(0.75).finished
	_tura()

func _zakoncz_walke(w: String) -> void:
	stan = "koniec"
	hud.pokaz_bohatera(null, false)
	hud.podpowiedz_ustaw("")
	pole.aktywny = null
	if w == "wygrana":
		hud.baner_pokaz("Zwycięstwo", Styl.ZLOTO, 1.6)
		dzwieki.zwyciestwo(wyprawa.druzyna)
	else:
		hud.baner_pokaz("Drużyna poległa", Styl.KREW, 1.6)
		dzwieki.scena("przegrana", wyprawa.pokoj)
	await create_tween().tween_interval(1.8).finished
	koniec.emit(w)

# --------------------------------------------------------------- wejście

func _input(e: InputEvent) -> void:
	if _zamrozony or is_queued_for_deletion():
		return
	if _wstep and e is InputEventKey and e.pressed and not e.echo and e.physical_keycode in [KEY_ENTER,KEY_SPACE]:
		_wstep.koncz()
		get_viewport().set_input_as_handled()
		return
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if hud.karta.visible or hud.dziennik.visible:
			hud.karta.hide()
			hud.dziennik.hide()
		elif stan == "wybor_celu":
			dzwieki.ui("cofnij")
			stan = "wybor_czaru"
			wybrany_nr = 0
			przedmiot_do_uzycia = -1
			hud._wybrany_czar = 0
			pole.zaznaczalne = []
			hud.odswiez()
			hud.podpowiedz_ustaw("Wybierz czar  1–5")
		else:
			pauza.emit()
		return
	if stan == "zblizenie" and e is InputEventKey and not e.echo:
		if not _moge():
			return
		var k := _klawisz(e as InputEventKey)
		if k != "":
			var moment := _ms()
			if siec:
				siec.gest(moment, k, e.pressed)
			rytm.wejscie(k, e.pressed, moment)
			dzwieki.wejscie(rytm, moment)
			get_viewport().set_input_as_handled()
		return
	if not (e is InputEventKey and e.pressed and not e.echo):
		return
	var kod: Key = (e as InputEventKey).physical_keycode
	if kod not in [KEY_TAB, KEY_L] and (hud.karta.visible or hud.dziennik.visible):
		return
	if stan not in ["wybor_czaru","wybor_celu","wybor_obrony"]:
		return
	match kod:
		KEY_TAB:
			hud.przelacz_karte(pole.podswietlony if pole.podswietlony != null else hud.bohater)
			get_viewport().set_input_as_handled()
		KEY_L:
			hud.dziennik.visible = not hud.dziennik.visible
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5:
			_wybierz_czar(int(kod - KEY_0))
		KEY_Z, KEY_X, KEY_C, KEY_V, KEY_B, KEY_N:
			var i: int = [KEY_Z, KEY_X, KEY_C, KEY_V, KEY_B, KEY_N].find(kod)
			_wybierz_przedmiot(i)
		KEY_Q:
			if stan == "wybor_obrony":
				var o := Katalog.obrona_postaci(akcja.cel.id)
				if not o.is_empty(): _wybierz_obrone(o.id)
		KEY_E:
			if stan == "wybor_obrony": _wybierz_obrone("unik")
		KEY_LEFT, KEY_RIGHT:
			if stan == "wybor_celu" and not pole.zaznaczalne.is_empty():
				var lista: Array = pole.zaznaczalne.duplicate()
				lista.sort_custom(func(a: Jednostka, b: Jednostka) -> bool: return pole.pozycja(a).x < pole.pozycja(b).x)
				var i := lista.find(pole.podswietlony)
				i = (i + (1 if kod == KEY_RIGHT else -1) + lista.size()) % lista.size()
				_najechano(lista[i])
		KEY_ENTER, KEY_KP_ENTER:
			if stan == "wybor_celu" and _ostatni_cel != null:
				_klik_pola(_ostatni_cel)
				get_viewport().set_input_as_handled()

func _tura_autopilota() -> void:
	var jednostka := aktywny
	await create_tween().tween_interval(0.48).finished
	if not autopilot or jednostka != aktywny:
		return
	if stan == "wybor_obrony":
		var opcje := bitwa.dostepne_obrony(akcja.cel)
		_wybierz_obrone(opcje[0].obrona.id if opcje[0].powod == "" else "unik")
	elif stan == "wybor_czaru":
		var plan := bitwa.plan_si(aktywny)
		if plan.is_empty():
			return
		_wybierz_czar(plan.nr)
		await create_tween().tween_interval(0.35).finished
		if autopilot and stan == "wybor_celu" and wybrany_nr == plan.nr and przedmiot_do_uzycia < 0:
			_klik_pola(plan.cel)
	elif stan == "wybor_celu" and pole.podswietlony != null:
		_klik_pola(pole.podswietlony)

func _klawisz(e: InputEventKey) -> String:
	match e.physical_keycode:
		KEY_SPACE: return "Space"
		KEY_SHIFT: return "Shift"
	var znak := OS.get_keycode_string(e.physical_keycode)
	if znak.length() == 1:
		return znak.to_upper()
	return ""
