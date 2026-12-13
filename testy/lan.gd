extends SceneTree
## Dwa–cztery niezależne procesy, prawdziwy ENet przez 127.0.0.1.
## Uruchamianie: python narzedzia/proba_lan.py <godot_console.exe> 4
var gra
var siec
var host := false
var ile := 2
var port := 24681
var _numer := 0
var _znak := 0
var _start := 0
var _wynik := ""
var _zamykam := false
var _kadry := ""

func _init() -> void:
	for p in OS.get_cmdline_user_args():
		if p == "--gospodarz":
			host = true
		elif p.begins_with("--ile="):
			ile = int(p.get_slice("=",1))
		elif p.begins_with("--port="):
			port = int(p.get_slice("=",1))
		elif p.begins_with("--kadry="):
			_kadry = p.trim_prefix("--kadry=")
			DirAccess.make_dir_recursive_absolute(_kadry)
	_start = Time.get_ticks_msec()
	_wejdz.call_deferred()

func _wejdz() -> void:
	gra = load("res://sceny/gra.tscn").instantiate()
	root.add_child(gra)
	gra.ognisko()
	siec = gra.krag
	siec.rozpoczecie.connect(_ustaw_szyk)
	siec.przerwano.connect(_blad)
	if host:
		if siec.zaloz("127.0.0.1", port) != OK:
			_blad("Nie uruchomiono testowego serwera")
		else:
			print("LAN GOTOWY")
	else:
		if siec.dolacz("127.0.0.1",port) != OK:
			_blad("Brak klienta")

func _ustaw_szyk(_ziarno: int) -> void:
	var b: Bitwa = gra.wyprawa.bitwa
	for j in b.potwory:
		if j.id != 8:
			j.hp = 0
		else:
			j.hp = 350
			j.baza.zycie = 350
			j.baza.unik = 0
	for j in b.bohaterowie:
		j.baza.precyzja = 100
	b.bohaterowie[0].dodaj_przedmiot(Katalog.przedmioty.garsc_popiolu)
	b.kolejka.assign([b.bohaterowie[0],b.potwory[3],b.bohaterowie[2],b.bohaterowie[3]])
	b.zamiary[b.potwory[3]] = {"nr":1, "cel":b.bohaterowie[1]}

func _process(_dt: float) -> bool:
	if _zamykam or not siec:
		return false
	if Time.get_ticks_msec()-_start > 65000:
		_blad("Przekroczono czas w kroku %d · %s" % [siec.numer,gra.strona])
		return false
	if not siec.trwa:
		if host and siec.gracze.size() == ile and _numer == 0:
			_numer = -1
			_startuj()
		return false
	if siec.gotowe and _numer != siec.numer:
		_numer = siec.numer
		_znak = 0
		_decyzja(_numer)
	if gra.ekran and gra.ekran.stan == "zblizenie" and siec.moja_tura():
		_qte()
	return false

func _startuj() -> void:
	if not _kadry.is_empty():
		await create_timer(.35).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(_kadry.path_join("ognisko.png"))
	siec.rozpocznij(135, 2.0)

func _decyzja(n: int) -> void:
	print("LAN krok ",n, " · ", gra.strona, " · gracz ", siec.numer_gracza(siec.steruje))
	if n == 4:
		gra.wyprawa.bitwa.potwory[3].hp = 1.0
	if n == 5:
		var oceny: Dictionary = gra.wyprawa.bitwa.licznik
		if oceny.perfect + oceny.good + oceny.bad + oceny.miss != 15 or oceny.perfect + oceny.good < 9 or (ile > 2 and oceny.miss < 2):
			_blad("Niewłaściwa liczba gestów " + str(oceny))
			return
		_wynik = str(oceny)
	if n == 7:
		var w: Wyprawa = gra.wyprawa
		if w.pokoj != 2 or w.druzyna[0].przedmioty.size() != 2 or w.wybrane_augmenty.size() != 1:
			_blad("Brak przedmiotu, daru lub przejścia")
			return
		_zamykam = true
		print("ZGODNOSC ", _wynik, " ", w.pokoj, " ", w.zloto, " ", w.bitwa.rng.state, " ", w.wybrane_augmenty)
		await create_timer(.52 if host else .36).timeout
		gra.wyjscie()
		return
	if not siec.moja_tura():
		return
	await create_timer(.18).timeout
	if _zamykam:
		return
	match n:
		1, 3, 4:
			if n == 1:
				gra.ekran._wybierz_przedmiot(0)
				gra.ekran._klik_pola(gra.wyprawa.bitwa.potwory[3])
			gra.ekran._wybierz_czar(1)
			gra.ekran._klik_pola(gra.wyprawa.bitwa.potwory[3])
		2:
			gra.ekran._wybierz_obrone("obrona_2" if ile == 2 else "unik")
		5:
			var d: Dictionary = gra._oferta[0]
			gra._dary.wybrano.emit(d,gra.wyprawa.druzyna[maxi(0,int(d.dla)-1)])
		6:
			gra._kupiec._wybierz(Katalog.przedmioty.galaz_tarniny,-1)
			gra._kupiec._transakcja()
			gra._kupiec.dalej.emit()

func _qte() -> void:
	var r: Rytm = gra.ekran.rytm
	if _znak >= r.klawisze.size() or gra.ekran._ms() < r.czasy[_znak]-9:
		return
	var k := r.klawisze[_znak]
	if ile > 2:
		# Sprawdzamy również błąd, brak reakcji i przetrzymaną spację.
		if _numer == 2 and _znak == 0:
			k = "X"
		if _numer == 3 and _znak == 1:
			_znak += 1
			return
		if _numer == 4 and _znak == 3:
			if ile == 4 or gra.ekran._ms() < r.czasy[3]+600:
				return
	var e := InputEventKey.new()
	e.physical_keycode = KEY_SPACE if k == "Space" else (KEY_SHIFT if k == "Shift" else OS.find_keycode_from_string(k))
	e.keycode = e.physical_keycode
	e.pressed = _znak < 3
	root.push_input(e, true)
	_znak += 1

func _blad(opis: String) -> void:
	if _zamykam:
		return
	_zamykam = true
	push_error("LAN: " + opis)
	quit(1)
