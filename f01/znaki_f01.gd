extends Node2D
## Współrzędne 1600 × 900. Czas otrzymujemy z tej samej klatki co aktor i oceny.
const Barwy := preload("res://f01/paleta_f01.gd")
const OPIS := {"hold":"Trzymaj", "press":"Naciśnij", "release":"Puść"}
const POWOD := {"late":"Brak reakcji", "key":"Zły klawisz", "early":"Za krótko"}
var rytm: Rytm
var akcja: Dictionary
var uklad: Array
var punkty := PackedVector2Array()
var kolor := Color.WHITE
var _od := Vector2.ZERO
var _ms := 0.0
var _rozmiar := 1.0
var _pokaz := false
var _oceniono: Dictionary = {}
var _ostatni := -1
var _bez_ruchu := false
var _refleksy: Array[Dictionary] = []
var _rama: Texture2D
var obserwator := false

func zacznij(a: Dictionary, r: Rytm, wzor: Array) -> void:
	akcja = a
	rytm = r
	uklad = wzor
	punkty.resize(wzor.size())
	_od = Vector2.ZERO
	_ms = 0.0
	_oceniono.clear()
	_refleksy.clear()
	_ostatni = -1
	_rama = Styl.ikona("kregi.%d" % (0 if a.atak else Styl.OBRECZE_OBRON.get(a.obrona.id, 2)))
	kolor = Color("#7fddce") if a.tryb == "unik" else Color("#83c8e3")
	if a.atak:
		var bazowy: Array = Barwy.CZARY.get(a.czar.id, ["#e6bb7c"])
		kolor = Color(a.get("wariant", {}).get("pigment", bazowy[0]))

func krok(f: float, ms: float, dlon: Vector2, kamera: Transform2D, spokojnie: bool) -> void:
	_pokaz = akcja.atak or f >= float(akcja.czar.t[4]) - 61.0
	_bez_ruchu = spokojnie
	var k := 0.43 if akcja.atak else 0.19
	var cel := ((dlon - Vector2(560,320)) * k).clamp(Vector2(-53,-57),Vector2(56,72))
	# Odpowiednik wygładzenia 0,27 przy 60 Hz. Wynik nie zależy od liczby wywołań rysowania.
	var dt := maxf(0.0, ms - _ms)
	_od = Vector2.ZERO if spokojnie else _od.lerp(cel, 1.0 - pow(0.73, dt * 0.06))
	_ms = ms
	_rozmiar = kamera.get_scale().x
	for i: int in uklad.size():
		punkty[i] = kamera * (Vector2(560, 343) + _od + uklad[i])
		if rytm.oceny[i] != null and not _oceniono.has(i):
			_oceniono[i] = ms
			_ostatni = i
	queue_redraw()

func pierwszy() -> int:
	if rytm.czeka_na_puszczenie(_ms):
		return 3
	if rytm.trzyma(_ms):
		return 1
	return rytm.oceny.find(null)

func _draw() -> void:
	if not rytm:
		return
	var teraz := pierwszy()
	for wpis: Dictionary in _refleksy:
		_rozblysk(wpis)
	if _pokaz and not obserwator:
		for i: int in punkty.size():
			if i != teraz:
				_kolo(i, false)
		if teraz >= 0:
			_kolo(teraz, true)
	draw_set_transform(Vector2.ZERO)
	_podpis(teraz)

func _kolo(i: int, aktywny: bool) -> void:
	var s: Dictionary = rytm.kroki[i]
	var czeka := i == 3 and rytm.czeka_na_puszczenie(_ms)
	var trzyma := i == 1 and rytm.trzyma(_ms)
	var koniec := _oceniono.has(i) and not czeka and not trzyma
	var dt: float = _ms - _oceniono.get(i, _ms)
	var alfa := clampf(1.0 - (dt - 115.0) / 190.0, 0, 1) if koniec else (1.0 if aktywny else 0.53)
	if alfa <= 0.001:
		return
	draw_set_transform(punkty[i], 0, Vector2.ONE * _rozmiar)
	var barwa := kolor if aktywny else Color("#ded7c3")
	var tlo := Color("#161310")
	if koniec:
		var dobre: bool = rytm.oceny[i] in ["perfect", "good"]
		tlo = Color("#174d33") if dobre else Color("#601c16")
		barwa = Color("#a7efa6") if dobre else Color("#ff9d87")
	elif czeka:
		tlo = Color("#583421")
	elif trzyma:
		tlo = Color("#102e41")
	var w_punkt: bool = aktywny and absf(_ms - s.at) <= rytm.okno_perfect
	if aktywny or koniec:
		for n: int in range(7, 0, -1):
			draw_arc(Vector2.ZERO, 46, 0, TAU, 64, Color(barwa, alfa * 0.040), n * 4.0, true)
	draw_circle(Vector2.ZERO, 48, Color(tlo, alfa * 0.94), true, -1, true)
	if aktywny:
		draw_texture_rect(_rama, Rect2(-50,-50,100,100),false,Color(1,1,1,alfa*.79))
	draw_arc(Vector2.ZERO, 45, 0, TAU, 80, Color(Color.WHITE if w_punkt else barwa, alfa), 4.0 if w_punkt else 2.4, true)
	draw_arc(Vector2.ZERO, 39, 0, TAU, 80, Color(barwa, 0.42 * alfa), 1.2, true)
	if trzyma:
		var u := clampf((_ms - s.at) / maxf(1.0, rytm.trzymaj_do - s.at), 0.0, 1.0)
		if u > 0.0:
			draw_arc(Vector2.ZERO, 45, -PI * 0.5, TAU * u - PI * 0.5, 64, Color("#9cddff"), 5, true)
	elif aktywny and not czeka and _ms >= s.from:
		var r := 45.0 * (1.0 + 0.94 * clampf((s.at - _ms) / maxf(1.0, s.at - s.from), 0.0, 1.0))
		for strona: float in [0.0, PI]:
			draw_arc(Vector2.ZERO, r, strona - 0.98, strona + 0.98, 48, Color(kolor, 0.22), 11, true)
			draw_arc(Vector2.ZERO, r, strona - 0.98, strona + 0.98, 48, kolor, 5, true)
	elif czeka and not _bez_ruchu:
		draw_arc(Vector2.ZERO, 48, 0, TAU, 72, Color("#ffbd51", 0.38 + 0.26 * cos(_ms * TAU / 1150.0)), 4.0, true)
	var rodzaj: String = ("release" if rytm.wcisniety() else "hold") if czeka else s.kind
	var znak := Color(barwa, alfa)
	var p := Vector2(0,-19)
	var kierunek := -1.0 if rodzaj == "release" else 1.0
	var v := Vector2(0, kierunek)
	draw_polyline(PackedVector2Array([p + Vector2(-7, -3 * kierunek), p + v * 4, p + Vector2(7, -3 * kierunek)]), znak, 2.8, true)
	if rodzaj != "press":
		draw_line(p - v * 8, p + v * 4, znak, 2.6, true)
		draw_line(p + Vector2(-8, kierunek * 9), p + Vector2(8, kierunek * 9), znak, 2.6, true)
	var dlugi: bool = s.key in ["Space", "Shift"]
	Styl.tekst(self, Vector2(-45, 17 if dlugi else 23), Rytm.etykieta(s.key), 21 if dlugi else 36, Color("#fff7dc", alfa), HORIZONTAL_ALIGNMENT_CENTER, 90, Styl.sans(true), 3)

func _podpis(i: int) -> void:
	var kto: Jednostka = akcja.kto
	var tytul: String = akcja.czar.nazwa if akcja.atak else akcja.obrona.nazwa
	var podpis := kto.nazwa()
	if not akcja.atak:
		podpis += "   ·   " + akcja.czar.nazwa
	if akcja.get("wariant", {}).has("nazwa"):
		tytul += " · " + str(akcja.wariant.nazwa)
	for n: int in range(22):
		draw_rect(Rect2(0, 680 + n * 10, 1600, 10), Color(0.012, 0.016, 0.014, smoothstep(0,20,n) * 0.86))
	Styl.tekst(self, Vector2(80, 751), podpis.to_upper(), 16, Styl.ZLOTO, HORIZONTAL_ALIGNMENT_CENTER, 1440, Styl.sans(true))
	var px := 34
	while px > 19 and Styl.szerokosc(tytul,px) > 642:
		px -= 1
	Styl.tytul(self, Vector2(800, 781), tytul, px, Styl.PERGAMIN, .66)
	_zycie(akcja.kto if akcja.atak else akcja.cel, 69)
	_zycie(akcja.cel if akcja.atak else akcja.kto, 1253)
	for j: int in rytm.oceny.size():
		var o: Variant = rytm.oceny[j]
		var c: Color = Styl.OCENY.get(o, Styl.ZLOTO)
		var x := 800.0 + (j - (rytm.oceny.size() - 1) * 0.5) * 26
		draw_set_transform(Vector2(x, 819), PI / 4)
		draw_rect(Rect2(-5, -5, 10, 10), Color(c, 0.18 if o == null else 1.0))
		draw_rect(Rect2(-5, -5, 10, 10), c, false, 1.5, true)
	draw_set_transform(Vector2.ZERO)
	var tekst := ""
	var farba := Styl.PERGAMIN
	if obserwator:
		tekst = "Obserwujesz rytuał"
	elif not _pokaz:
		tekst = "Przygotuj się"
	elif rytm.czeka_na_puszczenie(_ms):
		tekst = "Puść spację" if rytm.wcisniety() else "Naciśnij i puść spację"
	elif rytm.trzyma(_ms):
		tekst = "Trzymaj " + Rytm.etykieta(rytm.klawisze[1])
	elif i >= 0 and rytm.klawisze[i] == "Space":
		tekst = "Puść spację" if i == 3 else "Trzymaj spację"
	elif _ostatni >= 0 and _ms - _oceniono[_ostatni] < 560.0:
		var w: Dictionary = rytm.wiersze[_ostatni]
		var powod: String = "Auto" if rytm.auto != "manual" else POWOD.get(w.reason, "%+d ms" % w.offset)
		tekst = Styl.NAZWY_OCEN[w.grade] + " · " + powod
		farba = Styl.OCENY[w.grade]
	elif i >= 0:
		tekst = OPIS[rytm.kroki[i].kind] + " " + Rytm.etykieta(rytm.klawisze[i])
	else:
		tekst = "Zatrzymano %d z 3" % akcja.odparte if not akcja.atak else ""
	var stan := "Moc %d%%" % roundi(rytm.moc * 100.0) if akcja.atak else "Otrzymano %d obr." % roundi(akcja.obrazenia)
	Styl.tekst(self, Vector2(80, 860), tekst + ("    ·    " if tekst else "") + stan, 20, farba, HORIZONTAL_ALIGNMENT_CENTER, 1440, Styl.sans(true))

func _zycie(j: Jednostka, x: float) -> void:
	var barwa := Styl.SZALWIA if j.bohater() else Styl.ZAR
	Styl.tekst(self,Vector2(x,816),j.nazwa(),20,barwa)
	var tekst := "%d / %d" % [ceili(j.hp), j.stat("zycie")]
	if j.oslona > 0:
		tekst += "  +%d" % ceili(j.oslona)
	Styl.tekst(self,Vector2(x+104,816),tekst,16,Styl.OSLONA if j.oslona else Styl.PAPIER,HORIZONTAL_ALIGNMENT_RIGHT,174,Styl.sans(true))
	Styl.rysuj_pasek(self,Rect2(x,830,278,10),j.procent_zycia(),2 if j.bohater() else 0,4)

## Odpowiednik pełnej ścieżki sparks(). Nie tworzy drugiego pocisku ani drugiej oceny.
func odparcia(f: float, reakcje: Array, punkt: Vector2, kamera: Transform2D) -> void:
	_refleksy.clear()
	if akcja.atak:
		return
	for i: int in 3:
		var dt: float = f - akcja.czar.t[4 + i]
		if dt >= 0.0 and dt < 19.0 and reakcje[i] in ["block", "dodge"]:
			_refleksy.append({"i":i,"p":dt / 19.0,"miejsce":kamera * punkt,"blok":reakcje[i]=="block"})

func _rozblysk(w: Dictionary) -> void:
	var c := Color(["","#c5da83","#bcc6f1","#f5c571","#ff9c6e"][akcja.cel.id])
	var p: float = w.p
	var a := (1.0-p) * (1.0-p)
	draw_set_transform(w.miejsce, 0, Vector2.ONE * _rozmiar)
	for n: int in range(10,0,-1):
		draw_circle(Vector2.ZERO,9*n,Color(c,a*(1.0-p)*0.084))
	if _bez_ruchu:
		return
	for j: int in 12:
		var faza: float = j * 2.399 + w.i
		var d := 9.0 * sin(faza)
		var barwa := Color(c,a*(0.85 if j==0 else 0.22))
		var szer := 3.2 if j==0 else 1.0 + (j%4)*0.35
		if w.blok:
			draw_arc(Vector2(-91,0),91+d+p*29,-0.26-0.325*(1+cos(faza)),0.55+0.23*cos(1.7*faza),30,barwa,szer,true)
		else:
			var start := Vector2(-p*92 + d*2, d*1.7)
			var linia := PackedVector2Array()
			for k: int in 17:
				var u := k/16.0
				var b := Vector2(5,-13)
				linia.append(start + Vector2(-42,20).lerp(b,u).lerp(b.lerp(Vector2(73+d*4,-4),u),u))
			draw_polyline(linia,barwa,szer,true)
	for j: int in 20:
		var kat: float = j*2.399 + w.i
		var v := Vector2.from_angle(kat)
		var q := v*((20 + (j*13%19)*6)*p) + Vector2(0,p*p*53)
		draw_line(q,q+v*9,Color(c,a),1+j%3,true)
