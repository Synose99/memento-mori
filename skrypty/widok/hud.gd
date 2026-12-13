extends Control
## Interfejs pola bitwy: górny pasek z kolejką, dolny panel bohatera
## (czary, obrona, przedmioty), wybór obrony, dziennik i karta postaci.

signal karta_pod_kursorem
signal czar_wybrany(nr: int)
signal obrona_wybrana(id: String)
signal przedmiot_wybrany(indeks: int)
signal karta_zamknieta

var bitwa: Bitwa
var wyprawa: Wyprawa
var bohater: Jednostka
var gora := Control.new()
var dol := PanelContainer.new()
var obrona_panel := PanelContainer.new()
var dziennik := PanelContainer.new()
var karta := PanelContainer.new()
var baner := Label.new()
var podpowiedz := Label.new()
var _karty_czarow: Array = []
var _sloty: Array = []
var _kolejka := HBoxContainer.new()
var _lewy_napis := Label.new()
var _zloto := Label.new()
var _dziennik_tekst := RichTextLabel.new()
var _karta_tekst := RichTextLabel.new()
var _portret := TextureRect.new()
var _imie := Label.new()
var _paski := Paski.new()
var _staty_wiersz := HBoxContainer.new()
var _czary_box := HBoxContainer.new()
var _obrona_karta := Button.new()
var _przedmioty_box := HBoxContainer.new()
var _obrona_przyciski := HBoxContainer.new()
var _obrona_tytul := Label.new()
var _wybrany_czar := 0

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = Styl.motyw()
	_zbuduj_gore()
	_zbuduj_dol()
	_zbuduj_obrone()
	_zbuduj_dziennik()
	_zbuduj_karte()
	baner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	baner.position = Vector2(400, 150)
	baner.size = Vector2(800, 60)
	baner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	baner.add_theme_font_override("font", Styl.czcionka(true))
	baner.add_theme_font_size_override("font_size", 34)
	baner.add_theme_color_override("font_color", Styl.PERGAMIN)
	baner.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	baner.add_theme_constant_override("outline_size", 8)
	baner.modulate.a = 0
	baner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(baner)
	podpowiedz.position = Vector2(300, 728)
	podpowiedz.size = Vector2(1000, 30)
	podpowiedz.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	podpowiedz.add_theme_font_size_override("font_size", 19)
	podpowiedz.add_theme_color_override("font_color", Color("#f3dfae"))
	podpowiedz.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	podpowiedz.add_theme_constant_override("outline_size", 6)
	podpowiedz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(podpowiedz)

# ------------------------------------------------------------- budowa

func _zbuduj_gore() -> void:
	gora.set_anchors_preset(Control.PRESET_TOP_WIDE)
	gora.size = Vector2(1600, 96)
	gora.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(gora)
	var cien := ColorRect.new()
	cien.size = Vector2(1600, 96)
	cien.color = Color(0, 0, 0, 0.0)
	cien.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gora.add_child(cien)
	var grad := TextureRect.new()
	grad.texture = _gradient(Color(0, 0, 0, 0.7), Color(0, 0, 0, 0))
	grad.size = Vector2(1600, 110)
	grad.stretch_mode = TextureRect.STRETCH_SCALE
	grad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gora.add_child(grad)
	_lewy_napis = Styl.napis("", 22, Styl.PERGAMIN, true)
	_lewy_napis.position = Vector2(24, 14)
	gora.add_child(_lewy_napis)
	_kolejka.position = Vector2(420, 10)
	_kolejka.size = Vector2(760, 70)
	_kolejka.alignment = BoxContainer.ALIGNMENT_CENTER
	_kolejka.add_theme_constant_override("separation", 6)
	gora.add_child(_kolejka)
	_zloto = Styl.napis("", 22, Styl.ZLOTO, true)
	_zloto.position = Vector2(1240, 14)
	_zloto.size = Vector2(160, 30)
	_zloto.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	gora.add_child(_zloto)
	var przyciski := HBoxContainer.new()
	przyciski.position = Vector2(1412, 10)
	przyciski.add_theme_constant_override("separation", 6)
	gora.add_child(przyciski)
	for para in [["Karta", "Tab", func() -> void: przelacz_karte(bohater)], ["Dziennik", "L", func() -> void: dziennik.visible = not dziennik.visible]]:
		var b := Button.new()
		b.text = para[0]
		b.tooltip_text = "Skrót: " + para[1]
		b.add_theme_font_size_override("font_size", 16)
		b.pressed.connect(para[2])
		b.focus_mode = Control.FOCUS_NONE
		przyciski.add_child(b)

func _gradient(a: Color, b: Color) -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, a)
	g.set_color(1, b)
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill_from = Vector2(0, 0)
	t.fill_to = Vector2(0, 1)
	t.width = 4
	t.height = 64
	return t

func _zbuduj_dol() -> void:
	dol.position = Vector2(16, 760)
	dol.size = Vector2(1568, 128)
	add_child(dol)
	var rzad := HBoxContainer.new()
	rzad.add_theme_constant_override("separation", 14)
	dol.add_child(rzad)
	# Portret i paski.
	var lewa := HBoxContainer.new()
	lewa.add_theme_constant_override("separation", 10)
	rzad.add_child(lewa)
	_portret.custom_minimum_size = Vector2(104, 104)
	_portret.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portret.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	lewa.add_child(_portret)
	var info := VBoxContainer.new()
	info.custom_minimum_size = Vector2(250, 0)
	info.add_theme_constant_override("separation", 3)
	lewa.add_child(info)
	_imie = Styl.napis("", 26, Styl.PERGAMIN, true)
	info.add_child(_imie)
	_paski.custom_minimum_size = Vector2(250, 34)
	info.add_child(_paski)
	_staty_wiersz.add_theme_constant_override("separation", 10)
	info.add_child(_staty_wiersz)
	# Czary.
	_czary_box.add_theme_constant_override("separation", 8)
	rzad.add_child(_czary_box)
	for nr in range(1, 6):
		var k := KartaCzaru.new()
		k.nr = nr
		k.hud = self
		_czary_box.add_child(k)
		_karty_czarow.append(k)
	var sep := VSeparator.new()
	rzad.add_child(sep)
	# Czar obronny (informacja) i przedmioty.
	var prawa := VBoxContainer.new()
	prawa.add_theme_constant_override("separation", 6)
	rzad.add_child(prawa)
	var obr_rzad := HBoxContainer.new()
	obr_rzad.add_theme_constant_override("separation", 8)
	prawa.add_child(obr_rzad)
	_obrona_karta.custom_minimum_size = Vector2(310, 44)
	_obrona_karta.focus_mode = Control.FOCUS_NONE
	_obrona_karta.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_obrona_karta.add_theme_font_size_override("font_size", 16)
	_obrona_karta.expand_icon = false
	obr_rzad.add_child(_obrona_karta)
	_przedmioty_box.add_theme_constant_override("separation", 6)
	prawa.add_child(_przedmioty_box)
	for i in range(Wyprawa.MIEJSCA):
		var s := SlotPrzedmiotu.new()
		s.indeks = i
		s.hud = self
		_przedmioty_box.add_child(s)
		_sloty.append(s)

func _zbuduj_obrone() -> void:
	obrona_panel.position = Vector2(430, 560)
	obrona_panel.size = Vector2(740, 150)
	obrona_panel.visible = false
	add_child(obrona_panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	obrona_panel.add_child(v)
	_obrona_tytul = Styl.napis("", 22, Styl.PERGAMIN, true)
	_obrona_tytul.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_obrona_tytul)
	_obrona_przyciski.alignment = BoxContainer.ALIGNMENT_CENTER
	_obrona_przyciski.add_theme_constant_override("separation", 14)
	v.add_child(_obrona_przyciski)

func _zbuduj_dziennik() -> void:
	dziennik.position = Vector2(1160, 104)
	dziennik.size = Vector2(424, 560)
	dziennik.visible = false
	add_child(dziennik)
	_dziennik_tekst.bbcode_enabled = true
	_dziennik_tekst.scroll_following = false
	_dziennik_tekst.add_theme_font_size_override("normal_font_size", 16)
	_dziennik_tekst.add_theme_font_size_override("bold_font_size", 16)
	dziennik.add_child(_dziennik_tekst)

func _zbuduj_karte() -> void:
	karta.position = Vector2(240, 96)
	karta.size = Vector2(1120, 650)
	karta.visible = false
	add_child(karta)
	_karta_tekst.bbcode_enabled = true
	_karta_tekst.add_theme_font_size_override("normal_font_size", 17)
	_karta_tekst.add_theme_font_size_override("bold_font_size", 17)
	karta.add_child(_karta_tekst)

# ---------------------------------------------------------- odświeżanie

func ustaw(b: Bitwa, w: Wyprawa) -> void:
	bitwa = b
	wyprawa = w
	b.wpis.connect(func(_t: String, _r: String) -> void: _odswiez_dziennik())
	_odswiez_dziennik()

func pokaz_bohatera(j: Jednostka, aktywny_wybor: bool) -> void:
	bohater = j
	_wybrany_czar = 0
	dol.visible = j != null
	if j == null:
		return
	_portret.texture = Styl.portret(j.id)
	_imie.text = "%s  ·  %s" % [j.nazwa(), "dystans" if j.rola == "dystans" else "zwarcie"]
	_paski.j = j
	_paski.queue_redraw()
	for c in _staty_wiersz.get_children():
		c.queue_free()
	for k in ["moc", "pancerz", "hart", "kryt", "unik", "szybkosc"]:
		var l := Styl.napis("%s %s" % [Staty.nazwa(k).substr(0, 4), Staty.format(k, j.stat(k))], 15, Styl.POPIOL)
		l.tooltip_text = "%s: %s\n%s" % [Staty.nazwa(k), Staty.format(k, j.stat(k)), Staty.opis(k)]
		l.mouse_filter = Control.MOUSE_FILTER_PASS
		_staty_wiersz.add_child(l)
	for k in _karty_czarow:
		k.aktywna = aktywny_wybor
		k.odswiez()
	var o := Katalog.obrona_postaci(j.id)
	_obrona_karta.text = "Obrona: %s  (koszt %d)" % [o.nazwa, int(o.koszt)]
	_obrona_karta.icon = _maly(Styl.ikona(Styl.OBRAZY_OBRON.get(o.id, "atrybuty.1")))
	_obrona_karta.tooltip_text = "%s\n%s\n\nGdy potwór atakuje tę postać, wybierasz ten czar (Q) albo Unik (E)." % [o.nazwa, o.opis]
	for s in _sloty:
		s.odswiez()

func _maly(t: Texture2D) -> Texture2D:
	if t == null:
		return null
	var img := t.get_image()
	if img == null:
		return t
	img.resize(36, 36, Image.INTERPOLATE_LANCZOS)
	return ImageTexture.create_from_image(img)

func odswiez() -> void:
	if wyprawa != null:
		_lewy_napis.text = "Pokój %d · %s\nRunda %d" % [wyprawa.pokoj, wyprawa.nazwa_pokoju(), bitwa.runda if bitwa else 0]
		_zloto.text = "%d złota" % wyprawa.zloto
	if bohater != null:
		_paski.queue_redraw()
		for k in _karty_czarow:
			k.odswiez()
		for s in _sloty:
			s.odswiez()
	_odswiez_kolejke()

func _odswiez_kolejke() -> void:
	for c in _kolejka.get_children():
		c.queue_free()
	if bitwa == null:
		return
	var lista: Array[Jednostka] = []
	if bitwa.aktywny != null and bitwa.aktywny.zyje():
		lista.append(bitwa.aktywny)
	for j in bitwa.kolejka:
		if j.zyje():
			lista.append(j)
	for k in range(lista.size()):
		var j := lista[k]
		var p := TextureRect.new()
		var rozmiar := 64 if k == 0 else 48
		p.custom_minimum_size = Vector2(rozmiar, rozmiar)
		p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		p.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		p.texture = Styl.portret(j.id)
		p.tooltip_text = "%s · Szybkość %d" % [j.nazwa(), roundi(j.stat("szybkosc"))]
		p.modulate = Color(1, 1, 1) if k == 0 else (Color(0.85, 0.95, 1.0) if j.bohater() else Color(1.0, 0.82, 0.78))
		var ramka := Ramka.new()
		ramka.kolor = Styl.ZLOTO if k == 0 else (Color("#6f9fb0") if j.bohater() else Color("#a0574f"))
		ramka.set_anchors_preset(Control.PRESET_FULL_RECT)
		ramka.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_child(ramka)
		_kolejka.add_child(p)
	var runda_txt := Styl.napis("  ⟳ runda %d" % (bitwa.runda + 1), 15, Styl.POPIOL)
	_kolejka.add_child(runda_txt)

func _odswiez_dziennik() -> void:
	if bitwa == null:
		return
	var linie: Array[String] = []
	for w in bitwa.dziennik.slice(0, 60):
		var kolor := "#efe3c4"
		match w.rodzaj:
			"smierc": kolor = "#e07070"
			"stan": kolor = "#c8a0e0"
			"przedmiot": kolor = "#a0d0f0"
			"tempo": kolor = "#f0d080"
		linie.append("[color=#8a7d62]R%d[/color]  [color=%s]%s[/color]" % [w.runda, kolor, w.tekst])
	_dziennik_tekst.text = "[b]Dziennik walki[/b]  (L)\n\n" + "\n".join(linie)

func baner_pokaz(tekst: String, kolor := Styl.PERGAMIN, czas := 1.1) -> void:
	baner.text = tekst
	baner.add_theme_color_override("font_color", kolor)
	var tw := create_tween()
	tw.tween_property(baner, "modulate:a", 1.0, 0.18)
	tw.tween_interval(czas)
	tw.tween_property(baner, "modulate:a", 0.0, 0.3)

func podpowiedz_ustaw(tekst: String) -> void:
	podpowiedz.text = tekst

# ------------------------------------------------------------- obrona

func pokaz_obrone(akcja: Dictionary) -> void:
	var cel: Jednostka = akcja.cel
	var kto: Jednostka = akcja.kto
	_obrona_tytul.text = "%s rzuca „%s” na %s" % [kto.nazwa(), akcja.czar.nazwa, cel.nazwa()]
	for c in _obrona_przyciski.get_children():
		c.queue_free()
	var opcje := bitwa.dostepne_obrony(cel)
	for k in range(opcje.size()):
		var o: Dictionary = opcje[k].obrona
		var powod: String = opcje[k].powod
		var b := Button.new()
		var klawisz := "Q" if o.id != "unik" else "E"
		b.text = "[%s]  %s%s" % [klawisz, o.nazwa, ("  · koszt %d" % int(o.koszt)) if int(o.koszt) > 0 else ""]
		if powod != "":
			b.text += "  (%s)" % powod
		b.disabled = powod != ""
		b.icon = _maly(Styl.ikona(Styl.OBRAZY_OBRON.get(o.id, "atrybuty.3")))
		b.custom_minimum_size = Vector2(330, 64)
		b.tooltip_text = o.opis
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 19)
		var id_o: String = o.id
		b.pressed.connect(func() -> void: obrona_wybrana.emit(id_o))
		_obrona_przyciski.add_child(b)
	obrona_panel.visible = true

func ukryj_obrone() -> void:
	obrona_panel.visible = false

# -------------------------------------------------------------- karta

func przelacz_karte(j: Jednostka) -> void:
	if karta.visible or j == null:
		karta.visible = false
		karta_zamknieta.emit()
		return
	pokaz_karte(j)

func pokaz_karte(j: Jednostka) -> void:
	var t: Array[String] = []
	t.append("[font_size=30][b]%s[/b][/font_size]   [color=#a49a86]%s · %s · %s[/color]" % [j.nazwa(), j.dane.sztuka, "dystans" if j.rola == "dystans" else "zwarcie", "bohater" if j.bohater() else "potwór"])
	t.append("[color=#a49a86]%s[/color]\n" % j.dane.opis)
	t.append("[table=3]")
	var kolumny := {}
	for wpis in Staty.LISTA:
		var kat: String = wpis[2]
		if not kolumny.has(kat):
			kolumny[kat] = []
		var k: String = wpis[0]
		var v := j.stat(k)
		var baza: float = j.baza.get(k, 0.0)
		var roznica := ""
		if absf(v - baza) > 0.01:
			roznica = " [color=%s](%+d)[/color]" % ["#8fe39b" if v > baza else "#e07070", roundi(v - baza)]
		kolumny[kat].append("[hint=%s]%s: [b]%s[/b]%s[/hint]" % [Staty.opis(k), Staty.nazwa(k), Staty.format(k, v), roznica])
	var kat_lista: Array = Staty.KATEGORIE
	for rzad in range(2):
		for kol in range(3):
			var kat: String = kat_lista[rzad * 3 + kol]
			t.append("[cell][color=#d6b46a][b]%s[/b][/color]\n%s\n[/cell]" % [kat, "\n".join(kolumny.get(kat, []))])
	t.append("[/table]")
	if not j.przedmioty.is_empty():
		var p: Array[String] = []
		for pr in j.przedmioty:
			p.append(String(pr.wpis.nazwa))
		t.append("\n[color=#d6b46a][b]Przedmioty[/b][/color]  " + " · ".join(p))
	if not j.augmenty.is_empty():
		var a: Array[String] = []
		for au in j.augmenty:
			a.append(String(au.dane.nazwa))
		t.append("[color=#d6b46a][b]Augmenty[/b][/color]  " + " · ".join(a))
	t.append("\n[color=#8a7d62]Najedź na statystykę, by zobaczyć jej działanie. Tab zamyka.[/color]")
	_karta_tekst.text = "\n".join(t)
	karta.visible = true

# --------------------------------------------------------- elementy

class Paski extends Control:
	var j: Jednostka
	func _draw() -> void:
		if j == null:
			return
		var w := size.x
		var f := Styl.czcionka(true)
		draw_rect(Rect2(0, 0, w, 18), Color(0, 0, 0, 0.7))
		draw_rect(Rect2(1, 1, (w - 2) * j.procent_zycia(), 16), Styl.KREW)
		if j.oslona > 0:
			draw_rect(Rect2(1, 1, (w - 2) * clampf(j.oslona / j.stat("zycie"), 0, 1), 5), Styl.OSLONA)
		draw_string(f, Vector2(0, 14), "%d / %d%s" % [roundi(j.hp), roundi(j.stat("zycie")), ("  +%d osł." % roundi(j.oslona)) if j.oslona > 0 else ""], HORIZONTAL_ALIGNMENT_CENTER, w, 14, Color.WHITE)
		var maks := int(j.stat("skupienie"))
		var szer := minf(18.0, (w - 4) / maxf(maks, 1))
		for i in range(maks):
			var c := Styl.SKUPIENIE if i < int(j.sk) else Color(0.1, 0.18, 0.18, 0.9)
			draw_circle(Vector2(8 + i * szer, 27), 6, Color(0, 0, 0, 0.8))
			draw_circle(Vector2(8 + i * szer, 27), 5, c)

class Ramka extends Control:
	var kolor := Color.WHITE
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), kolor, false, 2.0)

class KartaCzaru extends Control:
	var nr := 1
	var hud
	var aktywna := false
	var _czar: Dictionary
	var _blok := ""
	var _hover := false
	func _ready() -> void:
		custom_minimum_size = Vector2(118, 116)
		mouse_entered.connect(func() -> void:
			_hover = true
			if aktywna:
				hud.karta_pod_kursorem.emit()
			queue_redraw())
		mouse_exited.connect(func() -> void: _hover = false; queue_redraw())
	func odswiez() -> void:
		var j: Jednostka = hud.bohater
		if j == null:
			return
		_czar = hud.bitwa.czary(j)[nr - 1]
		_blok = hud.bitwa.blokada(j, nr)
		var p: Dictionary = hud.bitwa.podglad(j, _czar)
		var stan := Katalog.stan(_czar.stan)
		var zasieg := "zwarcie: tylko pola przy środku" if j.rola == "zwarcie" else "dystans: każdy przeciwnik"
		tooltip_text = "%s  [%d]\n%s\n\nSiła ok. %d (%s) · koszt %d · odnowienie %d\nStan: %s — %s\nZasięg: %s" % [
			_czar.nazwa, nr, _czar.opis, roundi(p.total), _czar.rodzaj, int(_czar.koszt), int(_czar.odnowienie),
			stan.nazwa, stan.opis, zasieg]
		queue_redraw()
	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and aktywna and _blok == "":
			hud.czar_wybrany.emit(nr)
	func _draw() -> void:
		if _czar.is_empty():
			return
		var tex := Styl.ikona_czaru(_czar)
		var r := Rect2(9, 0, 100, 84)
		var wybrany: bool = hud._wybrany_czar == nr
		var mozna := _blok == "" and aktywna
		draw_rect(r.grow(3), Styl.ZLOTO if (wybrany or (_hover and mozna)) else Styl.ZLOTO_CIEMNE)
		if tex:
			draw_texture_rect(tex, r, false, Color(1, 1, 1) if mozna else Color(0.4, 0.38, 0.36))
		if _blok.begins_with("Odnowienie"):
			draw_rect(r, Color(0, 0, 0, 0.55))
			var f := Styl.czcionka(true)
			draw_string_outline(f, Vector2(9, 52), _blok.get_slice(": ", 1), HORIZONTAL_ALIGNMENT_CENTER, 100, 34, 6, Color.BLACK)
			draw_string(f, Vector2(9, 52), _blok.get_slice(": ", 1), HORIZONTAL_ALIGNMENT_CENTER, 100, 34, Styl.PERGAMIN)
		var f2 := Styl.czcionka(true)
		draw_rect(Rect2(4, -4, 26, 26), Color(0.05, 0.04, 0.03, 0.95))
		draw_rect(Rect2(4, -4, 26, 26), Styl.ZLOTO_CIEMNE, false, 1.5)
		draw_string(f2, Vector2(4, 16), str(nr), HORIZONTAL_ALIGNMENT_CENTER, 26, 18, Styl.PERGAMIN)
		var koszt := int(_czar.koszt)
		draw_circle(Vector2(96, 76), 14, Color(0.03, 0.08, 0.08, 0.95))
		draw_circle(Vector2(96, 76), 14, Styl.SKUPIENIE, false, 2.0)
		draw_string(f2, Vector2(82, 82), str(koszt), HORIZONTAL_ALIGNMENT_CENTER, 28, 17, Color.WHITE)
		var nazwa: String = _czar.nazwa
		draw_string_outline(Styl.czcionka(), Vector2(0, 106), nazwa, HORIZONTAL_ALIGNMENT_CENTER, 118, 15, 4, Color.BLACK)
		draw_string(Styl.czcionka(), Vector2(0, 106), nazwa, HORIZONTAL_ALIGNMENT_CENTER, 118, 15, Styl.PERGAMIN if mozna else Styl.POPIOL)

class SlotPrzedmiotu extends Control:
	var indeks := 0
	var hud
	var _hover := false
	func _ready() -> void:
		custom_minimum_size = Vector2(46, 46)
		mouse_entered.connect(func() -> void: _hover = true; queue_redraw())
		mouse_exited.connect(func() -> void: _hover = false; queue_redraw())
	func _p() -> Dictionary:
		var j: Jednostka = hud.bohater
		if j == null or indeks >= j.przedmioty.size():
			return {}
		return j.przedmioty[indeks]
	func odswiez() -> void:
		var p := _p()
		if p.is_empty():
			tooltip_text = "Puste miejsce"
		else:
			var typ: String = p.wpis.get("typ", "pasywny")
			var extra := ""
			if typ == "aktywny": extra = "\nAktywny · odnowienie %d · klik albo %s" % [int(p.wpis.get("odnowienie", 0)), ["Z", "X", "C", "V", "B", "N"][indeks]]
			if typ == "zuzywalny": extra = "\nZużywalny · ładunki %d · klik albo %s" % [p.ladunki, ["Z", "X", "C", "V", "B", "N"][indeks]]
			tooltip_text = "%s\n%s%s" % [p.wpis.nazwa, p.wpis.get("opis", ""), extra]
		queue_redraw()
	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and not _p().is_empty():
			hud.przedmiot_wybrany.emit(indeks)
	func _draw() -> void:
		var r := Rect2(2, 2, 42, 42)
		draw_rect(r.grow(2), Styl.ZLOTO if _hover else Styl.ZLOTO_CIEMNE)
		draw_rect(r, Color(0.05, 0.04, 0.03, 0.95))
		var p := _p()
		if p.is_empty():
			return
		var t := Styl.ikona_wpisu(p.wpis)
		if t:
			draw_texture_rect(t, r, false)
		var typ: String = p.wpis.get("typ", "pasywny")
		var f := Styl.czcionka(true)
		if p.odnowienie > 0:
			draw_rect(r, Color(0, 0, 0, 0.6))
			draw_string(f, Vector2(2, 32), str(p.odnowienie), HORIZONTAL_ALIGNMENT_CENTER, 42, 22, Color.WHITE)
		if typ == "zuzywalny":
			draw_string_outline(f, Vector2(26, 44), str(p.ladunki), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 4, Color.BLACK)
			draw_string(f, Vector2(26, 44), str(p.ladunki), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)
		if typ != "pasywny":
			draw_rect(r, Color("#7fd0ff") if typ == "aktywny" else Color("#9fe39b"), false, 1.5)
