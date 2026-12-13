extends Node
## T/155 w F01. Jeden zegar pogody dla pola 4×4 i zbliżenia obrzędu.
## Nie nasłuchuje klawiszy, nie zmienia czasu gry, kamery ani przebiegu akcji.

const PLANSZA := preload("res://skrypty/szlak_t155/szlak.gdshader")
const WIATR := preload("res://skrypty/szlak_t155/wiatr_szlaku.gd")
const RUCH := preload("res://skrypty/szlak_t155/ruch_szlaku.gd")
const SWIATLO := preload("res://skrypty/szlak_t155/oswietlenie.gd")
const DANE := "res://teatr/dane/szlak.json"
const KADR := Vector2(1600, 900)
enum Tryb { ZYWY, SUBTELNY, PAUZA }

var tryb := Tryb.ZYWY
var sila := 1.0
var podmuch := 0.0
var pokoj: Dictionary
var farba := ShaderMaterial.new()
var _numer := 0
var _czas := 0.0
var _rytm := 0.0
var _burza := 0.0
var _zrodla := PackedVector4Array()
var _ruch := RUCH.new()
var _wiatr := WIATR.new()
var _swiatlo := SWIATLO.new()
var _plan := Node2D.new()
var _pole: Node2D
var _detal: Node2D
var _obraz: CanvasItem
var _lekko := false
var _ekran := false
var _wczytanie := ""
var _nastepna: Texture2D


## Jeden punkt włączenia po pole.ustaw(). Właścicielem jest instancja walki.
static func podlacz(widok: Node, pole: Node2D, detal: Node2D, nr: int) -> void:
	if "--tla=oryginal" in OS.get_cmdline_user_args():
		return
	var ster = widok.get_node_or_null("SzlakT155")
	if ster == null:
		ster = new()
		ster.name = "SzlakT155"
		widok.add_child(ster)
	ster._pole = pole
	ster._detal = detal
	ster._obraz = pole.get("tlo")
	ster._ustaw(nr)


## Statyczny interfejs zachowuje dotychczasową zasłonę i odbiera mysz.
static func dekoracja(tlo: TextureRect, nr: int) -> void:
	if "--tla=oryginal" in OS.get_cmdline_user_args():
		return
	var ster = new()
	ster.name = "SzlakT155"
	ster._ekran = true
	ster._obraz = tlo
	tlo.add_child(ster)
	ster._ustaw(nr)
	tlo.resized.connect(ster._wykadruj)


func _ready() -> void:
	process_priority = 30 # Po przeliczeniu klatki F01, przed rysowaniem.
	_plan.name = "RuchT155"
	_plan.add_child(_wiatr)
	_plan.add_child(_ruch)
	_zrodla.resize(2)
	farba.shader = PLANSZA
	var opcje := OS.get_cmdline_user_args()
	if "--tla=pauza" in opcje:
		tryb = Tryb.PAUZA
	elif "--tla=subtelne" in opcje:
		tryb = Tryb.SUBTELNY


func _ustaw(nr: int) -> void:
	var dane: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DANE))
	_numer = nr
	pokoj = dane.rooms[nr-1]
	var ustawienia := get_node_or_null("/root/Ustawienia")
	if ustawienia and ustawienia.get("ogranicz_ruch") == true:
		tryb = Tryb.PAUZA
	_lekko = _ekran or (ustawienia != null and ustawienia.get("jakosc_lekka") == true)
	sila = .58 if _lekko or tryb == Tryb.SUBTELNY else 1.
	farba.set_shader_parameter("ziemia",dane.ground)
	farba.set_shader_parameter("ekspozycja",pokoj.exposure)
	farba.set_shader_parameter("miejsce",nr)
	farba.set_shader_parameter("mgla",.086 if pokoj.weather in ["mist","water","reeds","smoke"] else .039)
	farba.set_shader_parameter("kierunek",-1.0 if nr%3 == 2 else 1.0)
	var barwy := PackedVector3Array()
	for i: int in range(2):
		var z: Dictionary = pokoj.lights[i]
		var kolor := Color(z.color)
		_zrodla[i] = Vector4(z.x,z.y,z.radius,z.power)
		barwy.append(Vector3(kolor.r,kolor.g,kolor.b))
	farba.set_shader_parameter("barwy",barwy)
	_zaczep(_obraz)
	_odswiez_lampy()
	# Następne malowidło przyda się także pod ekranem nagrody.
	if not _ekran and nr < dane.rooms.size() and _wczytanie.is_empty() \
	and not OS.has_feature("web") and DisplayServer.get_name() != "headless":
		var plik := "res://zasoby/tla/%02d.webp" % (nr+1)
		if ResourceLoader.load_threaded_request(plik, "Texture2D") == OK:
			_wczytanie = plik


func _zaczep(sprite: CanvasItem) -> void:
	_obraz = sprite
	_obraz.material = farba
	if _plan.get_parent() == null:
		_obraz.add_child(_plan)
	elif _plan.get_parent() != _obraz:
		_plan.reparent(_obraz,false)
	_wykadruj()


func _wykadruj() -> void:
	var tekstura: Texture2D = _obraz.get("texture")
	var rozmiar := tekstura.get_size()
	if _obraz is TextureRect:
		var pole := (_obraz as TextureRect).size
		var ramka := pole / rozmiar
		rozmiar *= maxf(ramka.x,ramka.y)
		_plan.position = .5*(pole-rozmiar)
	# Skalę najazdu i przesunięcie podczas QTE dziedziczymy z rodzica.
	_plan.scale = rozmiar / KADR


func ustaw_tryb(wartosc: int) -> void:
	tryb = clampi(wartosc,Tryb.ZYWY,Tryb.PAUZA) as Tryb


func _process(delta: float) -> void:
	if not _wczytanie.is_empty() and ResourceLoader.load_threaded_get_status(_wczytanie) != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		_nastepna = ResourceLoader.load_threaded_get(_wczytanie) as Texture2D
		_wczytanie = ""
	var gest := not _ekran and _detal.visible
	if not _ekran:
		var cel: CanvasItem = (_detal if gest else _pole).get("tlo")
		if cel != _obraz and cel.get("texture") != null:
			_zaczep(cel)
	if not _obraz.is_visible_in_tree():
		return
	if tryb != Tryb.PAUZA:
		var wolniej := tryb == Tryb.SUBTELNY or _lekko
		_czas = fmod(_czas + delta * (.68 if wolniej else 1.),86400.)
		var cel_sily := (.58 if wolniej else 1.) * (.60 if gest else 1.)
		sila = lerpf(sila,cel_sily,1.-exp(-delta*3.6))
		_odswiez_lampy()
	# Nawet przy nieruchomej pogodzie postać może wykonywać gest.
	if not _ekran:
		_swiatlo.aktualizuj(_pole,_detal,pokoj,_zrodla)


func _exit_tree() -> void:
	if not _wczytanie.is_empty():
		ResourceLoader.load_threaded_get(_wczytanie)
		_wczytanie = ""


func _pogoda() -> void:
	var t := _czas
	var fala := sin(t * 0.81 + _numer * 1.27)
	var poryw := pow(0.5 + 0.5 * sin(t * 1.43 + sin(0.53*t + _numer)), 2.0)
	var strona := -1.0 if _numer in [2, 5, 8] else 1.0
	podmuch = strona * (0.32 + 0.42*poryw + 0.22*fala + 0.04*sin(4.64*t))
	_rytm = 0.69*sin(t*1.52+_numer) + 0.31*sin(t*2.83+0.9*fala)
	# Pojaśnienie burzowej chmury narasta raz na kilkanaście sekund.
	# Obejmuje również aktorów, bez błysków pełnoekranowych.
	var faza := fposmod(t + 0.3, 12.6)
	var okno := smoothstep(0.92,1.63,faza) * (1.0-smoothstep(1.63,3.8,faza))
	_burza = okno * (0.8+0.2*sin(5.3*faza)) if _numer == 5 else 0.0
	farba.set_shader_parameter("sila_ruchu", sila)
	farba.set_shader_parameter("podmuch", podmuch)
	farba.set_shader_parameter("rytm", _rytm)
	farba.set_shader_parameter("rozblysk", _burza)
	_wiatr.rysuj(_numer,t,podmuch,sila)
	_ruch.rysuj(_numer,t,podmuch,sila)


func _odswiez_lampy() -> void:
	_pogoda()
	for i: int in range(2):
		var z: Dictionary = pokoj["lights"][i]
		var t := _czas * float(z["speed"])
		var migotanie := 0.52 * sin(t * 2.7 + i * 2.13) + 0.31 * sin(t * 5.13 + 0.9) + 0.17 * sin(t * 10.6 + 1.6)
		var moc := float(z["power"]) * (1.0 + sila * float(z["flicker"]) * migotanie)
		if i == (1 if _numer == 2 else 0):
			farba.set_shader_parameter("oddech_lampy", migotanie)
		if i == 0:
			match _numer:
				1, 2: moc *= 1.0 + 0.085*_rytm*sila
				4: moc *= 1.0 + 0.16*_rytm*sila
				5: moc *= 1.0 + 0.58*_burza*sila
				6:
					# Ruch środkowego ognika w shaderze i oświetlenie F01 mają wspólną pozycję.
					var u := 1.06*_czas
					var dx := 0.013*sin(1.52*u)+0.004*sin(3.17*u)
					var dy := 0.013*sin(2.21*u)+0.006*cos(4.13*u)-0.015
					_zrodla[i].x = float(z["x"])+dx
					_zrodla[i].y = float(z["y"])+dy

					moc *= 1.0 + (0.15*sin(2.51*u)+0.13*cos(3.43*u))*sila
				7: moc *= 1.0 + 0.13*_rytm*sila
				8, 9, 10:
					var puls := _puls_glebi()
					farba.set_shader_parameter("puls_glebi",puls)
					var poziom := .76 if _numer == 10 else .41
					moc *= 1.0 + (puls-poziom)*.43*sila
		_zrodla[i].w = moc

	farba.set_shader_parameter("zrodla", _zrodla)
	farba.set_shader_parameter("czas", _czas)


func _puls_glebi() -> float:
	if _numer == 8:
		var faza := .92*_czas+.12*sin(2.07*_czas)
		return pow(.5+.5*sin(faza+.48),2.)
	if _numer == 9:
		# Początek tej samej fali, która z opóźnieniem dochodzi do urwiska.
		var n := .5+.5*sin(.924*_czas+.12*sin(1.7*_czas))
		return n*n*(1.38-.38*n)
	return .76+.24*sin(2.53*_czas+.52*podmuch)
