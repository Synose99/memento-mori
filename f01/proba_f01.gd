extends RefCounted
## Kodek pojedynku z bitwa/proba.js. Nie dotyka Bitwy, Jednostek ani RNG.
## Wynik opisuje tylko dwie osoby w szyku. Decyzja o zastosowaniu należy do panelu F01.

const REJESTR := preload("res://skrypty/rdzen/staty.gd")
const PREFIKS := "#proba1="
const CYFRY := "0123456789abcdefghijklmnopqrstuvwxyz"
const TRYBY := ["manual", "perfect", "good", "bad", "miss"]
const TEMPA := [0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 2.0]
const TRUDNOSCI := [0.65, 1.0, 1.12, 1.5, 2.0]
const FLAGI := ["immortal", "undying", "free", "loop", "trace"]
const STRONY := ["bohater", "potwor"]

# 16 pól nagłówka i po 13 pól na osobę. Kolejność należy do protokołu JS.
const MIN_N := [1, 1, 5, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
const MAX_N := [10, 4, 8, 1, 5, 5, 4, 6, 4, 1, 1, 1, 1, 1, 6, 63]
const MIN_J := [1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0]
const MAX_J := [5000, 250, 200, 100, 100, 85, 150, 100, 150, 5000, 5000, 9, 9]
const POLA := ["zycie", "moc", "pancerz", "kryt", "unik", "obrona", "leczenie",
	"opor", "obrazenia", "hp", "oslona", "sk", "odnowa_skupienia"]
const BIEZACE := ["hp", "oslona", "sk"]
const LICZBA_POL := 42


static func _zgodne(dane: Array[int]) -> bool:
	if dane.size() != LICZBA_POL:
		return false
	for i: int in MIN_N.size():
		if dane[i] < MIN_N[i] or dane[i] > MAX_N[i]:
			return false
	if dane[5] != 0 and dane[5] != dane[4]:
		return false
	for start: int in [16, 29]:
		for i: int in POLA.size():
			if dane[start + i] < MIN_J[i] or dane[start + i] > MAX_J[i]:
				return false
		if dane[start + 9] > dane[start]: # aktualne HP > maksymalne HP
			return false
	return true


static func _osoba(dane: Array[int], start: int, id: int, uwagi: Array[String]) -> Dictionary:
	var staty: Dictionary = {"skupienie": 9}
	var ograniczone: Dictionary = {}
	var osoba: Dictionary = {"id": id, "staty": staty, "ograniczone_js": ograniczone}
	for i: int in POLA.size():
		var klucz: String = POLA[i]
		var wartosc: int = dane[start + i]
		if klucz in BIEZACE:
			osoba[klucz] = wartosc
			continue
		var limit: int = int(REJESTR.ogranicz(klucz, wartosc))
		staty[klucz] = limit
		if limit != wartosc:
			ograniczone[klucz] = wartosc
			uwagi.append("ID %d · %s %d → %d (limit Staty)." % [
				id, REJESTR.nazwa(klucz), wartosc, limit])
	return osoba


## Wyłącznie fragment od znaku #. Błąd daje pusty słownik bez częściowej konfiguracji.
static func dekoduj(fragment: String) -> Dictionary:
	if fragment.length() > 250 or not fragment.begins_with(PREFIKS):
		return {}
	var pola: PackedStringArray = fragment.substr(PREFIKS.length()).split(".", true)
	if pola.size() != LICZBA_POL:
		return {}
	var dane: Array[int] = []
	for pole: String in pola:
		if pole.is_empty() or pole.length() > 3:
			return {}
		var n: int = 0
		for znak: String in pole:
			var cyfra: int = CYFRY.find(znak)
			if cyfra < 0:
				return {}
			n = n * 36 + cyfra
		dane.append(n)
	if not _zgodne(dane):
		return {}

	var flagi: Dictionary = {}
	for i: int in FLAGI.size():
		flagi[FLAGI[i]] = dane[9 + i] == 1
	var uwagi: Array[String] = []
	if dane[14] != 0 or dane[15] != 0:
		uwagi.append("Sprzęt i dar z areny pozostają w linku. Nie zmieniono wyposażenia 4 na 4.")
	var bohater: Dictionary = _osoba(dane, 16, dane[1], uwagi)
	var potwor: Dictionary = _osoba(dane, 29, dane[2], uwagi)
	return {
		"lokacja": dane[0], "bohater": bohater, "potwor": potwor,
		"tura": STRONY[dane[3]], "zamiar": dane[4], "wymuszenie": dane[5],
		"tryb": TRYBY[dane[6]], "tempo": TEMPA[dane[7]], "trudnosc": TRUDNOSCI[dane[8]],
		"flagi": flagi, "dar_js": dane[14] - 1, "maska_sprzetu_js": dane[15], "uwagi": uwagi,
	}


# Godot przechowuje statystyki jako float. Nie zaokrąglamy części ułamkowej.
static func _liczba(v: Variant) -> int:
	if (v is int or v is float) and v >= -1 and v <= 5000 and v == int(v):
		return int(v)
	return -2 # poza każdym zakresem, także po przesunięciu numeru daru o 1


static func _dopisz(dane: Array[int], osoba: Dictionary) -> bool:
	if not osoba.get("staty") is Dictionary or not osoba.get("ograniczone_js", {}) is Dictionary:
		return false
	var staty: Dictionary = osoba["staty"]
	var ograniczone: Dictionary = osoba.get("ograniczone_js", {})
	if _liczba(staty.get("skupienie")) != 9 or staty.size() != 11:
		return false
	for k: Variant in ograniczone:
		if k not in ["unik", "opor"]:
			return false
	for klucz: String in POLA:
		if klucz in BIEZACE:
			dane.append(_liczba(osoba.get(klucz)))
			continue
		var n: int = _liczba(staty.get(klucz))
		if n < 0 or REJESTR.ogranicz(klucz, n) != n:
			return false
		# Zachowaj źródłowy wynik ponad limitem tylko przy niezmienionej statystyce.
		if ograniczone.has(klucz):
			var przed: int = _liczba(ograniczone[klucz])
			var po: int = int(REJESTR.ogranicz(klucz, przed))
			if przed <= po or przed > 100:
				return false
			if n == po:
				n = przed
		dane.append(n)
	return true


## Koduje wyłącznie pola reprezentowalne w #proba1. Błąd daje pusty tekst.
static func koduj(preset: Dictionary) -> String:
	for klucz: String in ["bohater", "potwor", "flagi"]:
		if not preset.get(klucz) is Dictionary:
			return ""
	var bohater: Dictionary = preset["bohater"]
	var potwor: Dictionary = preset["potwor"]
	var flagi: Dictionary = preset["flagi"]
	var dane: Array[int] = [
		_liczba(preset.get("lokacja")), _liczba(bohater.get("id")), _liczba(potwor.get("id")),
		STRONY.find(preset.get("tura")), _liczba(preset.get("zamiar")), _liczba(preset.get("wymuszenie")),
		TRYBY.find(preset.get("tryb")), TEMPA.find(preset.get("tempo")), TRUDNOSCI.find(preset.get("trudnosc")),
	]
	for klucz: String in FLAGI:
		if not flagi.get(klucz) is bool:
			return ""
		dane.append(int(flagi[klucz]))
	dane.append(_liczba(preset.get("dar_js")) + 1)
	dane.append(_liczba(preset.get("maska_sprzetu_js")))
	if not _dopisz(dane, bohater) or not _dopisz(dane, potwor) or not _zgodne(dane):
		return ""
	var pola: PackedStringArray = []
	for n: int in dane:
		pola.append(String.num_int64(n, 36))
	return PREFIKS + ".".join(pola)
