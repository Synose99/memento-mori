extends Control
## Stan dziesięciu odcinków Szlaku, wspólny dla darów, kramu i finału.
const U = preload("res://skrypty/widok/oprawa.gd")
const NUMERY = preload("res://skrypty/widok/t155/belka.gd").RZYMSKIE
const ROZSTAW := 63
var _w: Wyprawa
var _tytul: String
var _przegrana := false
var sakwa: Label

func ustaw(w: Wyprawa, tytul: String, nagroda: int, porazka := false) -> void:
	_w = w
	_tytul = tytul
	_przegrana = porazka
	size = Vector2(1600, 151)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	U.napis(self, Rect2(60, 35, 393, 38), "POKÓJ  %s   /   X" % NUMERY[w.pokoj-1], 15, Styl.ZLOTO, Styl.kapitaliki())
	U.napis(self, Rect2(60, 76, 405, 42), w.nazwa_pokoju(), 26, Styl.PAPIER, Styl.czcionka())
	sakwa = U.napis(self, Rect2(1320, 35, 216, 53), "%d złota" % w.zloto, 29, Styl.ZLOTO, Styl.czcionka(), HORIZONTAL_ALIGNMENT_RIGHT)
	if nagroda > 0:
		U.napis(self, Rect2(1290, 91, 245, 32), "+%d za walkę" % nagroda, 17, Styl.SZALWIA, Styl.sans(true), HORIZONTAL_ALIGNMENT_RIGHT)
	for i in range(Wyprawa.POKOJE):
		var punt := U.pole(self, Rect2(800+(i-4.5)*ROZSTAW-20, 88, 40, 41))
		punt.mouse_filter = Control.MOUSE_FILTER_STOP
		punt.tooltip_text = "%s  ·  %s%s" % [NUMERY[i], Wyprawa.NAZWY_POKOI[i], "  ·  Strażnik" if i+1 in Wyprawa.STRAZNICY else ""]

func _draw() -> void:
	Styl.naroznik(self, Vector2(22,22),1,1)
	Styl.naroznik(self, Vector2(1578,22),-1,1)
	Styl.tytul(self, Vector2(800, 49), _tytul, 39)
	Styl.rysuj_znak(self, Vector2(1504-Styl.szerokosc(sakwa.text,29),62), 21, Styl.ikona("atrybuty.9"))
	for i in range(10):
		var p := Vector2(800+(i-4.5)*ROZSTAW,110)
		var teraz := _w.pokoj == i+1
		var kolor := Styl.ZLOTO if i < _w.pokoj else Styl.POPIOL
		if teraz:
			kolor = Styl.ZAR if _przegrana else Styl.SZALWIA
		if i > 0:
			draw_line(p-Vector2(41,0),p-Vector2(22,0),Color(kolor,.64))
		if teraz:
			draw_circle(p,23, Color(kolor,.14))
			draw_circle(p,20, kolor,false,1.4,true)
		Styl.tekst(self, p+Vector2(-21,6), NUMERY[i], 17, kolor, HORIZONTAL_ALIGNMENT_CENTER, 42)
		if i+1 in Wyprawa.AUGMENT_PO:
			draw_set_transform(p+Vector2(0,27),PI/4)
			draw_rect(Rect2(-3,-3,6,6),kolor)
			draw_set_transform(Vector2.ZERO)
		if i+1 in Wyprawa.STRAZNICY:
			draw_polyline(PackedVector2Array([p+Vector2(-8,-23),p+Vector2(-6,-17),p+Vector2(6,-17),p+Vector2(8,-23),p+Vector2(3,-20),p+Vector2(0,-26),p+Vector2(-3,-20),p+Vector2(-8,-23)]),Styl.ZAR,1.4,true)
