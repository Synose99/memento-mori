extends Control
## Wspólny kontrakt widoku walki; karta i dziennik używają danych modelu.
signal karta_pod_kursorem
signal czar_wybrany(nr: int)
signal obrona_wybrana(id: String)
signal przedmiot_wybrany(indeks: int)
signal karta_zamknieta

const U = preload("res://skrypty/widok/oprawa.gd")
const Karta = preload("res://skrypty/widok/karta.gd")
var bitwa: Bitwa
var wyprawa: Wyprawa
var bohater: Jednostka
var gora := Control.new()
var dol := Control.new()
var obrona_panel := Control.new()
var dziennik := Panel.new()
var karta := Karta.new()
var baner := Label.new()
var podpowiedz := Label.new()
var _dziennik_tekst := RichTextLabel.new()
var _cien: ColorRect
var _wybrany_czar := 0

func ustaw(b: Bitwa, w: Wyprawa) -> void:
	bitwa = b
	wyprawa = w
	b.wpis.connect(func(_t: String, _r: String) -> void: _odswiez_dziennik())
	_odswiez_dziennik()

func _zbuduj_okna() -> void:
	_cien = U.zaslona(self, .55)
	_cien.hide()
	_cien.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			karta.hide()
			dziennik.hide()
			_cien.accept_event())
	karta.hide()
	add_child(karta)
	dziennik.hide()
	add_child(dziennik)
	dziennik.add_theme_stylebox_override("panel", Styl.panel())
	dziennik.position = Vector2(874, 89)
	dziennik.size = Vector2(682, 724)
	U.podpis(dziennik, Rect2(41, 24, 600, 45), "Dziennik walki", 17)
	U.linia(dziennik, Rect2(35, 82, 612, 1))
	U.ikona(dziennik, Rect2(617, 23, 42, 42), "close", "Zamknij · L", dziennik.hide)
	dziennik.add_child(_dziennik_tekst)
	_dziennik_tekst.position = Vector2(38, 105)
	_dziennik_tekst.size = Vector2(610, 585)
	_dziennik_tekst.bbcode_enabled = true
	_dziennik_tekst.add_theme_constant_override("line_separation", 4)

func _odswiez_dziennik() -> void:
	if bitwa == null:
		return
	var linie := PackedStringArray()
	for w in bitwa.dziennik.slice(0, 60):
		var kolor: String = {"smierc": "#ef907d", "stan": "#d3b6e2", "przedmiot": "#a0d0f0", "tempo": "#f0d080"}.get(w.rodzaj, "#efe3c4")
		linie.append("[color=#b59968]R%d[/color]    [color=%s]%s[/color]" % [w.runda, kolor, w.tekst])
	_dziennik_tekst.text = "\n\n".join(linie) if not linie.is_empty() else "Tu pojawi się przebieg starcia."

func przelacz_karte(j: Jednostka) -> void:
	if karta.visible or j == null:
		karta.hide()
	else:
		pokaz_karte(j)

func pokaz_karte(j: Jednostka) -> void:
	karta.pokaz(j, bitwa.wszyscy() if bitwa else [j])
