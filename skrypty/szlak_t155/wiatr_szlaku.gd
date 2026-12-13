extends Node2D
## Rośliny i tkaniny przy drodze. Siatki powstają raz dla odwiedzonego pokoju.
## Zmiana klatki wymaga przekazania trzech liczb, także w wydaniu WebGL.

const FARBA := preload("res://skrypty/szlak_t155/wiatr_szlaku.gdshader")
# Format oryginalnego WebP. Różnicę między 1672:941 a 16:9 uwzględniamy
# w skali osi, żeby zachować pozycję supła i styk odbicia z linią brzegu.
const KADR := Vector2(1600, 900)
const KOLUMNY := 1024
const ROZMIAR := Vector2(1672, 941)

var _widok := MeshInstance2D.new()
var _material := ShaderMaterial.new()
var _obrazy: Dictionary[int, ArrayMesh] = {}
var _parametry: Dictionary[int, ImageTexture] = {}
var _los := RandomNumberGenerator.new()
var _pokoj := -1

var _p := PackedVector2Array()
var _ton := PackedColorArray()
var _uv := PackedVector2Array()
var _ruch := PackedFloat32Array()
var _indeksy := PackedInt32Array()
var _pas := Vector2.ZERO
var _dane := Vector4.ZERO


func _ready() -> void:
	_material.shader = FARBA
	_widok.name = "Pasma wiatru"
	_widok.material = _material
	_widok.scale = KADR / ROZMIAR
	add_child(_widok)


func rysuj(n: int, t: float, podmuch: float, sila: float) -> void:
	if n != _pokoj:
		_pokoj = n
		_widok.visible = n in [1, 2, 3, 6, 7, 8]
		if _widok.visible:
			if not _obrazy.has(n):
				_obrazy[n] = _przygotuj(n)
			_widok.mesh = _obrazy[n]
			_material.set_shader_parameter("zakotwiczenia", _parametry[n])
	if _widok.visible:
		_material.set_shader_parameter("czas", t)
		_material.set_shader_parameter("podmuch", podmuch)
		_material.set_shader_parameter("sila", sila)


func _przygotuj(n: int) -> ArrayMesh:
	_los.seed = 75425 + 199 * n
	match n:
		1: _brzeg()
		2: _brzozy()
		3: _luk()
		6: _staw()
		7: _chata()
		8: _grob()
	var tab := []
	tab.resize(Mesh.ARRAY_MAX)
	tab[Mesh.ARRAY_VERTEX] = _p
	tab[Mesh.ARRAY_COLOR] = _ton
	tab[Mesh.ARRAY_TEX_UV] = _uv
	tab[Mesh.ARRAY_INDEX] = _indeksy
	var siatka := ArrayMesh.new()
	siatka.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tab, [], {}, Mesh.ARRAY_FLAG_USE_2D_VERTICES)
	# Dwa piksele na wierzchołek. Tablica jest stała, po pierwszym wejściu
	# nie przesyłamy co klatkę ani położeń, ani parametrów zgięcia.
	var wiersze := ceili(float(_p.size() * 2) / KOLUMNY)
	_ruch.resize(wiersze * KOLUMNY * 4)
	var dane := Image.create_from_data(KOLUMNY, wiersze, false, Image.FORMAT_RGBAF, _ruch.to_byte_array())
	_parametry[n] = ImageTexture.create_from_image(dane)
	# Uwzględnia liście spadające z korony i odbicia obliczane przez GPU.
	siatka.custom_aabb = AABB(Vector3(-300, -170, -2), Vector3(2350, 1300, 4))
	_p.clear()
	_ton.clear()
	_uv.clear()
	_ruch.clear()
	_indeksy.clear()
	return siatka


# Materiał w drugim pikselu, zgodny z wiatr_szlaku.gdshader. 0 — podmalówka,
# 1 — gałązki i trzciny, ±2 — bluszcz i jego cień, ±3 — wierzba i odbicie,
# 4 — strzecha, 5 — wstęgi, 6 — strzępy na płocie i korzeniu, 7 — lot liści.
func _powiew(typ: float, faza: float, nasada: Vector2, dlugosc: float, ugiecie: float) -> void:
	_pas = Vector2(typ, faza)
	_dane = Vector4(nasada.x, nasada.y, dlugosc, ugiecie)


func _punkt(p: Vector2, u: float, v: float, barwa: Color) -> void:
	var adres := _p.size() * 2
	_p.append(p)
	_ton.append(barwa)
	_uv.append(Vector2(adres % KOLUMNY, floorf(float(adres) / KOLUMNY)))
	_ruch.append(_dane.x)
	_ruch.append(_dane.y)
	_ruch.append(_dane.z)
	_ruch.append(_dane.w)
	_ruch.append(u)
	_ruch.append(v)
	_ruch.append(_pas.x)
	_ruch.append(_pas.y)


func _polacz(kolumny: int) -> void:
	var start := _p.size() - kolumny * 2
	for i: int in range(start, start + kolumny - 1):
		_indeksy.append(i)
		_indeksy.append(i+1)
		_indeksy.append(i+kolumny)
		_indeksy.append(i+kolumny)
		_indeksy.append(i+1)
		_indeksy.append(i+kolumny+1)


func _r(a: float, b: float) -> float:
	return _los.randf_range(a, b)


func _luk2(a: Vector2, b: Vector2, c: Vector2, u: float) -> Vector2:
	return (1.0-u)*(1.0-u)*a + 2.0*(1.0-u)*u*b + u*u*c


func _ped(a: Vector2, b: Vector2, c: Vector2, d: float, f: Color, g: Color, podzial: int = 8) -> void:
	for i: int in range(podzial + 1):
		var u := float(i) / podzial
		var m := _luk2(a, b, c, u)
		var lewo := ((b-a).lerp(c-b, u)).normalized().orthogonal() * d * (1.-.84*u)
		_punkt(m+lewo, u, -1., g.lerp(f, .46*u))
		_punkt(m-lewo, u, 1., f)
		if i: _polacz(2)


func _lisc(a: Vector2, os: Vector2, szer: float, skos: float, baza: Color, blask: Color, zebro: float = .65) -> void:
	# Malowana powierzchnia składa się wzdłuż żyłki. Kształt wynika z łuków
	# obu połówek, ich różnych długości oraz położenia szczytu.
	# Ujemny znak długości oznacza blaszkę. Jej czubek ugina się dodatkowo
	# względem pędu, podczas gdy nasada porusza się razem z łodygą.
	_dane.z = -_dane.z
	var bok := os.normalized().orthogonal()
	var gora := a + os
	var lokiec := a + os*.51 + bok*skos
	var zwrot := _r(.36, .88)
	for i: int in range(6):
		var u := float(i) *.2
		var m := _luk2(a, lokiec, gora, u)
		var szerokosc := szer * (pow(maxf(.0, sin(PI*u)), .78) * (1.19-.53*u)+.022)
		var smuga := pow(u, .55)
		_punkt(m-bok*szerokosc, u, -1., baza.lerp(blask, .14*smuga))
		_punkt(m-bok*szerokosc*.17, u, -.17, baza.lerp(blask, .51*smuga))
		_punkt(m+os*(.03*sin(PI*u)), u, .02, baza.lerp(blask, zebro*smuga))
		_punkt(m+bok*szerokosc*.68, u, .68, baza.lerp(blask, zwrot*smuga))
		_punkt(m+bok*szerokosc*_r(.94, 1.19), u, 1., baza.lerp(blask, .16 + .84*smuga))
		if i: _polacz(5)
	_dane.z = -_dane.z


func _galaz(a: Vector2, os: Vector2, h: float, swiatlo: Color, liczba: int, sila: float = .16) -> void:
	var cien := Color("#071217")
	var b := a + os*.45 + Vector2(0, -h*.23)
	var c := a + os
	_powiew(1., _r(0, 5.), a, os.length(), sila)
	_ped(a, b, c, 2., cien, swiatlo.lerp(cien, .57))
	for j: int in range(liczba):
		var u := _r(.21, .98)
		var korzen := _luk2(a, b, c, u)
		var wierzch := 1. if os.x>0 else -1.
		var wektor := Vector2(wierzch*_r(.41, .96), _r(-.29, .87))*h
		_lisc(korzen, wektor, _r(3., 7.), _r(-6., 9.), cien, swiatlo.lerp(cien, _r(.0, .54)))


func _trzciny(a: Vector2, n: int, wys: float) -> void:
	var cien := Color("#071416")
	var brzeg := Color("#4b6955")
	var faza := a.x*.007
	for i: int in range(n):
		var start := a + Vector2(_r(-19., 19.), _r(-4., 5.))
		var h := wys*_r(.55, 1.)
		var b := start + Vector2(_r(-16., 16.), -h*.63)
		var koniec := start + Vector2(_r(-21., 25.), -h)
		_powiew(1., faza+_r(-.5, .5), start, h, .205)
		_ped(start, b, koniec, 1.34, cien, brzeg)
		var u := _r(.35, .8)
		var l := _luk2(start, b, koniec, u)
		var obr := 1. if i%2==0 else -1.
		_lisc(l, Vector2(_r(10., 23.)*obr, -h*.57), _r(1.67, 3.54), obr*12., cien, brzeg)
		if i%2==0:
			var klos := Color("#a88e68").lerp(brzeg, .55)
			var g := ((koniec-b).normalized()+Vector2(.24, 0.)).normalized()
			_lisc(koniec-g*3., g*18., 2.8, 1.6, Color("#241f1a"), klos)
			for k: int in range(5):
				var u0 := k*.17
				_lisc(koniec+g*u0*13., g.rotated(_r(-.73, .45))*_r(5., 12.), 1.24, .7, cien, klos)
	for i: int in range(11):
		var start := a + Vector2(_r(-29., 29.), _r(-3., 6.))
		var h := wys*_r(.2, .48)
		_powiew(1., faza+_r(-.5, .5), start, h, .24)
		_lisc(start, Vector2(_r(-26., 29.), -h), _r(2., 5.), _r(-13., 11.), cien, brzeg)


func _brzeg() -> void:
	_trzciny(Vector2(577, 647), 5, 88.)
	_trzciny(Vector2(746, 657), 3, 58.)
	_trzciny(Vector2(1084, 654), 7, 84.)
	_trzciny(Vector2(1377, 655), 4, 92.)
	_galaz(Vector2(363, 239), Vector2(78, 39), 39., Color("#64735c"), 11)
	_galaz(Vector2(472, 101), Vector2(73, 24), 33., Color("#435c50"), 12)
	_galaz(Vector2(1516, 128), Vector2(-74, 29), 42., Color("#526754"), 10)
	_galaz(Vector2(1567, 352), Vector2(-69, 34), 33., Color("#3a5648"), 14)
	_galaz(Vector2(637, 396), Vector2(49, 4), 25., Color("#425948"), 7)


func _podmalowka(przekroje: Array[Vector3]) -> void:
	_powiew(0., 0., Vector2.ZERO, 0., 0.)
	var i := 0
	for s: Vector3 in przekroje:
		var u := float(i)/(przekroje.size()-1)
		for j: int in range(5):
			var k := .5*j-1.
			_punkt(Vector2(s.x, s.y+s.z*k), u, k, Color.WHITE)
		if i>0: _polacz(5)
		i+=1


func _welna(poczatek: Vector2, dl: float, r: float, faza: float, od: float, do: float, brzeg: float, rozwidlenie: float) -> void:
	_powiew(5., faza, poczatek, dl, rozwidlenie)
	var gestosc := int(ceil((do-od)*40.))
	var lico := Color("#552133") if dl > 300. else Color("#481a23")
	var cien := Color("#190c1b")
	for i: int in range(gestosc+1):
		var f := float(i)/gestosc
		var u := lerpf(od, do, f)
		var promien := r*(.92+.21*cos(11.*u+faza)+_r(-.18, .15))*(1.-smoothstep(.66, 1., f))
		if od > 0.0:
			promien *= smoothstep(0.0, 0.21, f)
		var poszarpane := 1.15*sin(41.*u)*sin(11.*u)
		var srodek := brzeg*smoothstep(.15, .83, f) + poszarpane
		for j: int in range(7):
			var v := float(j)/3.-1.
			var y := srodek + promien*v
			var x := y*(.19+.23*sin(12.*u+faza))
			var c := lico.lerp(cien, .24+.19*cos(j*2.7+faza)+.25*sin(8.*u))
			if j==0 or j==5: c = c.lerp(Color("#93505a"), .29)
			if i==0: c = c.lerp(cien, .52)
			_punkt(Vector2(x, y), u, v, c)
		if i: _polacz(7)


func _brzozy() -> void:
	_podmalowka([Vector3(1050, 247, 15), Vector3(1028, 252, 22), Vector3(996, 267, 25),
		Vector3(937, 279, 26), Vector3(890, 264, 26), Vector3(850, 265, 24), Vector3(816, 276, 36),
		Vector3(790, 287, 40), Vector3(758, 294, 32), Vector3(724, 298, 21), Vector3(691, 312, 17)])
	_podmalowka([Vector3(1052, 260, 14), Vector3(1039, 270, 18), Vector3(1011, 296, 24),
		Vector3(979, 312, 24), Vector3(945, 317, 25), Vector3(900, 325, 35),
		Vector3(854, 345, 38), Vector3(817, 361, 27), Vector3(776, 372, 16)])
	# Utrzymane są dwa różne kierunki wyjścia spod supła.
	for i: int in range(2):
		var dl := 346. if i==0 else 263.
		var punkt := Vector2(1047., 244.+i*8.)
		var r := 14.6-i*2.3
		var faza := .2+i*.57
		_welna(punkt, dl, r, faza, 0., .9, 0., 0.)
		_welna(punkt, dl, r*.59, faza, .52, 1.05, -10.9, -.023)
		_welna(punkt, dl, r*.46, faza, .57, .99, 10.3, .065)
		_welna(punkt, dl, r*.18, faza, .66, .85, 16., .052)
		_welna(punkt, dl, r*.12, faza, .6, .98, -16., -.031)
	for i: int in range(15):
		var start := Vector2(_r(100., 1795.), _r(-40., 34.))
		_powiew(7., i*.38197, start, _r(547., 679.), _r(.087, .15))
		var wys := _r(9., 19.)
		var blask := Color("#926749").lerp(Color("#6a9490"), _r(0., 1.))
		_lisc(Vector2(-.5*wys, 0.), Vector2(wys, 0.), wys*.29, wys*.15, Color("#261e24"), blask, 1.)


func _luk() -> void:
	var blask := Color("#516661")
	var cien := Color("#0c1616")
	var punkty := [Vector2(956, 219), Vector2(898, 249), Vector2(840, 314), Vector2(815, 414), Vector2(756, 458), Vector2(1439, 408)]
	for i: int in range(punkty.size()):
		var a: Vector2 = punkty[i]
		var strona := -1. if i<5 else 1.
		var b := a + Vector2(_r(-28., 30.), _r(33., 73.))
		var c := a + Vector2(strona*_r(6., 43.), _r(64., 113.))
		# Rzut cienia na kamieniu i liście powstają z tych samych punktów.
		var ziarno := _los.state
		for rodzaj: int in [-2, 2]:
			_los.state = ziarno
			_powiew(rodzaj, .76*i, a, c.distance_to(a), -.169)
			_ped(a, b, c, 1.7, cien, Color("#384538"))
			for j: int in range(8):
				var u := (float(j)+.48)/8.
				var k := 1. if j%2==1 else -1.
				var os := Vector2(k*_r(9., 19.), _r(13., 29.))
				var m := _luk2(a, b, c, u)
				var f := blask.lerp(cien, _r(.19, .62))
				_lisc(m, os, _r(5., 8.), k*4.6, cien, f)


func _staw() -> void:
	var korzenie := [Vector2(1038, 225), Vector2(1148, 239), Vector2(1198, 230),
		Vector2(1253, 242), Vector2(1321, 203), Vector2(1291, 248)]
	for i: int in range(korzenie.size()):
		var nasada: Vector2 = korzenie[i]
		var wysokosc: float = [85., 78., 96., 112., 91., 133.][i]
		for j: int in range(3):
			var a := nasada+Vector2(_r(-18., 13.), _r(-7., 9.))
			var c := a + Vector2(_r(-12., 28.), wysokosc*_r(.74, 1.))
			var b := a + Vector2((c.x-a.x)*.83-11., wysokosc*.45)
			var poswiata := Color("#5a6852") if i!=0 else Color("#767657")
			var cien := Color("#131811")
			var faza := a.x*.007+_r(-.3, .3)
			var param := _los.state
			for r: int in [-1, 1]:
				_los.state = param
				_powiew(r*3., faza, a, wysokosc, -.192)
				_ped(a, b, c, 1.08, cien, poswiata.lerp(cien, .61))
				for k: int in range(8):
					var u := .11*k+_r(0., .078)
					var m := _luk2(a, b, c, u)
					var os := Vector2(_r(-12., 11.), _r(14., 29.))
					var f := poswiata.lerp(cien, _r(.19, .62))
					_lisc(m, os, _r(2.1, 4.7), _r(-7., 3.), cien, f)


func _strzep(a: Vector2, wys: float, odchylenie: float, r: float, faza: float, barwa: Color, cien: Color, sila: float) -> void:
	_powiew(6., faza, a, wys, sila)
	var c := a + Vector2(odchylenie, wys)
	var b := a + Vector2(odchylenie*.91-7., wys*.39)
	for k: int in range(13):
		var u := k/12.
		var m := _luk2(a, b, c, u)
		var d := r*(.9+.15*cos(u*16.+faza)+_r(-.12, .11))*(1.-smoothstep(.38, 1., u))
		for j: int in range(5):
			var v := .5*j-1.
			var ton := barwa.lerp(cien, .46-.3*cos(u*3.86+faza+v*1.7)+.18*v)
			ton = ton.lerp(cien, u*u*.53)
			_punkt(m+Vector2(v*d, v*d*.31), u, v, ton)
		if k: _polacz(5)


func _chata() -> void:
	var cien := Color("#100710")
	var purpura := Color("#4e1b2b")
	for i: int in range(13):
		var u := i/12.
		var a := Vector2(1358.+u*107., 525.-u*21.)
		var h := _r(48., 89.)+28.*sin(PI*u)
		var f := u*2.15+_r(-.3, .3)
		_strzep(a, h, _r(-38., -6.), _r(4., 10.), f, purpura, cien, .38)
		_strzep(a+Vector2(3., 3.), h*_r(.42, .88), _r(-34., 5.), _r(.8, 2.1), f+.2, purpura, cien, .42)
	# Mokra strzecha reaguje wolniej niż cienkie nitki na ogrodzeniu.
	var okap := [Vector2(271, 309), Vector2(164, 381), Vector2(693, 350), Vector2(802, 390),
		Vector2(873, 421), Vector2(975, 430), Vector2(1068, 446)]
	for a: Vector2 in okap:
		for i: int in range(6):
			var punkt := a+Vector2(_r(-20., 22.), _r(-8., 4.))
			var g := _r(33., 86.)
			_powiew(4., punkt.x*.016, punkt, g, -.17)
			var kier := -1. if a.x<400. else 1.
			_lisc(punkt, Vector2(g*kier*_r(.17, .43), g), _r(1.44, 4.), kier*7.,
				Color("#100a12"), Color("#5b2838").lerp(Color("#201821"), _r(.15, .83)))


func _grob() -> void:
	for i: int in range(9):
		var u := i/8.
		var a := Vector2(121.+u*54., 586.+u*19.)
		var h := _r(39., 68.)+26.*sin(PI*u)
		_strzep(a, h, _r(-13., 17.), _r(3., 6.), u*1.56, Color("#54232d"), Color("#0c060b"), .41)
		_strzep(a, h*_r(.69, 1.1), _r(-9., 21.), _r(.68, 1.6), u*2.48, Color("#5d353b"), Color("#0c060b"), .48)
	# Dwa strzępy starego całunu poczerniałe od wilgoci. Bliższy hubom
	# łapie ich zielonkawe światło na prawej krawędzi.
	for j: int in range(2):
		for i: int in range(6):
			var u := i/5.
			var a := Vector2(867.+u*50., 571.+u*17.) if j==0 else Vector2(956.+u*52., 505.-u*9.)
			var h := _r(22., 44.)+sin(PI*u)*32.
			var c := Color("#5e704a") if j==1 else Color("#444b38")
			_strzep(a, h, _r(-9., 13.), _r(1.6, 4.7), 3.+j+u, c, Color("#121a10"), .35)
	_galaz(Vector2(293, 124), Vector2(76, 29), 29., Color("#344637"), 9)
