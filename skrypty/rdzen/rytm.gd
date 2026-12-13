class_name Rytm
extends RefCounted
## Sekwencja QTE jednego czaru. Przeniesiona 1:1 z bitwa/rytm.js, który
## Kacper sprawdzał w opublikowanej arenie. Czas w ms od startu czaru.
##
## Atak: 4 gesty — stuknięcie, przytrzymanie do wypełnienia, chwyt Spacji,
## puszczenie Spacji. Obrona: 3 stuknięcia w chwilach kontaktów.

const KLATKA_MS := 1000.0 / 48.0
const WARTOSC := {"perfect": 1.0, "good": 0.95, "bad": 0.9, "miss": 0.85}

var atak: bool
var czasy: Array[float] = []
var kroki: Array = []      ## {at, from, key, kind, end}
var klawisze: Array[String] = []
var oceny: Array = []      ## null | "perfect" | "good" | "bad" | "miss"
var wiersze: Array = []    ## {i, key, kind, grade, offset, reason}
var nowe: Array = []
var moc := 1.0
var trzymaj_do := 0.0
var auto := "manual"
var okno_perfect := 80.0
var okno_good := 200.0
var opanowanie := 0.0
var t_czaru: Array

var _wcisniety := false
var _trzyma := false
var _puszczenie := -1.0
var _ocena_trzymania := ""
var _chwila_trzymania := 0.0
var _uplynelo := 0.0

static func klucz(k: String) -> String:
	match k.to_lower():
		"spacja": return "Space"
		"shift": return "Shift"
	return k.to_upper()

static func etykieta(k: String) -> String:
	return "Spacja" if k == "Space" else k

## t: 7 klatek czaru. keys: klawisze ataku albo obrony.
## okna: {perfect, good} w ms; lustro: zamiana A/D przy uniku.
func _init(t: Array, keys: Array, czy_atak: bool, okna := {}, tryb_auto := "manual", lustro := false, opan := 0.0) -> void:
	atak = czy_atak
	auto = tryb_auto
	t_czaru = t
	opanowanie = opan
	okno_perfect = float(okna.get("perfect", 80.0 if atak else 28.0))
	okno_good = float(okna.get("good", 200.0 if atak else 78.0))
	var zakres: Array = t.slice(0, 4) if atak else t.slice(4, 7)
	for f in zakres:
		czasy.append(float(f) * KLATKA_MS)
	if atak:
		trzymaj_do = czasy[2] - minf(325.0, (czasy[2] - czasy[1]) * 0.54)
	for k in keys:
		var kk := String(k).to_lower()
		if lustro:
			kk = {"a": "d", "d": "a"}.get(kk, kk)
		klawisze.append(klucz(kk))
	for i in range(czasy.size()):
		var at := czasy[i]
		var start := czasy[i - 1] + (122.0 if atak else 36.0) if i > 0 else 0.0
		var od := maxf(start, at - (500.0 if atak else 300.0))
		if atak and i == 2:
			od = maxf(od, trzymaj_do)
		var rodzaj := "press"
		if atak and i > 0:
			rodzaj = "release" if i == 3 else "hold"
		kroki.append({"at": at, "from": od, "key": klawisze[i], "kind": rodzaj, "end": at + (110.0 if atak else 32.0)})
		oceny.append(null)
		wiersze.append(null)

func jakosc(przesuniecie: float) -> String:
	var a := absf(przesuniecie)
	if a <= okno_perfect:
		return "perfect"
	if a <= okno_good:
		return "good"
	return "bad"

func _ocen(i: int, nazwa: String, t: float, powod := "") -> void:
	if oceny[i] != null:
		return
	oceny[i] = nazwa
	var w: float = WARTOSC[nazwa]
	moc *= 1.0 - (1.0 - w) * (1.0 - opanowanie / 100.0)
	wiersze[i] = {"i": i, "key": klawisze[i], "kind": kroki[i].kind, "grade": nazwa,
		"offset": roundi(t - czasy[i]), "reason": powod}
	nowe.append(wiersze[i])

func postep(t: float) -> void:
	_uplynelo = maxf(_uplynelo, t)
	for i in range(kroki.size()):
		if oceny[i] != null:
			continue
		var s: Dictionary = kroki[i]
		if auto != "manual":
			if _uplynelo >= s.at:
				_ocen(i, auto, s.at, "late" if auto == "miss" else "")
				if atak and i == 2:
					_wcisniety = true
				if atak and i == 3:
					_wcisniety = false
					_puszczenie = s.at
			continue
		if i == 1 and _trzyma:
			if _uplynelo >= trzymaj_do:
				_ocen(1, _ocena_trzymania, _chwila_trzymania)
				_trzyma = false
			continue
		if _uplynelo >= s.end:
			_ocen(i, "miss", s.end, "late")

## k: znormalizowany klawisz ("S", "Space"…), wcisniecie: true/false.
func wejscie(k: String, wcisniecie: bool, t: float) -> void:
	if auto != "manual" or _puszczenie >= 0.0:
		return
	postep(t)
	if not wcisniecie:
		if atak and k == klawisze[3] and _wcisniety:
			_wcisniety = false
			_puszczenie = maxf(t, czasy[3])
			if t < kroki[3].from:
				_ocen(3, "miss", t, "early")
			else:
				_ocen(3, jakosc(t - czasy[3]), t)
		elif _trzyma and k == klawisze[1]:
			_trzyma = false
			_ocen(1, "miss", t, "early")
		return
	if atak and k == klawisze[2] and t >= kroki[2].from:
		if not _wcisniety:
			_ocen(2, jakosc(t - czasy[2]), t)
		_wcisniety = true
		return
	var idx := -1
	for j in range(kroki.size()):
		if oceny[j] == null and t >= kroki[j].from and t < kroki[j].end:
			idx = j
			break
	if idx < 0 or _trzyma:
		return
	if k != klawisze[idx]:
		_ocen(idx, "miss", t, "key")
		return
	if atak and idx == 1:
		_trzyma = true
		_ocena_trzymania = jakosc(t - czasy[idx])
		_chwila_trzymania = t
	elif not atak or idx == 0:
		_ocen(idx, jakosc(t - czasy[idx]), t)

## Klatka animacji dla czasu t. W ataku animacja czeka na puszczenie Spacji.
func klatka(t: float) -> float:
	if not atak:
		return t / KLATKA_MS
	if _puszczenie >= 0.0 and t >= _puszczenie:
		return float(t_czaru[3]) + (t - _puszczenie) / KLATKA_MS
	return minf(t / KLATKA_MS, float(t_czaru[3]) - 0.01)

## Gdy gracz nie puści Spacji długo po terminie, czar rusza dalej z oceną Miss.
func wymus_puszczenie(t: float) -> void:
	if not atak or _puszczenie >= 0.0:
		return
	for i in range(kroki.size()):
		if oceny[i] == null:
			_ocen(i, "miss", t, "late")
	_wcisniety = false
	_puszczenie = t

## Czy ocena kroku i jest już ostateczna w chwili t.
func rozstrzygniety(i: int, t: float) -> bool:
	return oceny[i] != null or t >= czasy[i] + okno_good + 40.0

func czeka_na_puszczenie(t: float) -> bool:
	return atak and _puszczenie < 0.0 and t >= czasy[3]

func puszczono() -> bool:
	return _puszczenie >= 0.0

func trzyma(t: float) -> bool:
	return _trzyma or (atak and auto != "manual" and t >= czasy[1] and t < trzymaj_do)

func wcisniety() -> bool:
	return _wcisniety

## Indeks aktywnego kroku (do podświetlenia), -1 gdy brak.
func aktywny(t: float) -> int:
	if czeka_na_puszczenie(t):
		return 3
	for i in range(kroki.size()):
		if oceny[i] == null and t >= kroki[i].from:
			return i
	return -1

func zabierz_nowe() -> Array:
	var n := nowe.duplicate()
	nowe.clear()
	return n

func ile_perfect() -> int:
	var n := 0
	for o in oceny:
		if o == "perfect":
			n += 1
	return n
