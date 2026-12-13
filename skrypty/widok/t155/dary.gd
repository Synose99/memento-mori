extends Control
## Trzy dary jednej rzadkości. Przy darach osobistych widać od razu
## wszystkie pięć ikon, a kolorem zaznaczone są modyfikowane czary.
signal wybrano(dar: Dictionary, postac: Jednostka)
const U = preload("res://skrypty/widok/oprawa.gd")
const SZLAK = preload("res://skrypty/widok/t155/szlak.gd")
const JAKOSC := {"srebrny": ["Srebrny", "#bcd2e0", "kregi.2"], "zloty": ["Złoty", "#ffc66f", "kregi.0"], "pryzmatyczny": ["Pryzmatyczny", "#d9b1ff", "kregi.4"]}
var _audio: Node

func ustaw(w: Wyprawa, oferta: Array, nagroda: int, audio: Node) -> void:
	_audio = audio
	theme = Styl.motyw()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var droga := SZLAK.new()
	add_child(droga)
	droga.ustaw(w, "Wybierz dar", nagroda)
	for i in range(oferta.size()):
		var x := 800 + (i - (oferta.size()-1)*.5)*476
		_karta(w, oferta[i], x)
	U.napis(self, Rect2(210,818,1180,52), "Wybierz jeden augment. Pozostanie z bohaterem do końca wyprawy.", 18, Styl.PAPIER, Styl.sans(), HORIZONTAL_ALIGNMENT_CENTER)
	U.pokaz(self)

func _karta(w: Wyprawa, a: Dictionary, x: float) -> void:
	var jakosc: Array = JAKOSC[a.rzadkosc]
	var barwa := Color(jakosc[1])
	var karta := U.panel(self, Rect2(x-217, 225, 434, 560))
	karta.draw.connect(func() -> void:
		for sx in [-1, 1]:
			for sy in [-1,1]:
				Styl.naroznik(karta, Vector2(12 if sx>0 else 422,12 if sy>0 else 548),sx,sy, Color(barwa,.76))
		for n in range(12):
			karta.draw_circle(Vector2(217,30),93+n*2,Color(barwa,.014))
		Styl.rysuj_obraz(karta, Rect2(130,-54,174,174), Styl.ikona_wpisu(a), "kolo", jakosc[2]))
	U.podpis(karta, Rect2(20,129,394,24), jakosc[0], 13, barwa)
	U.tytul(karta, Rect2(16,157,402,44), a.nazwa, 28)
	var opis := U.opis(karta, Rect2(30,212,374,125), a.opis, 18, Styl.PAPIER)
	opis.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	opis.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var dla := int(a.dla)
	if dla:
		var czary := Katalog.czary_postaci(dla)
		var zmiany: Array = a.czary
		var bierny := zmiany.is_empty() and not a.has("wariant")
		var zakres := "Wszystkie czary" if zmiany.is_empty() else "Zmienia czar"
		U.podpis(karta, Rect2(25,345,384,23), "Dar bierny" if bierny else zakres,12,barwa)
		if bierny:
			U.obraz(karta,Rect2(184,375,66,66),Styl.portret(dla,76,"romb"),"romb","")
		for i in range(0 if bierny else 5):
			var c: Dictionary = czary[i]
			var aktywny := zmiany.is_empty() or zmiany.has(c.id)
			var bok := 66 if aktywny else 53
			var zn := U.obraz(karta, Rect2(217+(i-2)*71-bok*.5,407-bok*.5,bok,bok), Styl.ikona_czaru(c))
			zn.tooltip_text = c.nazwa
			zn.mouse_filter = Control.MOUSE_FILTER_STOP
			if not aktywny:
				zn.modulate = Color(.6,.55,.5,.54)
		var j := w.druzyna[dla-1]
		var b := U.przycisk(karta, Rect2(39,465,356,64), "Obdaruj " + ["Szeptuchę", "Guślarza", "Bartnika", "Strażniczkę"][dla-1], wybrano.emit.bind(a,j), 20, true)
		b.icon = Styl.portret(j.id, 48)
		b.expand_icon = true
		b.mouse_entered.connect(_audio.ui.bind("karta"))
	else:
		U.podpis(karta, Rect2(19,351,396,28), "Wybierz bohatera", 13, barwa)
		for i in range(4):
			var j := w.druzyna[i]
			var b := U.przycisk(karta, Rect2(23+98*i,396,94,133), "", wybrano.emit.bind(a,j))
			U.obraz(b,Rect2(5,9,84,84), Styl.portret(j.id), "kolo", "kregi.0")
			U.tytul(b, Rect2(0,95,94,28), j.nazwa(), 15)
			b.tooltip_text = "Daj: " + j.nazwa()
			b.mouse_entered.connect(_audio.ui.bind("karta"))
