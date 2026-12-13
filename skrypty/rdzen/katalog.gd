class_name Katalog
extends RefCounted
## Wszystkie dane gry w jednym miejscu. Czyta dane/*.json oraz czasy
## i klawisze czarów z teatr/dane/czary.json (oś 0–288 przy 48 kl./s).

static var postacie: Array = []
static var czary: Dictionary = {}
static var obrony: Dictionary = {}
static var stany: Dictionary = {}
static var przedmioty: Dictionary = {}
static var augmenty: Dictionary = {}
static var _gotowe := false
## Skutki własnego czaru mają opis, ale nie są stanami do nadania w F2.
const WLASNE := {
	"ssanie": {"nazwa":"Wyssanie", "opis":"Odzyskujesz 55% odebranego zdrowia oraz premię do leczenia."},
	"odnowa": {"nazwa":"Odnowa", "opis":"Każdy kontakt przywraca część zdrowia i dokłada osłonę."},
	"odbicie": {"nazwa":"Odbicie", "opis":"Osłona oddaje napastnikowi połowę pochłoniętych obrażeń."},
	"mur": {"nazwa":"Mur", "opis":"Po rzuceniu osłony kolejny czar jest o 20% silniejszy."},
}

static func _json(sciezka: String) -> Variant:
	if not FileAccess.file_exists(sciezka):
		return null
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(sciezka))
	if v == null:
		push_error("Błędny JSON: " + sciezka)
	return v

static func wczytaj(od_nowa := false) -> void:
	if _gotowe and not od_nowa:
		return
	_gotowe = true
	postacie = _json("res://dane/postacie.json")
	stany = _json("res://dane/stany.json")
	var teatr := {}
	var tory: Dictionary = _json("res://teatr/dane/tory.json")
	for wpis in _json("res://teatr/dane/czary.json"):
		teatr[wpis.id] = wpis
	czary.clear()
	for wpis in _json("res://dane/czary.json"):
		var t: Dictionary = teatr.get(wpis.id, {})
		var czar: Dictionary = wpis.duplicate(true)
		czar.t = tory[wpis.id].t if tory.has(wpis.id) else t.get("t", [41, 77, 103, 138, 171, 189, 207])
		czar.klawisze = t.get("klawisze", ["s", "w", "spacja", "spacja"])
		czar.klawisze_obrony = t.get("obrona", ["a", "d", "w"])
		czar.gest = t.get("gest", "")
		czar.reakcja = t.get("reakcja", "")
		czar.numer = (int(czar.kto) - 1) * 5 + int(czar.nr) - 1
		czary[czar.id] = czar
	obrony.clear()
	for wpis in _json("res://dane/obrona.json"):
		obrony[wpis.id] = wpis
	przedmioty.clear()
	var p: Variant = _json("res://dane/przedmioty.json")
	if p is Array:
		for wpis in p:
			przedmioty[wpis.id] = wpis
	augmenty.clear()
	var a: Variant = _json("res://dane/augmenty.json")
	if a is Array:
		for wpis in a:
			augmenty[wpis.id] = wpis

static func postac(id: int) -> Dictionary:
	wczytaj()
	return postacie[id - 1]

static func czary_postaci(kto: int) -> Array:
	wczytaj()
	var lista := []
	for nr in range(1, 6):
		var klucz: String = postac(kto).klucz + "_" + str(nr)
		lista.append(czary[klucz])
	return lista

static func obrona_postaci(kto: int) -> Dictionary:
	wczytaj()
	return obrony.get("obrona_%d" % kto, {})

static func stan(klucz: String) -> Dictionary:
	wczytaj()
	return stany.get(klucz, WLASNE.get(klucz, {"nazwa": klucz, "negatywny": false, "opis": ""}))

## Tworzy obiekt zachowania dla wpisu przedmiotu lub augmentu.
static func utworz_efekt(wpis: Dictionary, zrodlo: String) -> Efekt:
	var e: Efekt
	var sciezka: String = wpis.get("skrypt", "")
	if sciezka != "" and ResourceLoader.exists(sciezka):
		e = load(sciezka).new()
	else:
		e = Efekt.new()
	e.dane = wpis
	e.zrodlo = zrodlo
	return e
