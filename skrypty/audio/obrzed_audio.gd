class_name ObrzedAudio
extends Node
## Memento Mori F01. Jedna instancja pod główną sceną, zachowywana między pokojami.
## WSZYSTKIE czasy publicznych metod walki to milisekundy zegara Rytm, po zmianie tempa.
##
## audio.scena("menu")
## audio.scena("wybor")  # przy faktycznym wyborze, potem "mapa" / "walka"
## audio.scena("walka", wyprawa.pokoj)
## audio.tura(wynik_nastepnej_tury)
## Po start_czaru, wyborze obrony i utworzeniu Rytm:
## audio.start_akcji(akcja, rytm, bitwa, tempo)
## Po każdym rytm.wejscie(k, dol, ms) od razu audio.wejscie(rytm, ms).
## Po rytm.postep(ms), przed rozliczeniem kontaktów: audio.klatka(rytm, ms, tempo).
## audio.kontakt(akcja, bitwa.kontakt(akcja, i, rytm.oceny, rytm.moc))
## Po bitwa.zakoncz(): audio.koniec_akcji(akcja). Przy cofnięciu: audio.anuluj_akcje().
## Widok wciąż sam odbiera rytm.zabierz_nowe(). Kontroler nie zmienia stanu symulacji.
## Ustawienia.glosnosc steruje Master. Pozostałe poziomy 0..1: ustaw_miks({ "qte": 0.9 }).
## W pauzie ręcznej wywołaj pauza(true/false). Pauza całego SceneTree działa niezależnie.

const BANK = preload("res://skrypty/audio/bank.gd")
const MUZYKA := "muzyka"
const LAS := "otoczenie"
const FX := "efekty"
const DLON := "qte"
const KIERUNKI := [-0.56, -0.27, 0.0, 0.27, 0.56]
const LIMIT := 44
const SPRZET := {
	"pierscien_bursztynu": 0, "sierp_zniwiarki": 1, "zwierciadlo_cyny": 2,
	"sakiewka_z_makiem": 3, "plaszcz_z_zapinka": 4, "flakon_z_rosa": 5,
	"mikstura_dziurawca": 5, "napar_maku": 5, "sol_gromnicza": 3,
	"chusta_z_lnu": 4, "kosc_rytmu": 0, "kaganek": 2
}
const DARY := {
	"oko_cmy": 0, "sloneczny_kolowrot": 1, "serce_debu": 2,
	"ksiezycowa_nic": 3, "pioro_gromu": 4, "iskra_odrodzenia": 5
}

class Glos:
	var player: AudioStreamPlayer
	var id: String
	var grupa: String
	var zakres: String
	var tor: String
	var baza: float
	var poziom := 1.0
	var cel := 1.0
	var zmiana := 0.0
	var gasnie := false
	var za := 0.0

	func przejdz(do_poziomu: float, sekundy: float) -> void:
		cel = do_poziomu
		zmiana = absf(cel - poziom) / maxf(sekundy, 0.001)
		if sekundy <= 0.0:
			poziom = cel

var _miks := { "muzyka": 1.0, "otoczenie": 1.0, "efekty": 1.0, "qte": 1.0, "lagodna_gora": false }
var _suma: StringName
var _szyny: Array[StringName] = []
var _bufory := {}
var _glosy: Array[Glos] = []
var _wolne: Array[AudioStreamPlayer] = []
var _tory := {}
var _ostatnie := {}
var _los := RandomNumberGenerator.new()
var _pauza := false
var _czas := 0.0
var _odstep := 0.0
var _ostatnia_karta := -1.0
var _scena := ""
var _pokoj := 1
var _skaza := 0
var _detal_za := 9.0
var _tlo := 1.0
var _puls := 1.0
var _ciszej_do := 0.0
var _akcja := {}
var _rytm: Rytm
var _bitwa: Bitwa
var _przed := {}
var _lokalny := true
var _tempo := 1.0
var _ms := 0.0
var _czar := ""
var _ocenione := {}
var _zapowiedziane := {}
var _kontakty := {}
var _stany := {}
var _trzyma := false
var _chwyt := false
var _puscil := false
var _zacisk := false
var _odlecial := false
var _ostatnia_klatka := 0.0
var _wyciszenie := false
var _wymuszone := false

func _ready() -> void:
	_los.randomize()
	_suma = _szyna("Suma", &"Master")
	var i := AudioServer.get_bus_index(_suma)
	var filtr := AudioEffectLowPassFilter.new()
	filtr.cutoff_hz = 5700.0
	filtr.resonance = 0.1
	AudioServer.add_bus_effect(i, filtr)
	AudioServer.set_bus_effect_enabled(i, 0, bool(_miks.lagodna_gora))
	var limiter := AudioEffectLimiter.new()
	limiter.ceiling_db = -1.3
	AudioServer.add_bus_effect(i, limiter)
	for k in range(KIERUNKI.size()):
		var bus := _szyna(str(k), _suma)
		_szyny.append(bus)
		if k != 2:
			var pan := AudioEffectPanner.new()
			pan.pan = float(KIERUNKI[k])
			AudioServer.add_bus_effect(AudioServer.get_bus_index(bus), pan)
	# Bez otwierania pliku w chwili naciśnięcia.
	for id in BANK.ZASOBY:
		var nazwa := str(id)
		if nazwa.get_slice("_", 0) in ["perfect","good","bad","miss","styk","pusc","luk",
				"pelny","wyrzut","blok","unik","uskok","cios","palce","karta","zacisk"]:
			_zasob(nazwa)

func _szyna(koniec: String, wyjscie: StringName) -> StringName:
	var nazwa := StringName("MM_%d_%s" % [get_instance_id(), koniec])
	AudioServer.add_bus()
	var i := AudioServer.bus_count - 1
	AudioServer.set_bus_name(i, nazwa)
	AudioServer.set_bus_send(i, wyjscie)
	return nazwa

func _exit_tree() -> void:
	reset()
	for p in _wolne:
		p.bus = &"Master"
	var usun := _szyny.duplicate()
	usun.append(_suma)
	for bus in usun:
		var i := AudioServer.get_bus_index(bus)
		if i > 0:
			AudioServer.remove_bus(i)
	_szyny.clear()

func _zasob(id: String) -> AudioStream:
	if _bufory.has(id):
		return _bufory[id]
	var wpis: Array = BANK.ZASOBY.get(id, [])
	if wpis.is_empty():
		return null
	var strumien := ResourceLoader.load(str(wpis[0])) as AudioStream
	if strumien == null:
		push_warning("Brak nagrania " + id)
		_bufory[id] = null
		return null
	# Nie zmieniaj współdzielonego zasobu z pamięci podręcznej silnika.
	if bool(wpis[3]):
		strumien = strumien.duplicate() as AudioStream
		if strumien is AudioStreamOggVorbis:
			strumien.loop = true
			strumien.loop_offset = 0.0
		elif strumien is AudioStreamWAV:
			strumien.loop_begin = 0
			strumien.loop_end = roundi(strumien.get_length() * strumien.mix_rate)
			strumien.loop_mode = AudioStreamWAV.LOOP_FORWARD
	_bufory[id] = strumien
	return strumien

func _wariant(podstawa: String, liczba := 4) -> String:
	var i := _los.randi_range(1, liczba)
	if i == int(_ostatnie.get(podstawa, 0)):
		i = 1 + i % liczba
	_ostatnie[podstawa] = i
	return "%s_%d" % [podstawa, i]

func _poziom(g: Glos) -> void:
	var v := g.baza * g.poziom * float(_miks[g.grupa])
	if g.id == "puls":
		v *= _puls
	elif g.grupa in [MUZYKA, LAS]:
		v *= _tlo
	g.player.volume_db = linear_to_db(maxf(v, 0.00001))

func _oddaj(i: int) -> void:
	var g := _glosy[i]
	if _tory.get(g.tor) == g:
		_tory.erase(g.tor)
	g.player.stop()
	g.player.stream_paused = false
	g.player.stream = null
	_wolne.append(g.player)
	_glosy.remove_at(i)

func _zgas(g: Glos, czas: float) -> void:
	if _tory.get(g.tor) == g:
		_tory.erase(g.tor)
	g.gasnie = true
	g.przejdz(0.0, czas)
	if czas <= 0.0 or g.player.stream_paused:
		g.player.stream_paused = false
		g.player.stop()

func _koniec(tor: String, czas := 0.015) -> void:
	if _tory.has(tor):
		_zgas(_tory[tor], czas)

func _wycisz_zakres(zakres: String, czas: float) -> void:
	for g in _glosy:
		if g.zakres == zakres and not g.gasnie:
			_zgas(g, czas)

func _miejsce() -> bool:
	if _glosy.size() < LIMIT:
		return true
	# Rezerwa dla dłoni. W przeciążeniu oddaj najstarszy drobiazg, nigdy pętlę.
	for i in range(_glosy.size()):
		var g := _glosy[i]
		if g.gasnie or (g.tor.is_empty() and g.grupa in [LAS, FX] and not g.id.ends_with("_smierc")):
			_oddaj(i)
			return true
	return false

func _graj(id: String, grupa := FX, sila := 1.0, strona := 0.0, tempo := 1.0,
		tor := "", zakres := "akcja", wej := 0.0, od := 0.0) -> Glos:
	if _szyny.is_empty() or sila <= 0.0 or (_pauza and zakres != "ui"):
		return null
	var zasob := _zasob(id)
	if zasob == null or not _miejsce():
		return null
	if tor != "":
		_koniec(tor, 0.012)
	var g := Glos.new()
	g.id = id
	g.grupa = grupa
	g.tor = tor
	g.zakres = zakres
	g.baza = float(BANK.ZASOBY[id][1]) * sila
	if _wolne.is_empty():
		g.player = AudioStreamPlayer.new()
		add_child(g.player)
	else:
		g.player = _wolne.pop_back()
	g.player.bus = _szyny[clampi(2 + roundi(strona / 0.28), 0, 4)]
	g.player.stream = zasob
	g.player.pitch_scale = clampf(tempo, 0.25, 4.0)
	if wej > 0.0:
		g.poziom = 0.0
		g.przejdz(1.0, wej)
	_poziom(g)
	if tor != "":
		_tory[tor] = g
	_glosy.append(g)
	g.za = _odstep
	if g.za <= 0.0:
		g.player.play(maxf(0.0, od))
	return g

func _process(delta: float) -> void:
	if not _pauza:
		_czas += delta
		var gest := _rytm != null and _lokalny and not _wyciszenie and (
			(_rytm.atak and not _odlecial) or (not _rytm.atak and _odlecial and _kontakty.size() < 3))
		var tlo := 0.67 if gest else 1.0
		if gest and _rytm.atak and not _rytm.czeka_na_puszczenie(_ms):
			var do_wyrzutu: float = (_rytm.czasy[3] - _ms) / _tempo
			if do_wyrzutu < 110.0:
				tlo = 0.18
		if _czas < _ciszej_do:
			tlo *= 0.51
		_tlo = move_toward(_tlo, tlo, delta * (11.0 if _tlo > tlo else 2.0))
		_puls = move_toward(_puls, 0.02 if gest else 1.0, delta * (15.0 if gest else 2.5))
		if _tory.has("las"):
			_detal_za -= delta
			if _detal_za <= 0.0 and _rytm == null:
				_graj("detal_%02d" % _pokoj, LAS, 0.9, _los.randf_range(-0.3,0.3),
					_los.randf_range(0.966,1.036), "detal", "tlo")
				_detal_za = _los.randf_range(9.0, 22.0)
	for i in range(_glosy.size()-1, -1, -1):
		var g := _glosy[i]
		if g.player.stream_paused:
			continue
		if g.za > 0.0:
			if g.gasnie:
				_oddaj(i)
				continue
			g.za -= delta
			if g.za > 0.0:
				continue
			g.player.play()
			continue
		g.poziom = move_toward(g.poziom, g.cel, g.zmiana * delta)
		if (g.gasnie and g.poziom <= 0.0) or not g.player.playing:
			_oddaj(i)
		else:
			_poziom(g)

func ustaw_miks(wartosci: Dictionary) -> void:
	for klucz in [MUZYKA, LAS, FX, DLON]:
		if wartosci.has(klucz):
			_miks[klucz] = clampf(float(wartosci[klucz]), 0.0, 1.0)
	if wartosci.has("lagodna_gora"):
		_miks.lagodna_gora = bool(wartosci.lagodna_gora)
		if not _szyny.is_empty():
			AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index(_suma), 0, bool(_miks.lagodna_gora))
	for g in _glosy:
		_poziom(g)

func miks() -> Dictionary:
	return _miks.duplicate()

func pauza(wstrzymaj: bool) -> void:
	_pauza = wstrzymaj
	for g in _glosy:
		if g.zakres != "ui" and not g.gasnie:
			g.player.stream_paused = wstrzymaj

func reset() -> void:
	anuluj_akcje()
	for i in range(_glosy.size()-1, -1, -1):
		_oddaj(i)
	_tory.clear()
	_ostatnie.clear()
	_bufory.clear()
	_pauza = false
	_scena = ""
	_skaza = 0
	_tlo = 1.0
	_puls = 1.0
	_ciszej_do = 0.0
	_ostatnia_karta = -1.0


# Muzyka i pogoda. To samo miejsce zachowuje ciągłość przy wejściu w potyczkę.
func _petla(tor: String, id: String, grupa: String, sila: float) -> void:
	var stary: Glos = _tory.get(tor)
	if stary != null:
		if stary.id == id:
			return
		_koniec(tor, 0.84)
	if id != "":
		_graj(id, grupa, sila, 0.0, 1.0, tor, "tlo", 0.74)

func scena(nazwa: String, pokoj := 1, skaza := 0) -> void:
	nazwa = str({"wygrana":"zwyciestwo","przegrana":"kleska","sklep":"mapa",
		"augment":"mapa","przedmioty":"mapa"}.get(nazwa, nazwa))
	pokoj = clampi(pokoj, 1, 10)
	skaza = clampi(skaza, 0, 2)
	if nazwa == _scena and pokoj == _pokoj and _skaza == skaza:
		return
	var nowa := nazwa != _scena
	var przelom := skaza == 2 and (_skaza != 2 or pokoj != _pokoj)
	if _pauza:
		pauza(false)
	if _rytm != null and (nowa or _pokoj != pokoj):
		anuluj_akcje()
	if _pokoj != pokoj or skaza == 2 or nowa:
		_koniec("detal", 0.34)
		_detal_za = _los.randf_range(3.0, 9.0)
	var walka := nazwa == "walka"
	var szlak := nazwa in ["mapa", "boss"] or walka
	var menu := nazwa in ["menu", "powrot"]
	_petla("las", "las_%02d" % pokoj if szlak and skaza < 2 else "", LAS, 1.0)
	_petla("skaza", "skaza" if szlak and skaza == 1 else "", MUZYKA, 1.0)
	_petla("muzyka", "walka" if walka else ("menu_petla" if menu else ("mapa" if nazwa == "mapa" else "")), MUZYKA, 1.0)
	_petla("puls", "puls" if walka else "", MUZYKA, 1.0)
	if przelom and szlak:
		_graj("pochloniecie", MUZYKA, 1.0, 0.0, 1.0, "pochloniecie", "tlo")
	elif not szlak or skaza != 2:
		_koniec("pochloniecie", 0.32)
	if nowa:
		if not ((nazwa in ["mapa", "walka"] and _scena == "wybor") or (nazwa == "menu" and _scena == "powrot")):
			_koniec("przejscie", 0.25 if nazwa != "wybor" else 0.04)
		var motyw := ""
		if nazwa == "menu" and _scena != "powrot":
			motyw = "menu_wejscie"
		elif nazwa in ["wybor", "boss", "zwyciestwo", "kleska", "powrot"]:
			motyw = nazwa
		if motyw != "":
			_graj(motyw, MUZYKA, 1.0, 0.0, 1.0, "przejscie", "tlo", 1.55 if motyw == "zwyciestwo" else 0.0)
	_scena = nazwa
	_pokoj = pokoj
	_skaza = skaza

func zwyciestwo(druzyna: Array) -> void:
	for j: Jednostka in druzyna:
		if j.zyje():
			_graj("%d_ulga" % j.id, FX, 1.0, _strona(j), 1.0, "wydech", "wynik")
			break
	scena("wygrana", _pokoj)

func ui(co: String) -> void:
	if co == "karta":
		if _czas - _ostatnia_karta < 0.065 and not _pauza:
			return
		_ostatnia_karta = _czas
		co = _wariant("karta", 3)
	elif co not in ["wybor_karty","odmowa","cofnij","otworz","zamknij","zmiana","skupienie"]:
		return
	_graj(co, FX, 1.0, 0.0, _los.randf_range(0.974, 1.021), "interfejs", "ui")

func _przedmiot(dane: Variant, klucze: Dictionary, rodzaj: String) -> void:
	var id := -1
	if dane is int or dane is float:
		id = int(dane)
	else:
		var wpis: Variant = dane.get("wpis", dane) if dane is Dictionary else dane
		var kod := str(wpis.get("id","")) if wpis is Dictionary else str(wpis)
		id = int(klucze.get(kod, -1))
	if id < 0 or id > 5:
		ui("zmiana")
		return
	_graj("%s_%d" % [rodzaj,id], FX, 1.0, 0.0, 1.0, "nagroda", "ui")

# Dźwięki przyjęcia i użycia przedmiotu mają osobne punkty wejścia.
# Ten sam identyfikator (np. żywa woda) może być rzeczą i augmentem.
func _kod(dane: Variant) -> String:
	if dane is Dictionary:
		var wpis: Dictionary = dane.get("wpis", dane)
		return str(wpis.get("id", ""))
	return str(dane)

func sprzet(dane: Variant) -> void:
	var id := "rzecz_" + _kod(dane)
	if BANK.ZASOBY.has(id):
		_graj(id, FX, 1.0, 0.0, 1.0, "nagroda", "ui")
	else:
		_przedmiot(dane, SPRZET, "sprzet")

func dar(dane: Variant) -> void:
	var id := "dar_szlaku_" + _kod(dane)
	if BANK.ZASOBY.has(id):
		_graj(id, FX, 1.0, 0.0, 1.0, "nagroda", "ui")
	else:
		_przedmiot(dane, DARY, "dar")

func _ma(j: Jednostka, id: String) -> bool:
	for dar_postaci: Efekt in j.augmenty:
		if dar_postaci.dane.get("id","") == id:
			return true
	return false

func _slad(j: Jednostka, id: String, wymaga := true) -> void:
	if wymaga and not _ma(j, id):
		return
	var klucz := "slad_" + id
	var znacznik := "%d:%s" % [j.get_instance_id(), klucz]
	if _stany.has(znacznik) or not BANK.ZASOBY.has(klucz):
		return
	_stany[znacznik] = true
	# Kilka darów może wrócić razem. Nie sumuj ich pełną siłą.
	var ile := 0
	for g in _glosy:
		if g.id.begins_with("slad_") and not g.gasnie:
			ile += 1
	_graj(klucz, FX, 0.94 / (1.0 + 0.58 * ile), _strona(j), 1.0, "", "pole")

func migawka(bitwa: Bitwa) -> Dictionary:
	var obraz := {}
	for j: Jednostka in bitwa.wszyscy():
		var rany: Variant = j.get("rany")
		obraz[j] = {
			"hp": j.hp, "oslona": j.oslona, "sk": j.sk,
			"rany": j.przyjete, "stany": j.stany.duplicate(),
			"obrazenia_ciagle": rany.keys() if rany is Dictionary else [], "leczenie": j.wyleczone,
			"seria": j.seria
		}
	return obraz

func _poza_czarem(przed: Dictionary, tura_postaci: Jednostka = null) -> void:
	_stany.clear()
	var ranni := 0
	for j: Jednostka in przed:
		var stan: Dictionary = przed[j]
		if float(stan.hp) <= 0.0:
			if j.zyje():
				_graj("odrodzenie", FX, 1.0, _strona(j), 1.0, "", "wynik")
			continue
		var pan := _strona(j)
		var ubytek := j.przyjete - float(stan.rany)
		if ubytek > 0.0:
			ranni += 1
			if j == tura_postaci:
				for klucz in stan.obrazenia_ciagle:
					if stan.stany.has(klucz):
						_graj("rana_" + str(klucz), FX, 0.83, pan, 1.0, "", "pole")
						break
			if not j.zyje():
				_graj("%d_smierc" % j.id, FX, 1.0 if ranni == 1 else 0.57, pan, 1.0, "", "wynik")
				continue
			# Na początku tury najpierw goi się ciało, dopiero potem wraca rana.
			var regeneracja := maxf(0.0, j.wyleczone - float(stan.leczenie)) if j == tura_postaci else 0.0
			if ubytek >= float(stan.hp) + regeneracja:
				_graj("odrodzenie", FX, 0.92, pan, 1.0, "", "pole")
				_slad(j, "zywa_woda")
			elif ranni <= 2:
				_graj(_wariant("%d_bol" % j.id, 3), FX, 0.67 if ranni == 1 else 0.41, pan, 1.0, "", "pole")
		if j.oslona < float(stan.oslona):
			_graj("oslona" if j.oslona > 0.0 else "rozpad", FX, 0.69, pan, 1.0, "tarcza", "pole")
		if tura_postaci != null:
			if j == tura_postaci and j.stany.has("impet") and not stan.stany.has("impet"):
				_slad(j, "skok_przez_ognisko")
			if j.sk > float(stan.sk) and j == tura_postaci:
				_graj("skupienie", FX, 0.36, pan, 1.0, "zwrot", "pole")
		else:
			for k in stan.stany:
				if not j.stany.has(k) and Katalog.stan(str(k)).get("negatywny", false):
					_graj("oczyszczenie", FX, 0.85, pan, 1.0, "oczyszczenie", "pole")
					break
		if j.hp > float(stan.hp) or (j.wyleczone > float(stan.leczenie) and j == tura_postaci):
			_graj("leczenie", FX, 0.55 if j == tura_postaci else 0.85, pan, 1.0, "uzdrowienie", "pole")
		_zmiany_stanow(j, stan, tura_postaci == null)
	_stany.clear()

func uzycie(wpis: Dictionary, przed: Dictionary, kto: Jednostka) -> void:
	var klucz := "uzycie_" + _kod(wpis)
	if BANK.ZASOBY.has(klucz):
		_graj(klucz, FX, 1.0, _strona(kto), 1.0, "uzycie", "pole")
	else:
		sprzet(wpis)
	# Skutek następuje po ruchu dłoni. Przechwytujemy obecny wynik bez ponownego
	# odczytu stanu gry za ułamek sekundy. Kolejny gest nie czeka na odtwarzacz.
	_odstep = 0.176 if wpis.get("typ", "") == "zuzywalny" else 0.136
	_poza_czarem(przed)
	_odstep = 0.0

func _przy_kontakcie(kto: Jednostka, cel: Jednostka, w: Dictionary, stan: String) -> void:
	if int(w.i) == 0 and w.kryt and _rytm.atak and _rytm.oceny[0] == "perfect":
		_slad(kto, "pierwsza_kropla")
	if float(w.get("rozprysk", 0.0)) > 0 and int(_przed[kto].seria) > 0:
		_slad(kto, "grad_po_gradzie")
	if float(w.obrazenia) > 0.0:
		if cel.slot >= 2:
			_slad(cel, "czolo_szyku")
		if cel.oslona > float(_przed[cel].oslona) and float(w.obrazenia) >= 0.1 * cel.stat("zycie"):
			_slad(cel, "kora_brzozy")
	if kto.hp >= kto.stat("zycie") and kto.oslona > float(_przed[kto].oslona) + float(w.oslona) and (stan == "odnowa" or (stan == "ssanie" and float(w.obrazenia) > 0.0)):
		_slad(kto, "nadmiar_ziela")
	if int(w.i) == 2 and _akcja.stany.has(Katalog.stan(stan).nazwa):
		if cel.stany.has(stan) and int(_akcja.get("stan_tury",0)) > 0:
			_slad(kto, "babie_lato")
		elif not cel.stany.has(stan):
			_slad(cel, "odczynianie_uroku")
	for j: Jednostka in _przed:
		var bylo: Dictionary = _przed[j]
		if j != cel and j.strona == cel.strona and cel.slot < 2 and (j.przyjete > float(bylo.rany) or j.oslona < float(bylo.oslona)):
			_slad(j, "opiekunka_pieca")
		if j.strona != kto.strona and float(bylo.hp) > 0.0 and not j.zyje():
			_slad(kto, "stypa")

func _strona(j: Jednostka) -> float:
	return (-1.0 if j.bohater() else 1.0) * (0.50 if j.slot < 2 else 0.31)

func tura(wpis: Dictionary, przed := {}) -> void:
	if wpis.is_empty():
		return
	var j: Jednostka = wpis.kto
	_poza_czarem(przed, j)
	if not j.zyje():
		return
	var pan := _strona(j)
	_graj("tura", FX, 0.86, pan, 1.0, "tura", "pole")
	if wpis.get("pominieta", false):
		if przed.is_empty() and j.stany.has("czujnosc"):
			_graj("stan_czujnosc", FX, 0.75, pan, 1.0, "", "pole")
		return
	if j.procent_zycia() < 0.30:
		_graj("%d_wysilek" % j.id, FX, 1.0, pan, 1.0, "wysilek", "pole")
	else:
		_graj("%d_krok" % j.id, FX, 0.65, pan, 1.0, "krok", "pole")

# Wejścia i animacja. Stan logiki odczytujemy po każdym zdarzeniu, także gdy
# gracz puści klawisz przed kolejną klatką widoku. Tylko logika wystawia oceny.
func start_akcji(akcja: Dictionary, rytm: Rytm, bitwa: Bitwa, tempo := 1.0, lokalny := true) -> void:
	if _rytm == rytm or rytm == null or akcja.is_empty():
		return
	anuluj_akcje()
	_akcja = akcja
	_rytm = rytm
	_bitwa = bitwa
	_lokalny = lokalny
	_tempo = clampf(tempo, 0.25, 2.0)
	_czar = str(akcja.czar.id)
	var j: Jednostka = akcja.kto
	var cel: Jednostka = akcja.cel
	for koncowka in ["_ruch","_lot","_1","_2","_3"]:
		_zasob(_czar + str(koncowka))
	for kod in akcja.get("wariant", {}).get("augmenty", []):
		_zasob("slad_" + str(kod))
	_zasob("echo_%02d" % _pokoj)
	_zasob("napiecie_%d" % j.id)
	_zasob("%d_glos" % cel.id)
	for nr in range(1,4):
		_zasob("%d_bol_%d" % [cel.id,nr])
	_przed = _obraz()
	_graj("%d_wdech" % j.id, FX, 1.0, _strona(j))
	_graj(_czar+"_ruch", FX, 1.0, _strona(j)*0.45, _tempo, "ruch")
	_klatka(0.0)

func wejscie(rytm: Rytm, t_ms: float) -> void:
	if not _pauza and _rytm != null and rytm == _rytm:
		_klatka(t_ms)

func po_limicie() -> void:
	# Widok domknął akcję za gracza. Brak ruchu palca.
	_wymuszone = true

func klatka(rytm: Rytm, t_ms: float, tempo := 1.0) -> void:
	if _pauza or _rytm == null or rytm != _rytm:
		return
	_tempo = clampf(tempo, 0.25, 2.0)
	_klatka(t_ms)

func _przytrzymaj(wcisnieta_spacja: bool) -> void:
	var aktor: int = _akcja.kto.id if _rytm.atak else _akcja.cel.id
	_graj(_wariant("palce_%d" % aktor, 2), DLON, 0.81)
	if not wcisnieta_spacja or _ocenione.has(2):
		_graj(_wariant("styk"), DLON, 0.78)
	var g := _graj("napiecie_%d" % aktor, DLON, 1.0, 0.0, 1.0, "napiecie")
	if g != null:
		g.poziom = 0.12
		g.przejdz(0.93, (0.32 if wcisnieta_spacja else 0.17) / _tempo)
		_poziom(g)

func _ocen(i: int, ocena: String) -> void:
	_koniec("luk", 0.008)
	_ciszej_do = _czas + 0.076
	var unik: bool = not _rytm.atak and _akcja.tryb == "unik"
	var dobry := ocena == "perfect" or ocena == "good"
	var sila := 1.0
	if _rytm.atak:
		if i == 3:
			sila = 0.61
		if i == 0 and ocena != "miss":
			_graj(_wariant("palce_%d" % int(_akcja.kto.id),2), DLON, 0.58)
	elif dobry:
		# Przy uniku dobry gest nie dostaje ciężaru uderzenia.
		if unik:
			_graj(_wariant("uskok",3), DLON, 1.0 if ocena == "perfect" else 0.71)
		sila = 0.0 if unik else 0.41
	if sila > 0.0:
		_graj(_wariant(ocena), DLON, sila, 0.0, maxf(1.0, _tempo * 0.75))
	if ocena == "perfect" and _skaza < 2 and not unik:
		_graj("echo_%02d" % _pokoj, DLON, 0.89 if _rytm.atak else 0.46,
				0.0, maxf(1.0,_tempo), "echo")

func _dlon(t: float) -> void:
	var r := _rytm
	if r.atak:
		var trzyma := r.trzyma(t) and r.auto != "miss"
		var chwyt := r.wcisniety() and r.auto != "miss"
		if trzyma and not _trzyma:
			_przytrzymaj(false)
		if _trzyma and not trzyma:
			_koniec("napiecie", 0.019)
		if chwyt and not _chwyt:
			_przytrzymaj(true)
		_trzyma = trzyma
		_chwyt = chwyt
		var pozostalo: float = (r.czasy[3] - t) / 1000.0
		if chwyt and not _zacisk and pozostalo <= 0.53:
			_zacisk = true
			if pozostalo > 0.09:
				_graj("zacisk", DLON, 0.90, 0.0, _tempo, "zacisk", "akcja", 0.007, maxf(0.0,0.53-pozostalo))
		if r.czeka_na_puszczenie(t) and chwyt and _tory.has("napiecie"):
			var n: Glos = _tory.napiecie
			if n.cel > 0.28:
				n.przejdz(0.27, 0.32)
		if r.puszczono() and not _puscil:
			_puscil = true
			_koniec("zacisk", 0.008)
			_koniec("napiecie", 0.008)
			if not _wymuszone and r.auto != "miss":
				_graj(_wariant("pusc"), DLON, 0.94)
	for i in range(r.oceny.size()):
		if r.oceny[i] == null or _ocenione.has(i):
			continue
		_ocenione[i] = true
		_ocen(i, str(r.oceny[i]))
	var nr := r.aktywny(t)
	if nr < 0 or _zapowiedziane.has(nr) or r.oceny[nr] != null or (nr == 1 and _trzyma):
		return
	_zapowiedziane[nr] = true
	var ile := (r.czasy[nr] - t) / 1000.0
	if ile > 0.075:
		var okno := (r.czasy[nr] - float(r.kroki[nr]["from"])) / 1000.0
		var predkosc := clampf(0.466 * _tempo / okno, 0.25, 4.0)
		_graj(_wariant("luk"), DLON, 0.95, 0.0, predkosc, "luk", "akcja", 0.004,
				maxf(0.0, 0.466 - ile * predkosc / _tempo))

func _klatka(ms: float) -> void:
	if _wyciszenie:
		return
	_ms = maxf(_ms, ms)
	var f := _rytm.klatka(_ms)
	var t := _rytm.t_czaru
	var start := float(t[3])
	if _lokalny:
		_dlon(_ms)
	if f >= float(t[1]) and _ostatnia_klatka < float(t[1]):
		_graj("%d_krok" % int(_akcja.kto.id), FX, 0.47, _strona(_akcja.kto), 1.0)
	if _rytm.czeka_na_puszczenie(_ms):
		_koniec("ruch", 0.016)
	if f >= start and not _odlecial:
		_odlecial = true
		_koniec("ruch", 0.009)
		var sila := _rytm.moc if _rytm.atak else 1.0
		var pan := _strona(_akcja.kto)
		_graj(_wariant("wyrzut"), FX, 0.63+0.29*sila, pan)
		if _lokalny and _rytm.atak and _rytm.ile_perfect() == 4:
			_graj(_wariant("pelny"), FX, 0.92)
		for kod in _akcja.get("wariant", {}).get("augmenty", []):
			_slad(_akcja.kto, str(kod), false)
		if _rytm.atak:
			if _akcja.kto.slot < 2:
				_slad(_akcja.kto, "czolo_szyku")
			if _bitwa != null and not _bitwa.sasiedzi(_akcja.kto).is_empty():
				_slad(_akcja.kto, "ramie_w_ramie")
		if f < float(t[4]):
			_graj(_czar+"_lot", FX, 0.63+0.37*sila, 0.0, _tempo, "lot", "akcja", 0.0, (f-start)/48.0)
	if f >= float(t[4]):
		_koniec("lot", 0.009)
	# Po zgubieniu klatek dopasuj ruch i lot. W takim samym tempie nie ruszaj bufora.
	var tor := "lot" if _odlecial else "ruch"
	if _tory.has(tor):
		var g: Glos = _tory[tor]
		g.player.pitch_scale = _tempo
		var poz := (f - (start if _odlecial else 0.0)) / 48.0
		if f - _ostatnia_klatka > 4.0 and absf(poz - g.player.get_playback_position()) > 0.09:
			g.player.seek(poz)
	_ostatnia_klatka = f


# Rzeczywiste skutki. Przyjęte obrażenia są sumowane przez Bitwa.zran również
# u sąsiadów i rzucającego. To uwzględnia rozprysk, odbicie oraz reakcję cierni.
func _obraz() -> Dictionary:
	return migawka(_bitwa)

func _stan(j: Jednostka, id: String) -> void:
	var klucz := "%d:%s" % [j.get_instance_id(), id]
	if _stany.has(klucz) or not j.zyje():
		return
	_stany[klucz] = true
	if id == "cisza":
		_koniec("gardlo", 0.008)
	_graj("stan_"+id, FX, 0.86, _strona(j))

func _zmiany_stanow(j: Jednostka, bylo: Dictionary, skupienie := true) -> void:
	for id in j.stany:
		if int(j.stany[id]) > int(bylo.stany.get(id, 0)):
			_stan(j, str(id))
	if skupienie and j.sk > float(bylo.sk):
		_graj("skupienie", FX, 0.69, _strona(j), 1.0, "zwrot")
	if j.oslona > float(bylo.oslona):
		_graj("oslona", FX, 0.56, _strona(j), 1.0, "przyrost")

func _reakcja(j: Jednostka, bylo: Dictionary, nr: int, stan: String) -> void:
	if float(bylo.hp) <= 0.0:
		return
	var pan := _strona(j)
	var cel: bool = j == _akcja.cel
	var waga := 1.0 if cel else 0.64
	var rany := j.przyjete - float(bylo.rany)
	if not j.zyje():
		if cel:
			_koniec("gardlo", 0.012)
		_graj("%d_smierc" % j.id, FX, 1.0 if cel or j == _akcja.kto else 0.68, pan, 1.0, "", "wynik")
		return
	_zmiany_stanow(j, bylo)
	if rany <= 0.0:
		return
	if rany >= float(bylo.hp):
		# Wartość zero zarejestrowano po drodze, a aktor pozostał żywy.
		_graj("odrodzenie", FX, waga, pan)
		_slad(j, "zywa_woda")
		return
	if cel and stan == "cisza":
		if nr == 1 and not j.stany.has("cisza"):
			_graj("%d_glos" % j.id, FX, 0.86, pan, maxf(0.65, _tempo), "gardlo")
			return
		if nr == 2 and (_tory.has("gardlo") or j.stany.has("cisza")):
			return
	_graj(_wariant("%d_bol" % j.id, 3), FX, waga, pan, _los.randf_range(0.968,1.034))

func kontakt(akcja: Dictionary, wynik: Dictionary) -> void:
	if _rytm == null or _wyciszenie or wynik.is_empty() or not is_same(akcja, _akcja):
		return
	var i := int(wynik.i)
	if i < 0 or i > 2 or _kontakty.has(i):
		return
	_kontakty[i] = true
	var kto: Jednostka = akcja.kto
	var cel: Jednostka = akcja.cel
	if float(_przed[cel].hp) <= 0.0 or float(_przed[kto].hp) <= 0.0:
		return
	var pan := _strona(cel)
	var st: String = str(akcja.get("stan", akcja.czar.stan))
	var unik: bool = wynik.uwaga == "Unik"
	var blok: bool = wynik.uwaga == "Obrona"
	var czesciowy: bool = not blok and not unik and akcja.tryb == "obrona"
	var rana := float(wynik.obrazenia) > 0.0
	var utrata := float(wynik.utrata) > 0.0
	var szybciej := maxf(1.0, _tempo*0.8)
	var skala := [0.87, 0.94, 1.0]
	var akcent := float(skala[i])
	if unik:
		_graj("unik_%d" % (i+1), FX, akcent, pan*0.5, szybciej)
	elif blok:
		_graj("blok_%d" % (i+1), FX, akcent, pan, szybciej)
		_graj(_wariant("palce_%d" % cel.id,2), FX, 0.71, pan)
	else:
		if czesciowy:
			_graj("blok_%d" % (i+1), FX, 0.54, pan, szybciej)
		if rana or utrata:
			_graj("%s_%d" % [_czar, i+1], FX, akcent if rana else 0.58, pan, szybciej)
		if rana:
			_graj("cios_%d" % (i+1), FX, 0.52 if czesciowy else 0.66, pan, szybciej)
	if utrata:
		_graj("rozpad" if cel.oslona <= 0.0 else "oslona", FX, 0.91, pan, szybciej)
	if wynik.kryt and (rana or utrata):
		_graj("krytyk", FX, 0.92, pan)
	if float(wynik.kontra) > 0.0:
		_graj("kontra", FX, 0.92, _strona(kto))
	if float(wynik.leczenie) > 0.0:
		var leczony := cel if not akcja.atak and akcja.obrona.has("perfect_leczy") and blok else kto
		_graj("leczenie", FX, 0.84, _strona(leczony))
	if st in ["odnowa","ssanie"] or (st in ["mur","odbicie"] and not kto.stany.has("cisza")):
		if (st == "ssanie" and float(wynik.leczenie) > 0.0 and rana) or (st != "ssanie" and float(wynik.oslona) > 0.0):
			_stan(kto, st)
	if i == 2 and akcja.stany.has("Odparto stan"):
		_graj("oparcie", FX, 0.78, pan)
	if i == 2 and cel.stany.has(st) and akcja.stany.has(Katalog.stan(st).nazwa):
		_stan(cel, st)
	_przy_kontakcie(kto, cel, wynik, st)
	for j: Jednostka in _przed:
		_reakcja(j, _przed[j], i, st)
	_przed = _obraz()
	if not cel.zyje() or not kto.zyje():
		_wyciszenie = true
		for tor in ["ruch","lot","luk","zacisk","napiecie","gardlo"]:
			_koniec(str(tor), 0.024)
	elif _lokalny and i == 2 and not _rytm.atak and _rytm.ile_perfect() == 3:
		if akcja.tryb == "unik":
			_graj("%d_ulga" % cel.id, FX, 0.92, pan)
		else:
			_graj("odprezenie", FX, 0.86, pan)
		_koniec("luk", 0.01)

func koniec_akcji(akcja: Dictionary) -> void:
	if _rytm == null or not is_same(akcja, _akcja):
		return
	var kto: Jednostka = akcja.kto
	var cel: Jednostka = akcja.cel
	if _rytm.atak:
		if _rytm.oceny[1] == "perfect" and kto.oslona > float(_przed[kto].oslona):
			_slad(kto, "dlugi_oddech")
		if _rytm.ile_perfect() == 4 and kto.odnowienia.get(akcja.nr, 0) == 0:
			_slad(kto, "kolowrotek")
	elif _rytm.ile_perfect() == 3 and kto.przyjete > float(_przed[kto].rany):
		_slad(cel, "woda_pamieta_twarz")
	var wybrzmialo_leczenie := false
	for j: Jednostka in _przed:
		if float(_przed[j].hp) <= 0.0:
			if j.zyje():
				_graj("odrodzenie", FX, 1.0, _strona(j), 1.0, "", "wynik")
			continue
		if not wybrzmialo_leczenie and j.hp > float(_przed[j].hp) and j.przyjete <= float(_przed[j].rany):
			_graj("leczenie", FX, 0.75, _strona(j), 1.0, "uzdrowienie", "wynik")
			wybrzmialo_leczenie = true
		if j.przyjete > float(_przed[j].rany):
			_reakcja(j, _przed[j], 3, "")
		elif j.zyje():
			_zmiany_stanow(j, _przed[j])
	if _rytm.atak and _rytm.oceny[3] == "perfect" and not akcja.stany.has("Zwrot skupienia") and _akcja.kto.sk > float(_przed[_akcja.kto].sk):
		for dar_postaci: Efekt in _akcja.kto.augmenty:
			if str(dar_postaci.dane.get("id","")) == "ksiezycowa_nic":
				_graj("wezel", FX, 0.76, _strona(_akcja.kto))
				break
	# Pozwól urwanym głosom wybrzmieć do końca, usuń wszystkie warstwy podtrzymania.
	for tor in ["ruch","lot","luk","zacisk","napiecie"]:
		_koniec(str(tor), 0.024)
	for g in _glosy:
		if g.zakres == "akcja":
			g.zakres = "ogon"
	_wyczysc_akcje()

func _wyczysc_akcje() -> void:
	_rytm = null
	_bitwa = null
	_akcja = {}
	_przed = {}
	_ocenione.clear()
	_zapowiedziane.clear()
	_kontakty.clear()
	_stany.clear()
	_chwyt = false
	_trzyma = false
	_puscil = false
	_zacisk = false
	_odlecial = false
	_wyciszenie = false
	_wymuszone = false
	_ms = 0.0
	_ostatnia_klatka = 0.0

func anuluj_akcje() -> void:
	_wycisz_zakres("akcja", 0.018)
	_wycisz_zakres("ogon", 0.061)
	_ciszej_do = 0.0
	_wyczysc_akcje()

