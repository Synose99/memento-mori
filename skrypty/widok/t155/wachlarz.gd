extends Control
## Dolna część ekranu 1600 × 900. Kontroler bitwy zachowuje obsługę skrótów
## i jest jedynym miejscem rozliczającym wybór akcji.
signal pokaz_opis(tytul: String, opis: String, ikona: Texture2D, pozycja: Vector2)
signal schowaj_opis()
signal czar_wybrany(nr: int)
signal przedmiot_wybrany(indeks: int)
signal karta_pod_kursorem()

const SKROTY := ["Z", "X", "C", "V", "B", "N"]
const PODPISY := {
	1: ["Paproć", "Wysiew", "Szwy", "Węzeł", "Rosa"],
	2: ["Dźwięk", "Kondukt", "Kruki", "Zastaw", "Latarnia"],
	3: ["Taniec", "Zasklep", "Spadź", "Dymnica", "Bursztyn"],
	4: ["Pęknięcie", "Ciernie", "Naczynia", "Przeprawa", "Skóra"]
}

enum Rodzaj { CZAR, PRZEDMIOT, CECHA }

## Stałe pola reagują na mysz również podczas animacji. Unosi się tylko
## malunek. Sąsiad nie odbiera kursora, kiedy kartę obracamy do pionu.
class PoleHUD extends Control:
	var rodzaj: int
	var indeks: int
	var tytul := ""
	var opis := ""
	var obraz: Texture2D
	var podpis := ""
	var odnowienie := 0
	var koszt := 0
	var wzmocniony := false
	var ladunki := -1
	var aktywne := false
	var dostepne := false
	var wybrane := false
	var kolor := Color.WHITE
	var najazd := 0.0
	var cel := 0.0

	func animuj(wlaczone: bool) -> void:
		cel = 1.0 if wlaczone else 0.0
		set_process(true)

	func _process(delta: float) -> void:
		najazd = move_toward(najazd, cel, delta * 6.8)
		queue_redraw()
		if is_equal_approx(najazd, cel):
			set_process(false)

var _karty: Array[PoleHUD] = []
var _przedmioty: Array[PoleHUD] = []
var _cechy: Array[PoleHUD] = []
var _wskazane: PoleHUD

func _ready() -> void:
	position = Vector2.ZERO
	size = Vector2(1600, 900)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in range(5):
		var n := i - 2
		var sr := Vector2(800 + n * 126, 769.0 + n * n * 5.5)
		_karty.append(_pole(Rodzaj.CZAR, i, sr - Vector2(63, 67), Vector2(126, 154)))
	for i in range(6):
		var p := Vector2(73 + (i % 3) * 76, 724 + floori(i / 3.0) * 75)
		_przedmioty.append(_pole(Rodzaj.PRZEDMIOT, i, p, Vector2(70, 70)))
	for i in range(Styl.STATY_BELKI.size()):
		var p := Vector2(1269 + (i % 3) * 97, 736 + floori(i / 3.0) * 44)
		_cechy.append(_pole(Rodzaj.CECHA, i, p, Vector2(91, 38)))
	visibility_changed.connect(_zmiana_widocznosci)

func _pole(rodzaj: int, i: int, poczatek: Vector2, rozmiar: Vector2) -> PoleHUD:
	var p := PoleHUD.new()
	p.rodzaj = rodzaj
	p.indeks = i
	p.position = poczatek
	p.size = rozmiar
	p.name = "%s%d" % [["Czar", "Przedmiot", "Cecha"][rodzaj], i + 1]
	p.mouse_filter = Control.MOUSE_FILTER_STOP
	p.draw.connect(_maluj.bind(p))
	p.mouse_entered.connect(_wejscie.bind(p))
	p.mouse_exited.connect(_wyjscie.bind(p))
	p.gui_input.connect(_wejscie_gui.bind(p))
	add_child(p)
	p.set_process(false)
	return p

func _zmiana_widocznosci() -> void:
	if not is_visible_in_tree() and _wskazane != null:
		_wyjscie(_wskazane)

func tryb_obrony(broni: bool) -> void:
	for p in _karty:
		p.visible = not broni

func _wejscie(p: PoleHUD) -> void:
	if _wskazane != null and _wskazane != p:
		_wyjscie(_wskazane)
	_wskazane = p
	p.animuj(true)
	# Podniesiona karta jest nad sąsiadami, lecz nadal pod oknami HUD.
	move_child(p, -1)
	if p.rodzaj == Rodzaj.CZAR and p.dostepne:
		karta_pod_kursorem.emit()
	_opis(p)

func _wyjscie(p: PoleHUD) -> void:
	p.animuj(false)
	if p == _wskazane:
		_wskazane = null
		schowaj_opis.emit()

func _opis(p: PoleHUD) -> void:
	if not p.tytul.is_empty():
		pokaz_opis.emit(p.tytul, p.opis, p.obraz, p.get_global_rect().get_center())

func _wejscie_gui(e: InputEvent, p: PoleHUD) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		return
	p.accept_event()
	if not p.aktywne:
		return
	if p.rodzaj == Rodzaj.CZAR:
		czar_wybrany.emit(p.indeks + 1)
	elif p.rodzaj == Rodzaj.PRZEDMIOT:
		przedmiot_wybrany.emit(p.indeks)

func odswiez(b: Bitwa, j: Jednostka, wybor: bool, nr: int) -> void:
	visible = b != null and j != null and j.bohater()
	if not visible:
		return
	var lista := b.czary(j)
	for p in _karty:
		p.visible = p.indeks < lista.size()
		if p.visible:
			_czar(p, b, j, lista[p.indeks], wybor, nr)
	for p in _przedmioty:
		_przedmiot(p, b, j, wybor)
	for p in _cechy:
		var klucz: String = Styl.STATY_BELKI[p.indeks]
		p.podpis = Staty.format(klucz, j.stat(klucz))
		p.tytul = "%s · %s" % [Staty.nazwa(klucz), p.podpis]
		p.opis = Staty.opis(klucz)
		p.obraz = Styl.znak_statu(klucz)
		p.kolor = Styl.barwa_statu(klucz)
	for p in get_children():
		if p is PoleHUD:
			p.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if p.dostepne else Control.CURSOR_HELP
			p.queue_redraw()
	if _wskazane != null and is_visible_in_tree() and nr == 0:
		_opis(_wskazane)

func _czar(p: PoleHUD, b: Bitwa, j: Jednostka, c: Dictionary, wybor: bool, wybrany: int) -> void:
	var nr := p.indeks + 1
	var blok := b.blokada(j, nr)
	var wynik := b.podglad(j, c)
	p.obraz = Styl.ikona_czaru(c)
	p.podpis = PODPISY[j.id][p.indeks]
	p.kolor = Styl.kolor_postaci(j.id)
	p.tytul = "%s  [%d]" % [c.nazwa, nr]
	p.aktywne = wybor
	p.dostepne = wybor and blok.is_empty()
	p.wybrane = wybor and wybrany == nr
	p.odnowienie = int(j.odnowienia.get(nr, 0)) if not blok.is_empty() else 0
	p.koszt = 0 if b.get("darmowe") == true else int(c.koszt)
	var stan := Katalog.stan(c.stan)
	var klawisze := PackedStringArray()
	for i in range(c.klawisze.size()):
		var znak := Rytm.etykieta(Rytm.klucz(String(c.klawisze[i])))
		klawisze.append(znak + ("" if i == 0 else (" ↑" if i == 3 else " ↓")))
	var zasieg := "Zwarcie" if j.rola == "zwarcie" else "Dystans"
	var moc := "%s · %s · siła ok. %d" % [zasieg, c.rodzaj, roundi(wynik.total)]
	if wynik.ward > 0.0:
		moc += " · osłona %d" % roundi(wynik.ward)
	if wynik.heal > 0.0:
		moc += " · leczenie %d" % roundi(wynik.heal)
	var koszt := "Koszt %d · odnowienie %d" % [p.koszt, 0 if b.get("bez_odnowien") == true else int(c.odnowienie)]
	if not blok.is_empty():
		koszt += " · " + blok
	p.opis = "%s\n%s\n%s\n%s — %s\n%s" % [koszt, moc, c.opis, stan.nazwa, stan.opis, "  ›  ".join(klawisze)]
	var zmiany := PackedStringArray()
	for dar: Efekt in j.augmenty:
		if c.id in dar.dane.get("czary", []) or (dar.dane.has("wariant") and dar.dane.get("czary", []).is_empty()):
			zmiany.append(dar.dane.nazwa)
	p.wzmocniony = not zmiany.is_empty()
	if p.wzmocniony:
		p.opis += "\nDary: " + ", ".join(zmiany)

func _przedmiot(p: PoleHUD, b: Bitwa, j: Jednostka, wybor: bool) -> void:
	p.odnowienie = 0
	p.ladunki = -1
	p.aktywne = false
	p.dostepne = false
	p.obraz = null
	p.tytul = "Wolne miejsce · %d" % (p.indeks + 1)
	p.opis = "Tu pojawi się kolejny przedmiot bohatera."
	if p.indeks >= j.przedmioty.size():
		return
	var przedmiot: Dictionary = j.przedmioty[p.indeks]
	var wpis: Dictionary = przedmiot.wpis
	var typ: String = wpis.get("typ", "pasywny")
	p.obraz = Styl.ikona_wpisu(wpis)
	p.tytul = wpis.nazwa
	p.opis = wpis.get("opis", "")
	if typ == "pasywny":
		p.opis = "Pasywny\n" + p.opis
		return
	p.aktywne = true
	p.tytul += "  [%s]" % SKROTY[p.indeks]
	p.odnowienie = int(przedmiot.odnowienie)
	var powod := b.mozna_uzyc(j, p.indeks)
	p.dostepne = wybor and powod.is_empty()
	var szczegoly := "Aktywny · odnowienie %d" % int(wpis.get("odnowienie", 0))
	p.kolor = Styl.SKUPIENIE
	if typ == "zuzywalny":
		p.ladunki = int(przedmiot.ladunki)
		szczegoly = "Zużywalny · ładunki %d" % p.ladunki
		p.kolor = Styl.SZALWIA
	if not powod.is_empty():
		szczegoly += " · " + powod
	p.opis = szczegoly + "\n" + p.opis

func _draw() -> void:
	Styl.naglowek(self, 184, 706, "PRZEDMIOTY", 226)
	Styl.naglowek(self, 1411, 715, "STATYSTYKI", 286)

func _maluj(p: PoleHUD) -> void:
	match p.rodzaj:
		Rodzaj.CZAR:
			_maluj_czar(p)
		Rodzaj.PRZEDMIOT:
			_maluj_przedmiot(p)
		Rodzaj.CECHA:
			_maluj_ceche(p)

func _maluj_czar(p: PoleHUD) -> void:
	var t := ease(p.najazd, 0.42)
	var obrot := deg_to_rad((p.indeks - 2) * 4.0 * (1.0 - t))
	p.draw_set_transform(Vector2(63, 67 - 9 * t), obrot, Vector2.ONE * (1.0 + 0.075 * t))
	var r := Rect2(-67, -67, 134, 134)
	var blask := maxf(t, 0.72 if p.wybrane else 0.0)
	var barwa := p.kolor if p.dostepne else Styl.KURZ
	if blask > 0.0:
		for i in range(6):
			p.draw_circle(Vector2.ZERO, 59 + 3 * i, Color(barwa, blask * 0.064))
	p.draw_rect(Rect2(-58, -55, 116, 117), Color(0.01, 0.01, 0.01, 0.64))
	var swiatlo := 1.0 if p.dostepne else (0.50 if p.aktywne else 0.73)
	var pigment := Color.WHITE * (swiatlo + 0.13 * t)
	pigment.a = 1.0
	Styl.rysuj_obraz(p, r, p.obraz, "kwadrat", "ramy.0", pigment)
	_insygnia(p, Vector2(-46, -46), str(p.indeks + 1), Styl.PAPIER if p.dostepne else Styl.KURZ)
	if p.koszt > 0:
		_insygnia(p, Vector2(45, 45), str(p.koszt), Styl.SKUPIENIE)
	if p.wzmocniony:
		p.draw_circle(Vector2(0, -52), 10, Color("#121512"))
		p.draw_texture_rect(Styl.svg("drop", Styl.SZALWIA, 16), Rect2(-8, -60, 16, 16), false)
	if p.odnowienie > 0:
		_odliczanie(p, 43)
	if p.wybrane:
		var szczyt := PackedVector2Array([Vector2(0, -68), Vector2(6, -62), Vector2(0, -56), Vector2(-6, -62)])
		p.draw_colored_polygon(szczyt, Styl.ZLOTO)
		p.draw_rect(Rect2(-60, -59, 120, 119), Color(Styl.ZLOTO, 0.65), false, 1.4, true)
	var kolor := (Styl.SZALWIA if p.wzmocniony else Styl.PAPIER) if p.dostepne else Styl.KURZ
	Styl.tekst(p, Vector2(-61, 77), p.podpis, 18, kolor.lerp(barwa, blask), HORIZONTAL_ALIGNMENT_CENTER, 122)
	p.draw_set_transform(Vector2.ZERO)

func _maluj_przedmiot(p: PoleHUD) -> void:
	var t := ease(p.najazd, 0.42)
	p.draw_set_transform(p.size * 0.5, 0.0, Vector2.ONE * (1.0 + 0.08 * t))
	var r := Rect2(-35, -35, 70, 70)
	var pigment := Color.WHITE if not p.aktywne or p.dostepne else Color(0.57, 0.57, 0.57)
	if p.obraz == null:
		p.draw_rect(r.grow(-5.0), Color(0.04, 0.04, 0.03, 0.72))
		p.draw_rect(r.grow(-5.0), Color(Styl.MOSIADZ, 0.35 + t * 0.4), false, 1.0)
		var oczko := PackedVector2Array([Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT])
		for i in range(4):
			oczko[i] *= 3
		p.draw_colored_polygon(oczko, Color(Styl.MOSIADZ, 0.58))
	else:
		Styl.rysuj_obraz(p, r, p.obraz, "kwadrat", "ramy.4", pigment)
		if p.aktywne:
			p.draw_rect(r.grow(-6), Color(p.kolor, 0.65), false, 1.25, true)
			_insygnia(p, Vector2(-22, -21), SKROTY[p.indeks], p.kolor)
		if p.ladunki >= 0:
			_insygnia(p, Vector2(21, 21), str(p.ladunki), Styl.PAPIER)
		if p.odnowienie > 0:
			_odliczanie(p, 23)
		if t > 0.0:
			p.draw_rect(r.grow(-4.0), Color(Styl.ZLOTO, 0.9 * t), false, 1.5, true)
	p.draw_set_transform(Vector2.ZERO)

func _insygnia(p: PoleHUD, sr: Vector2, tresc: String, kolor: Color) -> void:
	p.draw_circle(sr, 10.0, Color(0.03, 0.04, 0.04, 0.94), true, -1.0, true)
	p.draw_circle(sr, 10.0, Color(kolor, 0.7), false, 1.0, true)
	Styl.tekst(p, sr + Vector2(-10, 5), tresc, 14, kolor, HORIZONTAL_ALIGNMENT_CENTER, 20, Styl.sans(true), 1)

func _odliczanie(p: PoleHUD, rozmiar: int) -> void:
	p.draw_circle(Vector2.ZERO, rozmiar * 0.69, Color(0.02, 0.03, 0.035, 0.83), true, -1.0, true)
	Styl.tekst(p, Vector2(-30, rozmiar * 0.34), str(p.odnowienie), rozmiar, Styl.PAPIER, HORIZONTAL_ALIGNMENT_CENTER, 60, Styl.sans(true))

func _maluj_ceche(p: PoleHUD) -> void:
	var r := Rect2(Vector2.ZERO, p.size)
	p.draw_rect(r, Color(0.025, 0.035, 0.035, 0.76))
	p.draw_rect(r, Color(p.kolor, 0.075 + p.najazd * 0.65), false, 1.0)
	p.draw_line(Vector2(6, 37), Vector2(85, 37), Color(Styl.PAPIER, 0.25), 1.0)
	if p.obraz != null:
		p.draw_texture_rect(p.obraz, Rect2(6, 3, 32, 32), false)
	var rozmiar := 19
	while rozmiar > 12 and Styl.szerokosc(p.podpis, rozmiar) > 47:
		rozmiar -= 1
	Styl.tekst(p, Vector2(40, 19 + rozmiar * 0.34), p.podpis, rozmiar, Styl.PAPIER.lerp(p.kolor, p.najazd), HORIZONTAL_ALIGNMENT_CENTER, 48)
