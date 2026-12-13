extends Control
## Ekwipunek po lewej, półki w środku, wybrany towar i receptura po
## prawej. Model Wyprawa jest jedynym źródłem cen i warunków zakupu.
signal karta(j: Jednostka)
signal dalej
signal zmiana_bohatera(indeks: int)
signal transakcja
signal handel(typ: String, id: int, argument: String)
const U = preload("res://skrypty/widok/oprawa.gd")
const Szlak = preload("res://skrypty/widok/t155/szlak.gd")
const FILTRY := ["Wszystko", "Bierne", "Aktywne", "Zużywalne"]
const TYP := ["", "pasywny", "aktywny", "zuzywalny"]
var w: Wyprawa
var j: Jednostka
var wybrany: Dictionary
var _audio: Node
var _indeks := 0
var _filtr := 0
var _sprzedaz := -1
var _droga := Szlak.new()
var _lewy: Panel
var _prawy: Panel
var _polka: GridContainer
var _szukaj: LineEdit
var _zakladki: Control
var _scroll: ScrollContainer
var _info: Label
var _przyciski := {}
var sterowanie := true

func ustaw(wyprawa: Wyprawa, bohater: int, zloto: int, audio: Node) -> void:
	w = wyprawa
	_audio = audio
	_indeks = bohater
	j = w.druzyna[bohater]
	wybrany = w.oferta_sklepu().front()
	theme = Styl.motyw()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_droga)
	_droga.ustaw(w, "Kram wędrowca", zloto)
	_lewy = U.panel(self, Rect2(46, 175, 392, 600))
	_prawy = U.panel(self, Rect2(1147, 175, 407, 600))
	_zakladki = U.pole(self, Rect2(462, 175, 664, 51))
	_szukaj = LineEdit.new()
	_szukaj.placeholder_text = "Szukaj po nazwie lub właściwości…"
	_szukaj.clear_button_enabled = true
	add_child(_szukaj)
	_szukaj.position = Vector2(462, 235)
	_szukaj.size = Vector2(660, 43)
	_szukaj.text_changed.connect(func(_t: String) -> void: _towary())
	_scroll = ScrollContainer.new()
	add_child(_scroll)
	_scroll.position = Vector2(462, 298)
	_scroll.size = Vector2(664, 477)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	_polka = GridContainer.new()
	_polka.columns = 6
	_polka.add_theme_constant_override("h_separation", 9)
	_polka.add_theme_constant_override("v_separation", 10)
	_scroll.add_child(_polka)
	_info = U.napis(self, Rect2(245, 814, 875, 47), "Wybierz towar lub przedmiot z ekwipunku, by poznać szczegóły.", 17, Styl.KURZ, Styl.sans(), HORIZONTAL_ALIGNMENT_CENTER)
	var nazwa: String = "Dalej  ·  " + Wyprawa.NAZWY_POKOI[w.pokoj] if w.pokoj < Wyprawa.POKOJE else "Zakończ szlak"
	var b := U.przycisk(self, Rect2(1147,808,407,59), nazwa, dalej.emit, 21, true)
	b.name = "Dalej"
	b.icon = Styl.svg("right", Styl.ZLOTO, 23)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_odswiez_filtry()
	_odswiez()
	U.pokaz(self)

func _odswiez() -> void:
	_droga.sakwa.text = "%d złota" % w.zloto
	_droga.queue_redraw()
	U.oproznij(_lewy)
	U.podpis(_lewy, Rect2(10, 22, 372, 29), "Drużyna")
	for i in range(4):
		var h := w.druzyna[i]
		var b := U.przycisk(_lewy, Rect2(28+85*i, 69, 80, 80), "", _bohater.bind(i))
		b.tooltip_text = "%s · %d / %d HP" % [h.nazwa(), ceili(h.hp), h.stat("zycie")]
		b.name = "Bohater%d" % h.id
		U.obraz(b,Rect2(2,2,76,76),Styl.portret(h.id,76),"kolo","kregi.0" if h == j else "kregi.2")
		if h == j:
			b.add_theme_stylebox_override("normal", Styl.przycisk_tlo(false, true))
		else:
			b.modulate = Color(.84,.84,.84)
	U.tytul(_lewy, Rect2(21,165,350,47), j.nazwa(), 30)
	var pasek := U.pole(_lewy, Rect2(53,221,286,20))
	pasek.draw.connect(func() -> void:
		Styl.rysuj_pasek(pasek, Rect2(0,0,286,20), j.procent_zycia(), 0, 4))
	U.napis(_lewy, Rect2(53,216,286,29), "%d / %d" % [ceili(j.hp), j.stat("zycie")], 16, Styl.PAPIER, Styl.sans(true), HORIZONTAL_ALIGNMENT_CENTER)
	U.podpis(_lewy, Rect2(16,271,360,26), "Ekwipunek",13)
	for i in range(Wyprawa.MIEJSCA):
		var r := Rect2(49 + (i%3)*102, 316 + floori(i/3.0)*99, 91, 91)
		if i >= j.przedmioty.size():
			U.linia(_lewy, r.grow(-5), Color(0,0,0,.34))
			U.tytul(_lewy, r, "·", 28, Styl.BRZEG)
			continue
		var p: Dictionary = j.przedmioty[i]
		var b := U.przycisk(_lewy, r, "", _wybierz.bind(p.wpis, i))
		b.name = "Slot%d" % (i+1)
		U.obraz(b,Rect2(0,0,91,91),Styl.ikona_wpisu(p.wpis),"kwadrat","ramy.4")
		if p.ladunki:
			U.napis(b, Rect2(54,55,28,26), str(p.ladunki), 17, Styl.PAPIER, Styl.sans(true), HORIZONTAL_ALIGNMENT_CENTER)
		b.tooltip_text = "%s · Sprzedaż za %d" % [p.wpis.nazwa, roundi(p.wpis.cena*.6)]
	U.przycisk(_lewy,Rect2(42,526,308,46),"Karta postaci   ·   Tab",karta.emit.bind(j))
	_towary(true)

func _bohater(i: int) -> void:
	_indeks = i
	j = w.druzyna[i]
	_sprzedaz = -1
	zmiana_bohatera.emit(i)
	_audio.ui("karta")
	_odswiez()

func _odswiez_filtry() -> void:
	U.oproznij(_zakladki)
	for i in range(FILTRY.size()):
		var b := U.przycisk(_zakladki, Rect2(i*167, 0, 159, 45), FILTRY[i], _zmien_filtr.bind(i), 17)
		if i == _filtr:
			b.add_theme_stylebox_override("normal", Styl.przycisk_tlo(false))

func _zmien_filtr(i: int) -> void:
	_filtr = i
	_audio.ui("karta")
	_odswiez_filtry()
	_towary()

func _towary(zachowaj := false) -> void:
	var wysokosc := _scroll.scroll_vertical if zachowaj else 0
	_przyciski.clear()
	U.oproznij(_polka)
	var szukane := _szukaj.text.strip_edges().to_lower()
	for d: Dictionary in w.oferta_sklepu():
		if _filtr != 0 and d.typ != TYP[_filtr]:
			continue
		if not szukane.is_empty() and szukane not in (str(d.nazwa) + " " + str(d.opis)).to_lower():
			continue
		var b := U.przycisk(_polka, Rect2(), "", _wybierz.bind(d, -1))
		b.name = d.id
		b.custom_minimum_size = Vector2(99,109)
		b.tooltip_text = "%s\n%s" % [d.nazwa, str(d.opis).replace(". ", ".\n")]
		b.mouse_entered.connect(_audio.ui.bind("karta"))
		var obraz := U.obraz(b, Rect2(9,1,81,81), Styl.ikona_wpisu(d), "kwadrat", "ramy.4" if d.get("unikalny",false) else "ramy.0")
		var moze := w.moze_kupic(d,j) == ""
		if not moze:
			obraz.modulate = Color(.64,.64,.64)
		U.napis(b,Rect2(0,78,99,25), str(w.cena(d,j)),16,Styl.ZLOTO if moze else Styl.KURZ,Styl.sans(true),HORIZONTAL_ALIGNMENT_CENTER)
		_przyciski[d.id] = b
	_scroll.set_deferred("scroll_vertical", wysokosc)
	if _sprzedaz < 0 and not _przyciski.has(wybrany.get("id", "")):
		wybrany = Katalog.przedmioty[_przyciski.keys()[0]] if not _przyciski.is_empty() else {}
	_szczegoly()

func _wybierz(d: Dictionary, slot: int) -> void:
	_sprzedaz = slot
	wybrany = d
	_audio.ui("wybor_karty")
	_szczegoly()

func _szczegoly() -> void:
	U.oproznij(_prawy)
	if wybrany.is_empty():
		U.tytul(_prawy, Rect2(0,240,407,48), "Brak towarów", 26)
		U.tytul(_prawy, Rect2(0,294,407,46), "Zmień kategorię lub wyszukiwanie.", 18, Styl.KURZ)
		return
	var d := wybrany
	var sprzedaj := _sprzedaz >= 0
	for k in _przyciski:
		var b: Button = _przyciski[k]
		var wybrano: bool = k == d.id and not sprzedaj
		b.add_theme_stylebox_override("normal", Styl.przycisk_tlo(false,true) if wybrano else Styl.ramka(Color("#080e10de"), U.LINIA, 1, 2))
	var typ: String = {"pasywny":"Bierny", "aktywny":"Aktywny", "zuzywalny":"Zużywalny"}[d.typ]
	if d.get("unikalny", false):
		typ += "  ·  Unikalny"
	U.podpis(_prawy, Rect2(10,23,387,30), typ, 13)
	U.obraz(_prawy, Rect2(126,63,155,155), Styl.ikona_wpisu(d))
	U.tytul(_prawy, Rect2(9,224,389,41), d.nazwa, 26)
	U.linia(_prawy, Rect2(45,274,317,1))
	var tekst := U.opis(_prawy, Rect2(29,289,349,149), d.opis, 17, Styl.PAPIER)
	tekst.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	var cena := w.cena(d,j)
	var powod := w.moze_kupic(d,j)
	var opis := ""
	if sprzedaj:
		opis = "Sprzedaż zwróci 60% ceny."
	elif not d.get("sklad", []).is_empty():
		var skladniki := PackedStringArray()
		for k in d.sklad:
			skladniki.append(Katalog.przedmioty[k].nazwa)
		opis = "Skład: " + ", ".join(skladniki)
		if cena < int(d.cena):
			opis += "   ·   −%d za składniki" % (int(d.cena)-cena)
	U.opis(_prawy, Rect2(23,432,361,76), opis, 15, Styl.SZALWIA).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var napis := "Sprzedaj za %d złota" % roundi(d.cena*.6) if sprzedaj else "Kup za %d złota" % cena
	if not powod.is_empty() and not sprzedaj:
		napis = powod + "  ·  %d" % cena
	var akcja := U.przycisk(_prawy, Rect2(27,516,353,57), napis, _transakcja, 20, true)
	akcja.name = "Transakcja"
	akcja.disabled = not sterowanie or (not sprzedaj and not powod.is_empty())

func daj_sterowanie(aktywne: bool) -> void:
	sterowanie = aktywne
	$Dalej.disabled = not aktywne
	_szczegoly()

func _transakcja() -> void:
	if not sterowanie:
		return
	var ok: bool
	if _sprzedaz >= 0:
		ok = w.sprzedaj(j,_sprzedaz) > 0
		if ok:
			handel.emit("sprzedaj", j.id, str(_sprzedaz))
		_info.text = "Sprzedano: " + str(wybrany.nazwa)
		_audio.ui("cofnij" if ok else "odmowa")
		_sprzedaz = -1
	else:
		ok = w.kup(wybrany, j)
		if ok:
			handel.emit("kup", j.id, str(wybrany.id))
			_audio.sprzet(wybrany)
			_info.text = "%s   ·   Kupiono: %s" % [j.nazwa(), wybrany.nazwa]
		else:
			_audio.ui("odmowa")
	if ok:
		_info.add_theme_color_override("font_color",Styl.SZALWIA)
		transakcja.emit()
		_odswiez()

func powtorz(typ: String, id: int, argument: String) -> bool:
	if id < 1 or id > 4:
		return false
	var kto := w.druzyna[id-1]
	if typ == "kup":
		var wpis: Dictionary = Katalog.przedmioty.get(argument, {})
		if wpis.is_empty() or wpis not in w.oferta_sklepu() or not w.kup(wpis, kto):
			return false
		_audio.sprzet(wpis)
		_info.text = "%s   ·   Kupiono: %s" % [kto.nazwa(), wpis.nazwa]
	elif typ == "sprzedaj" and argument.is_valid_int() and w.sprzedaj(kto,int(argument)) > 0:
		_audio.ui("cofnij")
		_info.text = "%s   ·   Sprzedano przedmiot" % kto.nazwa()
	else:
		return false
	_sprzedaz = -1
	_odswiez()
	return true
