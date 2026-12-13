extends Node2D
## Prowadzi jedną walkę: tury, wybór czaru i celu, obrona, przejście
## z pola bitwy do zbliżenia i z powrotem. Zasady liczy Bitwa.

signal koniec(wynik: String)

const Pole = preload("res://skrypty/widok/pole.gd")
const Zblizenie = preload("res://skrypty/widok/zblizenie.gd")
const Hud = preload("res://skrypty/widok/hud.gd")
const Dzwieki = preload("res://skrypty/widok/dzwieki.gd")

var bitwa: Bitwa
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
var _start_us := 0
var _koniec_ms := 0.0
var _czas := 0.0
var _kamera := Node2D.new()

func _ready() -> void:
	add_child(_kamera)
	pole = Pole.new()
	_kamera.add_child(pole)
	zblizenie = Zblizenie.new()
	zblizenie.visible = false
	add_child(zblizenie)
	add_child(nakladki)
	nakladka_pola.set_anchors_preset(Control.PRESET_FULL_RECT)
	nakladka_pola.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nakladki.add_child(nakladka_pola)
	hud = Hud.new()
	nakladki.add_child(hud)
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

func rozpocznij(w: Wyprawa) -> void:
	wyprawa = w
	bitwa = w.nowa_walka()
	dzwieki.scena("walka", w.pokoj)
	pole.ustaw(bitwa, w.pokoj, nakladka_pola)
	hud.ustaw(bitwa, w)
	bitwa.rozpocznij()
	pole.odswiez()
	hud.odswiez()
	hud.pokaz_bohatera(null, false)
	zaslona.color.a = 1.0
	var tw := create_tween()
	tw.tween_property(zaslona, "color:a", 0.0, 0.6)
	await tw.finished
	hud.baner_pokaz("Pokój %d · %s" % [w.pokoj, w.nazwa_pokoju()], Styl.ZLOTO, 1.4)
	await get_tree().create_timer(1.2).timeout
	_tura()

# --------------------------------------------------------------- tury

func _tura() -> void:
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
		await get_tree().create_timer(1.1).timeout
		_tura()
		return
	if aktywny.bohater():
		stan = "wybor_czaru"
		hud.pokaz_bohatera(aktywny, true)
		hud.podpowiedz_ustaw("Tura: %s · wybierz czar 1–5, przedmiot (Z–N) albo kartę postaci (Tab)" % aktywny.nazwa())
		if autopilot:
			await get_tree().create_timer(0.3).timeout
			var plan := bitwa.plan_si(aktywny)
			_wybierz_czar(plan.nr)
			await get_tree().create_timer(0.2).timeout
			_klik_pola(plan.cel)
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
		await get_tree().create_timer(0.9).timeout
		akcja = bitwa.start_czaru(aktywny, z.nr, z.cel)
		stan = "wybor_obrony"
		hud.pokaz_bohatera(z.cel, false)
		hud.pokaz_obrone(akcja)
		hud.podpowiedz_ustaw("Obrona: Q — czar obronny, E — unik")
		if autopilot:
			await get_tree().create_timer(0.25).timeout
			var opcje := bitwa.dostepne_obrony(z.cel)
			_wybierz_obrone(opcje[0].obrona.id if opcje[0].powod == "" else "unik")

func _wybierz_czar(nr: int) -> void:
	if stan not in ["wybor_czaru", "wybor_celu"] or aktywny == null:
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
	var zasieg := "Zwarcie sięga tylko pól przy środku" if aktywny.rola == "zwarcie" else "Dystans sięga każdego"
	hud.podpowiedz_ustaw("%s · wybierz cel (klik, ←/→ i Enter) · %s · Esc cofa" % [czar.nazwa, zasieg])
	if pole.zaznaczalne.size() > 0 and not pole.zaznaczalne.has(pole.podswietlony):
		pole.podswietlony = pole.zaznaczalne[0]
	dzwieki.ui("wybor_karty")

func _wybierz_przedmiot(indeks: int) -> void:
	if stan not in ["wybor_czaru", "wybor_celu"] or aktywny == null:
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
		var przed: Dictionary = dzwieki.migawka(bitwa)
		var txt := bitwa.uzyj_przedmiotu(aktywny, indeks)
		hud.baner_pokaz("%s%s" % [wpis.nazwa, (" · " + txt) if txt != "" else ""], Color("#a0d0f0"), 0.9)
		dzwieki.uzycie(wpis, przed, aktywny)
		# Zużycie ostatniego ładunku może przesunąć indeks poprzednio wybranej rzeczy.
		if przedmiot_do_uzycia >= 0:
			przedmiot_do_uzycia = -1
			stan = "wybor_czaru"
			pole.zaznaczalne = []
			hud.podpowiedz_ustaw("Tura: %s · wybierz czar 1–5" % aktywny.nazwa())
		pole.odswiez()
		hud.pokaz_bohatera(aktywny, true)
		hud.odswiez()
		_po_przedmiocie()
		return
	przedmiot_do_uzycia = indeks
	stan = "wybor_celu"
	pole.zaznaczalne = cele
	pole.podswietlony = cele[0]
	hud.podpowiedz_ustaw("%s · wybierz cel · Esc cofa" % wpis.nazwa)

## Przedmiot nie kończy tury, ale może zakończyć walkę (np. Sól gromnicza dobija).
func _po_przedmiocie() -> void:
	if bitwa.wynik() != "":
		_zakoncz_walke(bitwa.wynik())

func _najechano(j: Jednostka) -> void:
	if stan == "wybor_celu" and j != null and pole.zaznaczalne.has(j):
		pole.podswietlony = j

func _klik_pola(j: Jednostka) -> void:
	if stan == "wybor_celu" and pole.zaznaczalne.has(j):
		if przedmiot_do_uzycia >= 0:
			if bitwa.mozna_uzyc(aktywny, przedmiot_do_uzycia) != "" or not bitwa.cele_przedmiotu(aktywny, przedmiot_do_uzycia).has(j):
				dzwieki.ui("odmowa")
				przedmiot_do_uzycia = -1
				stan = "wybor_czaru"
				pole.zaznaczalne = []
				hud.podpowiedz_ustaw("Tura: %s · wybierz czar 1–5" % aktywny.nazwa())
				return
			var wpis: Dictionary = aktywny.przedmioty[przedmiot_do_uzycia].wpis
			var przed: Dictionary = dzwieki.migawka(bitwa)
			var txt := bitwa.uzyj_przedmiotu(aktywny, przedmiot_do_uzycia, j)
			hud.baner_pokaz("%s → %s%s" % [wpis.nazwa, j.nazwa(), (" · " + txt) if txt != "" else ""], Color("#a0d0f0"), 0.9)
			dzwieki.uzycie(wpis, przed, aktywny)
			przedmiot_do_uzycia = -1
			stan = "wybor_czaru"
			pole.zaznaczalne = []
			pole.odswiez()
			hud.pokaz_bohatera(aktywny, true)
			_po_przedmiocie()
			return
		pole.zaznaczalne = []
		akcja = bitwa.start_czaru(aktywny, wybrany_nr, j)
		_do_zblizenia()
	elif stan in ["wybor_czaru", "czekaj", "wybor_obrony"] and j != null and Input.is_key_pressed(KEY_SHIFT):
		hud.pokaz_karte(j)

func _wybierz_obrone(id: String) -> void:
	if stan != "wybor_obrony":
		return
	for o in bitwa.dostepne_obrony(akcja.cel):
		if o.obrona.id == id and o.powod != "":
			return
	bitwa.wybierz_obrone(akcja, id)
	hud.ukryj_obrone()
	pole.zaznaczalne = []
	_do_zblizenia()

# ------------------------------------------------------------ zbliżenie

func _do_zblizenia() -> void:
	stan = "przejscie"
	hud.podpowiedz_ustaw("")
	var kto: Jednostka = akcja.kto
	var cel: Jednostka = akcja.cel
	var okn := bitwa.okna(akcja)
	var klawisze: Array = akcja.czar.klawisze if akcja.atak else akcja.czar.klawisze_obrony
	var lustro: bool = not akcja.atak and akcja.tryb == "unik" and bitwa.rng.randf() < 0.5
	rytm = Rytm.new(akcja.czar.t, klawisze, akcja.atak, okn, auto_ocena if autopilot else "manual", lustro, okn.opanowanie)
	# Kamera najeżdża na parę, reszta pola gaśnie.
	var srodek: Vector2 = (pole.pozycja(kto) + pole.pozycja(cel)) * 0.5 + Vector2(0, -130)
	var s := 1.75
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_property(_kamera, "scale", Vector2.ONE * s, 0.55)
	tw.tween_property(_kamera, "position", Vector2(800, 450) - srodek * s, 0.55)
	for j in pole.aktorzy:
		if j != kto and j != cel:
			tw.tween_property(pole.aktorzy[j], "modulate:a", 0.0, 0.35)
	tw.tween_property(hud.dol, "modulate:a", 0.0, 0.3)
	tw.tween_property(hud.gora, "modulate:a", 0.0, 0.3)
	tw.tween_property(nakladka_pola, "modulate:a", 0.0, 0.3)
	tw.tween_property(zaslona, "color:a", 1.0, 0.55)
	dzwieki.ui("zmiana")
	await tw.finished
	zblizenie.przygotuj(akcja, rytm, wyprawa.pokoj, Ustawienia.jakosc_lekka)
	pole.visible = false
	zblizenie.visible = true
	var tw2 := create_tween()
	tw2.tween_property(zaslona, "color:a", 0.0, 0.35)
	await tw2.finished
	dzwieki.start_akcji(akcja, rytm, bitwa)
	_start_us = Time.get_ticks_usec()
	_koniec_ms = 0.0
	stan = "zblizenie"

func _ms() -> float:
	return (Time.get_ticks_usec() - _start_us) / 1000.0

func _process(delta: float) -> void:
	_czas += delta
	if stan != "zblizenie":
		return
	var ms := _ms()
	rytm.postep(ms)
	if akcja.atak and rytm.czeka_na_puszczenie(ms) and ms > rytm.czasy[3] + 2600.0:
		rytm.wymus_puszczenie(ms)
		dzwieki.po_limicie()
	dzwieki.klatka(rytm, ms)
	for w in rytm.zabierz_nowe():
		zblizenie.znaki.ocena(w)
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
	zblizenie.klatka(minf(f, 288.0), ms, _czas)
	if f >= 288.0 and akcja.widziane >= 3:
		if _koniec_ms == 0.0:
			_koniec_ms = ms
		elif ms - _koniec_ms > 250.0:
			_z_powrotem()

func _z_powrotem() -> void:
	stan = "przejscie"
	var podsumowanie := bitwa.zakoncz(akcja, rytm.oceny)
	dzwieki.koniec_akcji(akcja)
	var tw := create_tween()
	tw.tween_property(zaslona, "color:a", 1.0, 0.3)
	await tw.finished
	zblizenie.visible = false
	pole.visible = true
	for j in pole.aktorzy:
		pole.aktorzy[j].modulate.a = 1.0 if j.zyje() else pole.aktorzy[j].modulate.a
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
	await get_tree().create_timer(0.35).timeout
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
	await get_tree().create_timer(2.2).timeout
	koniec.emit(w)

# --------------------------------------------------------------- wejście

func _input(e: InputEvent) -> void:
	if stan == "zblizenie" and e is InputEventKey and not e.echo:
		var k := _klawisz(e as InputEventKey)
		if k != "":
			var moment := _ms()
			rytm.wejscie(k, e.pressed, moment)
			dzwieki.wejscie(rytm, moment)
			get_viewport().set_input_as_handled()
		return
	if not (e is InputEventKey and e.pressed and not e.echo):
		return
	var kod: Key = (e as InputEventKey).physical_keycode
	match kod:
		KEY_TAB:
			hud.przelacz_karte(pole.podswietlony if pole.podswietlony != null and stan != "wybor_czaru" else (aktywny if aktywny and aktywny.bohater() else pole.podswietlony))
		KEY_L:
			hud.dziennik.visible = not hud.dziennik.visible
		KEY_ESCAPE:
			if stan == "wybor_celu":
				dzwieki.ui("cofnij")
				stan = "wybor_czaru"
				wybrany_nr = 0
				przedmiot_do_uzycia = -1
				hud._wybrany_czar = 0
				pole.zaznaczalne = []
				hud.odswiez()
				hud.podpowiedz_ustaw("Tura: %s · wybierz czar 1–5" % aktywny.nazwa())
			elif hud.karta.visible:
				hud.karta.visible = false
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
				pole.podswietlony = lista[i]
		KEY_ENTER, KEY_KP_ENTER:
			if stan == "wybor_celu" and pole.podswietlony != null:
				_klik_pola(pole.podswietlony)
		KEY_F2:
			autopilot = not autopilot
			hud.baner_pokaz("Autopilot: %s" % ("włączony" if autopilot else "wyłączony"), Styl.POPIOL, 0.8)
			if autopilot and stan == "wybor_czaru":
				_tura_autopilota()
			elif autopilot and stan == "wybor_obrony":
				_wybierz_obrone("unik")

func _tura_autopilota() -> void:
	var plan := bitwa.plan_si(aktywny)
	_wybierz_czar(plan.nr)
	_klik_pola(plan.cel)

func _klawisz(e: InputEventKey) -> String:
	match e.physical_keycode:
		KEY_SPACE: return "Space"
		KEY_SHIFT: return "Shift"
	var znak := OS.get_keycode_string(e.physical_keycode)
	if znak.length() == 1:
		return znak.to_upper()
	return ""
