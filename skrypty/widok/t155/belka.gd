extends Control
signal pauza
signal proba
var tryb_proby := false
var siec: Node
## Warstwa „Straży nad potokiem” na logicznym płótnie 1600 × 900.
## Odczytuje stan walki. Wyborami i podpowiedzią zarządza właściciel HUD-u.

signal pokaz_opis(tytul: String, opis: String, ikona: Texture2D, pozycja: Vector2)
signal schowaj_opis()
signal pokaz_karte(j: Jednostka)
signal przelacz_dziennik()
signal wskazano(j: Jednostka)

const RZYMSKIE := ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"]
const RZADKOSC := {"srebrny": "Srebrny", "zloty": "Złoty", "pryzmatyczny": "Pryzmatyczny"}
const PORTRET := Rect2(48, 84, 111, 111)
const ZYCIE := Rect2(174, 138, 207, 21)
const SKUPIENIE := Rect2(174, 167, 207, 15)
const KARTA := Vector2(1480, 37)
const DZIENNIK := Vector2(1534, 37)
const OPCJE := Vector2(1426, 37)
const PROBA := Vector2(1372, 37)
const OS_TUR := Vector2(800, 106)
const OS_DAROW := Vector2(1360, 149)
const ROZSTAW := 16.0

var _bitwa: Bitwa
var _wyprawa: Wyprawa
var _postac: Jednostka
var _cel: Jednostka
var _tury: Array[Jednostka] = []
var _pola: Dictionary = {}
var _nad := ""
var _cien := GradientTexture2D.new()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(1600, 900)
	_cien.width = 4
	_cien.height = 256
	_cien.fill_from = Vector2.ZERO
	_cien.fill_to = Vector2(0, 1)
	_cien.gradient = Gradient.new()
	_cien.gradient.colors = PackedColorArray([Color(0.012, 0.024, 0.022, 0.89), Color(0.012, 0.024, 0.022, 0)])
	visibility_changed.connect(_widocznosc)

func _widocznosc() -> void:
	if not is_visible_in_tree() and not _nad.is_empty():
		_wyjscie(_nad)

func odswiez(b: Bitwa, w: Wyprawa, j: Jednostka) -> void:
	_bitwa = b
	_wyprawa = w
	_postac = j if j != null else (b.aktywny if b != null else null)
	_tury.clear()
	if b != null:
		if b.aktywny != null and b.aktywny.zyje():
			_tury.append(b.aktywny)
		# Kolejność przyszłej rundy jest losowana dopiero w Bitwa.nowa_runda().
		for uczestnik in b.kolejka:
			if uczestnik.zyje() and _tury.size() < 8:
				_tury.append(uczestnik)
	_rozstaw_pola()
	if not _nad.is_empty():
		_wejscie(_nad)
	queue_redraw()

## Wołane z pola bitwy. Nie emituje sygnału zwrotnego.
func podswietl(j: Jednostka) -> void:
	if _cel != j:
		_cel = j
		queue_redraw()

func _rozstaw_pola() -> void:
	# Puste fragmenty belki przepuszczają kliknięcia do pola bitwy.
	_pole("pokoj", Rect2(37, 17, 430, 42), _wyprawa != null)
	_pole("runda", Rect2(625, 18, 350, 40), _bitwa != null)
	_pole("zloto", Rect2(1200, 17, 135, 42), _wyprawa != null)
	_pole("pauza", Rect2(OPCJE - Vector2(22, 22), Vector2(44, 44)), true, true)
	_pole("proba", Rect2(PROBA - Vector2(22, 22), Vector2(44, 44)), true, true)
	_pole("karta", Rect2(KARTA - Vector2(22, 22), Vector2(44, 44)), _postac != null, true)
	_pole("dziennik", Rect2(DZIENNIK - Vector2(22, 22), Vector2(44, 44)), true, true)
	_pole("portret", PORTRET, _postac != null, true)
	_pole("imie", Rect2(168, 91, 225, 42), _postac != null, true)
	_pole("hp", ZYCIE.grow(3), _postac != null)
	_pole("sk", SKUPIENIE.grow(3), _postac != null)
	var x := OS_TUR.x - maxf(0.0, _tury.size() - 1) * ROZSTAW * 0.5
	for i in range(_tury.size()):
		x -= _bok_tury(i) * 0.5
	for i in range(8):
		var bok := _bok_tury(i)
		_pole("t%d" % i, Rect2(x, OS_TUR.y - bok * 0.5, bok, bok), i < _tury.size(), true)
		x += bok + ROZSTAW
	var ile := _liczba_darow()
	for i in range(6):
		var px := OS_DAROW.x + (i - (ile - 1) * 0.5) * 68.0
		_pole("a%d" % i, Rect2(px - 30, OS_DAROW.y - 30, 60, 60), i < ile)

func _liczba_darow() -> int:
	if _postac == null or not _postac.bohater():
		return 0
	# W wyprawie jest pięć nagród, szóste pole mieści wariant demonstracyjny.
	return clampi(_postac.augmenty.size(), Wyprawa.AUGMENT_PO.size(), 6)

func _bok_tury(i: int) -> float:
	return 62.0 if i < 2 else 54.0

func _pole(klucz: String, r: Rect2, widoczne: bool, klikalne := false) -> void:
	var p: Control = _pola.get(klucz)
	if p == null:
		p = Control.new()
		p.name = klucz
		p.mouse_filter = Control.MOUSE_FILTER_STOP
		p.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if klikalne else Control.CURSOR_HELP
		p.mouse_entered.connect(_wejscie.bind(klucz))
		p.mouse_exited.connect(_wyjscie.bind(klucz))
		p.gui_input.connect(_klik.bind(klucz))
		add_child(p)
		_pola[klucz] = p
	p.position = r.position
	p.size = r.size
	if not widoczne and _nad == klucz:
		_wyjscie(klucz)
	p.visible = widoczne

func _obszar(klucz: String) -> Rect2:
	var p: Control = _pola[klucz]
	return p.get_rect()

func _klik(event: InputEvent, klucz: String) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if klucz == "pauza":
		_wyjscie(klucz)
		pauza.emit()
	elif klucz == "proba":
		_wyjscie(klucz)
		proba.emit()
	elif klucz == "dziennik":
		_wyjscie(klucz)
		przelacz_dziennik.emit()
	elif klucz in ["karta", "portret", "imie"] or klucz.begins_with("t"):
		var j := _postac
		if klucz.begins_with("t"):
			var n := int(klucz.substr(1))
			if n >= _tury.size():
				return
			j = _tury[n]
		if j != null:
			_wyjscie(klucz)
			pokaz_karte.emit(j)

func _wejscie(klucz: String) -> void:
	if _nad != "" and _nad != klucz:
		_wyjscie(_nad)
	_nad = klucz
	queue_redraw()
	var tytul := ""
	var opis := ""
	var obraz: Texture2D
	match klucz:
		"pauza":
			tytul = "Wspólna wyprawa · Esc" if siec else "Wstrzymaj · Esc"
			opis = "Zobacz przydział bohaterów lub opuść sesję." if siec else "Zatrzymaj walkę lub wróć do menu."
		"proba":
			tytul = "Pracownia · F2"
			opis = "Sprawdzaj ustawienia starć, przedmioty i rytuały na osobnej wyprawie."
			if siec:
				tytul = "Twoi bohaterowie"
				opis = siec.role(siec.numer_gracza(siec.moj_id)-1)
		"pokoj":
			tytul = _wyprawa.nazwa_pokoju()
			opis = "Pokój %d z %d · Szlak popiołu" % [_wyprawa.pokoj, Wyprawa.POKOJE]
			obraz = Styl.ikona("atrybuty.10")
		"runda":
			tytul = "Runda %d" % _bitwa.runda
			opis = "Portrety pokazują kolejne tury w tej rundzie. Wybierz portret, aby otworzyć kartę postaci."
			obraz = Styl.ikona("atrybuty.11")
		"zloto":
			tytul = "Złoto drużyny"
			opis = "Wspólna sakwa · %d" % _wyprawa.zloto
			obraz = Styl.ikona("atrybuty.9")
		"dziennik":
			tytul = "Dziennik walki · L"
			opis = "Wyświetl lub ukryj przebieg ostatnich tur."
			obraz = Styl.svg("log", Styl.ZLOTO, 48)
		"karta", "portret", "imie":
			tytul = _postac.nazwa() + " · Tab"
			opis = String(_postac.dane.get("opis", "")) + "\nKliknij, aby otworzyć kartę postaci."
			obraz = Styl.portret(_postac.id)
		"hp":
			tytul = "Zdrowie · %d / %d" % [ceili(_postac.hp), roundi(_postac.stat("zycie"))]
			opis = "Osłona · %d" % ceili(_postac.oslona)
			obraz = Styl.znak_statu("zycie")
		"sk":
			tytul = "Skupienie · %d / %d" % [roundi(_postac.sk), roundi(_postac.stat("skupienie"))]
			opis = "Odnowa na początku tury · %d" % roundi(_postac.stat("odnowa_skupienia"))
			obraz = Styl.znak_statu("skupienie")
		_:
			var n := int(klucz.substr(1))
			if klucz.begins_with("t") and n < _tury.size():
				var j := _tury[n]
				wskazano.emit(j)
				tytul = "%d · %s" % [n + 1, j.nazwa()]
				opis = "Zdrowie %d / %d   ·   Szybkość %d\nKliknij, aby otworzyć kartę postaci." % [ceili(j.hp), roundi(j.stat("zycie")), roundi(j.stat("szybkosc"))]
				obraz = Styl.portret(j.id)
			elif klucz.begins_with("a") and _postac != null:
				if n < _postac.augmenty.size():
					var dane: Dictionary = _postac.augmenty[n].dane
					tytul = String(dane.get("nazwa", "Augment"))
					opis = "%s · %s\n%s" % [RZADKOSC.get(dane.get("rzadkosc", ""), "Augment"), _postac.nazwa(), dane.get("opis", "")]
					obraz = Styl.ikona_wpisu(dane, "dary.0")
				else:
					tytul = "Wolne miejsce na augment"
					opis = "Po wygranej walce w wyznaczonych pokojach możesz wybrać augment dla jednego z bohaterów."
	if not tytul.is_empty():
		pokaz_opis.emit(tytul, opis, obraz, get_global_transform() * _obszar(klucz).get_center())

func _wyjscie(klucz: String) -> void:
	if _nad != klucz:
		return
	_nad = ""
	if klucz.begins_with("t"):
		wskazano.emit(null)
	schowaj_opis.emit()
	queue_redraw()

func _draw() -> void:
	draw_texture_rect(_cien, Rect2(0, 0, 1600, 263), false)
	Styl.naroznik(self, Vector2(14, 14), 1, 1)
	Styl.naroznik(self, Vector2(1586, 14), -1, 1)
	for i in range(24):
		var start := 42.0 + i * 24.0
		var alfa := 0.53 * sin(PI * (i + 0.5) / 24.0)
		var barwa := Color(Styl.MOSIADZ, alfa)
		draw_line(Vector2(start, 64), Vector2(start + 24, 64), barwa)
		draw_line(Vector2(1600 - start, 64), Vector2(1576 - start, 64), barwa)
	if _wyprawa != null:
		var numer := str(_wyprawa.pokoj)
		if _wyprawa.pokoj >= 1 and _wyprawa.pokoj <= RZYMSKIE.size():
			numer = RZYMSKIE[_wyprawa.pokoj - 1]
		Styl.rysuj_znak(self, Vector2(61, 37), 19, Styl.ikona("atrybuty.10"))
		Styl.tekst(self, Vector2(82, 45), numer, 24, Styl.ZLOTO, HORIZONTAL_ALIGNMENT_CENTER, 60)
		draw_line(Vector2(146, 23), Vector2(146, 51), Styl.BRZEG)
		Styl.tekst(self, Vector2(161, 45), _wyprawa.nazwa_pokoju(), 21, Styl.PAPIER if _nad != "pokoj" else Styl.ZLOTO)
		Styl.rysuj_znak(self, Vector2(1232, 37), 19, Styl.ikona("atrybuty.9"))
		Styl.tekst(self, Vector2(1258, 45), str(_wyprawa.zloto), 21, Styl.ZLOTO if _nad == "zloto" else Styl.PAPIER, HORIZONTAL_ALIGNMENT_LEFT, -1, Styl.sans(true))
	if tryb_proby:
		Styl.tekst(self, Vector2(1058, 43), "PRÓBA  F2", 15, Styl.SZALWIA, HORIZONTAL_ALIGNMENT_CENTER, 137, Styl.kapitaliki())
	elif siec:
		Styl.tekst(self, Vector2(1032, 43), "GRACZ  %d" % siec.numer_gracza(siec.moj_id), 15, Styl.SZALWIA, HORIZONTAL_ALIGNMENT_CENTER, 152, Styl.kapitaliki())
	Styl.rysuj_przycisk_okragly(self, PROBA, 20, "help" if siec else "debug", _nad == "proba" or tryb_proby)
	Styl.rysuj_przycisk_okragly(self, OPCJE, 20, "pause", _nad == "pauza")
	if _bitwa != null:
		var tekst := "RUNDA  %d" % _bitwa.runda
		var szer := Styl.szerokosc(tekst, 21, Styl.kapitaliki())
		var skrzydlo := Styl.skrzydlo()
		if skrzydlo != null:
			draw_texture_rect(skrzydlo, Rect2(788 - szer * 0.5 - 100, 22, 100, 30), false)
			draw_texture_rect(skrzydlo, Rect2(812 + szer * 0.5, 22, -100, 30), false)
		Styl.tekst(self, Vector2(800 - szer * 0.5, 45), tekst, 21, Styl.ZLOTO, HORIZONTAL_ALIGNMENT_LEFT, -1, Styl.kapitaliki())
	if _postac != null:
		Styl.rysuj_przycisk_okragly(self, KARTA, 20, "card", _nad == "karta")
		_rysuj_postac()
		_rysuj_augmenty()
	Styl.rysuj_przycisk_okragly(self, DZIENNIK, 20, "log", _nad == "dziennik")
	if not _tury.is_empty():
		_rysuj_tury()

func _rysuj_postac() -> void:
	var j := _postac
	var swiatlo := _nad in ["portret", "imie"] or _cel == j
	Styl.rysuj_obraz(self, PORTRET, Styl.portret(j.id, 104, "kolo"), "kolo", "kregi.0", Color(1.18, 1.15, 1.07) if swiatlo else Color.WHITE)
	Styl.tekst(self, Vector2(172, 124), j.nazwa(), 26, Styl.ZLOTO if swiatlo else Styl.PAPIER)
	if j.oslona > 0.0:
		var tarcza := Styl.svg("block", Styl.OSLONA, 18)
		if tarcza != null:
			draw_texture(tarcza, Vector2(333, 107))
		Styl.tekst(self, Vector2(352, 123), str(ceili(j.oslona)), 16, Styl.OSLONA, HORIZONTAL_ALIGNMENT_LEFT, -1, Styl.sans(true))
	var max_hp := j.stat("zycie")
	var max_sk := j.stat("skupienie")
	Styl.rysuj_pasek(self, ZYCIE, j.hp / maxf(max_hp, 1.0), 0, 4)
	Styl.rysuj_pasek(self, SKUPIENIE, j.sk / maxf(max_sk, 1.0), 1, 3)
	Styl.tekst(self, Vector2(ZYCIE.position.x, 154), "%d / %d" % [ceili(j.hp), roundi(max_hp)], 16, Styl.PAPIER, HORIZONTAL_ALIGNMENT_CENTER, ZYCIE.size.x, Styl.sans(true))
	Styl.tekst(self, Vector2(SKUPIENIE.position.x, 180), "%d / %d" % [roundi(j.sk), roundi(max_sk)], 15, Styl.PAPIER, HORIZONTAL_ALIGNMENT_CENTER, SKUPIENIE.size.x, Styl.sans(true))

func _rysuj_tury() -> void:
	var pierwsza := _obszar("t0").get_center()
	var ostatnia := _obszar("t%d" % (_tury.size() - 1)).get_center()
	if _tury.size() > 1:
		draw_line(pierwsza, ostatnia, Color("#40190e"), 3)
		draw_line(pierwsza, ostatnia, Color("#bd5739"), 1)
	for i in range(_tury.size()):
		var j := _tury[i]
		var kod := "t%d" % i
		var r := _obszar(kod)
		var teraz := j == _bitwa.aktywny
		var nastepna := i == (1 if _tury[0] == _bitwa.aktywny else 0)
		var swiatlo := _nad == kod or _cel == j
		var kolor := Styl.SZALWIA if teraz else (Styl.ZLOTO if nastepna else (Styl.PAPIER if j.bohater() else Styl.ZAR))
		var c := r.get_center()
		if swiatlo or teraz:
			var blask := Styl.ZLOTO if swiatlo else kolor
			for bok in [39.0, 35.0, 32.0]:
				draw_circle(c, bok, Color(blask, 0.075), true, -1, true)
		Styl.rysuj_obraz(self, r, Styl.portret(j.id, int(r.size.x), "romb"), "romb", "", Color(1.27, 1.19, 1.13) if swiatlo else Color.WHITE)
		if swiatlo or teraz:
			var d := r.size.x * 0.5
			var obrys := PackedVector2Array([c + Vector2(0, -d), c + Vector2(d, 0), c + Vector2(0, d), c + Vector2(-d, 0), c + Vector2(0, -d)])
			draw_polyline(obrys, Styl.ZLOTO if swiatlo else kolor, 1.55, true)
		var znak := r.end - Vector2(9, 10)
		draw_circle(znak + Vector2(1, 1), 11, Color(0.0, 0.0, 0.0, 0.65), true, -1, true)
		draw_circle(znak, 10, kolor if teraz else Color("#100f0f"), true, -1, true)
		draw_arc(znak, 10, 0.0, TAU, 28, kolor, 1, true)
		Styl.tekst(self, znak + Vector2(-10, 5), str(i + 1), 14, Color("#112219") if teraz else kolor, HORIZONTAL_ALIGNMENT_CENTER, 20, Styl.sans(true), 0 if teraz else 2)
		if teraz or nastepna:
			Styl.tekst(self, Vector2(c.x - 39, 154), "Teraz" if teraz else "Następny", 14, kolor, HORIZONTAL_ALIGNMENT_CENTER, 78, Styl.sans(true))
		if nastepna:
			draw_colored_polygon(PackedVector2Array([Vector2(c.x - 5, 65), Vector2(c.x + 5, 65), Vector2(c.x, 71)]), Styl.ZLOTO)

func _rysuj_augmenty() -> void:
	var ile := _liczba_darow()
	if ile == 0:
		return
	Styl.naglowek(self, OS_DAROW.x, 102, "AUGMENTY", 68.0 * ile - 4.0)
	for i in range(ile):
		var kod := "a%d" % i
		var r := _obszar(kod)
		var c := r.get_center()
		if i >= _postac.augmenty.size():
			var brzeg := Color(Styl.MOSIADZ, 0.85 if _nad == kod else 0.46)
			draw_circle(c, 24, Color(0.02, 0.03, 0.025, 0.6), true, -1, true)
			draw_arc(c, 24, 0.0, TAU, 48, brzeg, 1, true)
			draw_arc(c, 21, 0.0, TAU, 48, Color(brzeg, 0.19), 1, true)
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -5), c + Vector2(3, 0), c + Vector2(0, 5), c + Vector2(-3, 0)]), brzeg)
			continue
		var wpis: Dictionary = _postac.augmenty[i].dane
		var jakosc := String(wpis.get("rzadkosc", "srebrny"))
		var kolor := Color("#d0dbf1") if jakosc == "srebrny" else (Styl.ZLOTO if jakosc == "zloty" else Color("#d1b3ff"))
		if _nad == kod:
			r = r.grow(3)
		var promien := r.size.x * 0.5
		var rama := "kregi.2" if jakosc == "srebrny" else ("kregi.0" if jakosc == "zloty" else "kregi.4")
		Styl.rysuj_obraz(self, r, Styl.ikona_wpisu(wpis, "dary.0"), "kolo", rama)
		draw_arc(c, promien - 2, 0, TAU, 48, Color(kolor, 0.9 if _nad == kod else 0.65), 1.4, true)
		if jakosc == "pryzmatyczny":
			draw_arc(c, promien - 3, 0, PI * 0.75, 24, Color("#c1adff"), 2, true)
			draw_arc(c, promien - 3, PI, PI * 1.75, 24, Color("#94e8dc"), 2, true)
