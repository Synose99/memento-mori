extends Control
## Krótkie odsłonięcie reguły walki przed pierwszą turą.
signal dalej
const U = preload("res://skrypty/widok/oprawa.gd")
const Korona = preload("res://skrypty/widok/t155/korona.gd")
const Tusz = preload("res://skrypty/widok/tusz_f01.gd")
var aktor := preload("res://teatr/obsada/aktor.gd").new()
var odruch := preload("res://teatr/odruch.gd").new()
var _czas := 0.0
var _koniec := false

func ustaw(j: Jednostka, w: Wyprawa) -> void:
	size = Vector2(1600,900)
	theme = Styl.motyw()
	var tlo := TextureRect.new()
	tlo.texture = load("res://zasoby/tla/%02d.webp" % w.pokoj)
	tlo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tlo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(tlo)
	tlo.size = size
	preload("res://skrypty/szlak_t155/szlak.gd").dekoracja(tlo,w.pokoj)
	U.zaslona(self,.23)
	var barwa := Styl.SKUPIENIE if j.id == 6 else Styl.ZLOTO
	var cien := U.pole(self,Rect2(0,0,1600,900))
	cien.draw.connect(func() -> void:
		for i in 18:
			cien.draw_set_transform(Vector2(1148,787),0,Vector2(1,.19))
			cien.draw_circle(Vector2.ZERO,345-i*14,Color(0,0,0,.1))
		cien.draw_set_transform(Vector2.ZERO)
		Styl.naroznik(cien,Vector2(29,29),1,1)
		Styl.naroznik(cien,Vector2(1571,871),-1,-1)
		Styl.tytul(cien, Vector2(452,330),j.nazwa(),58,Styl.PAPIER,.77)
		Styl._linia_zanikajaca(cien, Vector2(126,407),Vector2(452,407),barwa)
		Styl._linia_zanikajaca(cien, Vector2(778,407),Vector2(452,407),barwa))
	aktor.position = Vector2(1148,785)
	aktor.ustaw(j.id,631)
	add_child(aktor)
	Tusz.aktor(aktor)
	Korona.ustaw(aktor,j,631)
	U.podpis(self,Rect2(57,217,790,45),"Strażnik  ·  " + w.nazwa_pokoju(),16,barwa)
	U.opis(self,Rect2(140,433,625,130),j.regula(),23,Styl.PAPIER).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	U.przycisk(self,Rect2(292,607,320,60),"Do walki",koncz,23,true)
	U.pokaz(self)

func _process(dt: float) -> void:
	_czas += dt
	aktor.naloz(odruch.oblicz(aktor._id, {}, 0, 1, "none", [], [], _czas, true))
	if _czas > 6.5:
		koncz()

func koncz() -> void:
	if _koniec:
		return
	_koniec = true
	hide()
	dalej.emit()
	queue_free()
