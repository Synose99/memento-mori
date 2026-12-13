class_name Wyprawa
extends RefCounted
## Jedna wyprawa Szlakiem popiołu: 10 pokoi, złoto, sklep i augmenty.

const POKOJE := 10
const STRAZNICY := {5: 6, 10: 8}
const AUGMENT_PO := [1, 3, 5, 7, 9]   ## wybór augmentu po wygranej w tych pokojach
const NAZWY_POKOI := ["Skraj podmokłego boru",
	"Brzezina przysiąg",
	"Brama dawnej osady",
	"Pogorzelisko",
	"Pod osmaloną kładką",
	"Granica ognia",
	"Pusta chata",
	"Rozdarty kurhan",
	"Krawędź otchłani",
	"Czarne słońce"]

var druzyna: Array[Jednostka] = []
var pokoj := 1
var zloto := 150
var rng := RandomNumberGenerator.new()
var bitwa: Bitwa
var historia: Array = []
var wybrane_augmenty: Array = []

func _init(ziarno := 0) -> void:
	Katalog.wczytaj()
	if ziarno != 0:
		rng.seed = ziarno
	else:
		rng.randomize()
	for id in [1, 2, 3, 4]:
		druzyna.append(Jednostka.new(id))

func nazwa_pokoju() -> String:
	return NAZWY_POKOI[pokoj - 1]

func skala_wrogow() -> float:
	return 1.0 + 0.13 * (pokoj - 1)

func nowa_walka() -> Bitwa:
	for j in druzyna:
		j.stany.clear()
		j.rany.clear()
		j.oslona = 0
		j.odbicie = 0
		j.odnowienia.clear()
		j.seria = 0
		j.sk = j.stat("skupienie")
		for p in j.przedmioty:
			p.odnowienie = 0
	var wrogowie: Array = []
	for id in [5, 6, 7, 8]:
		var p := Jednostka.new(id, skala_wrogow())
		if STRAZNICY.get(pokoj) == id:
			p.straznik = true
			p.baza.zycie = roundf(p.baza.zycie * 1.35)
			p.hp = p.stat("zycie")
		p.baza.pancerz += 2 * (pokoj - 1)
		p.baza.hart += 2 * (pokoj - 1)
		p.baza.szybkosc += 0.5 * (pokoj - 1)
		wrogowie.append(p)
	bitwa = Bitwa.new(druzyna, wrogowie, rng.randi())
	bitwa.trudnosc = 1.0 + 0.04 * (pokoj - 1)
	return bitwa

func zloto_za_walke() -> int:
	var szczescie := 0.0
	for j in druzyna:
		szczescie += j.stat("szczescie")
	szczescie /= maxf(druzyna.size(), 1)
	return roundi((110 + 22 * pokoj) * (1.0 + szczescie / 100.0))

## Po wygranej: złoto, odpoczynek i przejście dalej. Zwraca złoto.
func po_wygranej() -> int:
	var z := zloto_za_walke() + (bitwa.lup if bitwa != null else 0)
	zloto += z
	for j in druzyna:
		if not j.zyje():
			j.hp = roundf(j.stat("zycie") * 0.25)
		else:
			j.hp = minf(j.stat("zycie"), j.hp + j.stat("zycie") * 0.30)
	historia.append({"pokoj": pokoj, "zloto": z})
	return z

func czas_na_augment() -> bool:
	return pokoj in AUGMENT_PO and not Katalog.augmenty.is_empty()

func nastepny_pokoj() -> bool:
	if pokoj >= POKOJE:
		return false
	pokoj += 1
	return true

## Właściciel trzyma efekty, a efekty właściciela. Przy definitywnym
## opuszczeniu wyprawy rozłącz cykle, również w porzuconej próbie F2.
func zamknij() -> void:
	var lista: Array[Jednostka] = bitwa.wszyscy() if bitwa else druzyna
	for j in lista:
		for e in j.efekty():
			e.wlasciciel = null
		j.rany.clear()
		j.augmenty.clear()
		j.przedmioty.clear()
	bitwa = null

# ------------------------------------------------------------- augmenty

const PROGI_RZADKOSCI := {"srebrny": 1, "zloty": 3, "pryzmatyczny": 6}

## Rzadkość rundy wyboru, jak w arenie: wszystkie trzy karty są jednej
## rzadkości. Pokoje 1–2 srebrne, 3–5 srebrne albo złote, od 6 złote
## albo pryzmatyczne.
func rzadkosc_rundy() -> String:
	var r := rng.randf()
	if pokoj >= PROGI_RZADKOSCI.pryzmatyczny:
		return "pryzmatyczny" if r < 0.45 else "zloty"
	if pokoj >= PROGI_RZADKOSCI.zloty:
		return "zloty" if r < 0.6 else "srebrny"
	return "srebrny"

func _dostepny(a: Dictionary) -> bool:
	if a.id in wybrane_augmenty:
		return false
	if pokoj < int(PROGI_RZADKOSCI.get(a.get("rzadkosc", "srebrny"), 1)):
		return false
	var dla := int(a.get("dla", 0))
	return dla == 0 or druzyna.any(func(j: Jednostka) -> bool: return j.id == dla)

## Trzy propozycje jednej rzadkości (rzadkosc_rundy). Gdy brakuje kart
## tej rzadkości, dobiera z pozostałych dostępnych.
func oferta_augmentow(ile := 3) -> Array:
	var rz := rzadkosc_rundy()
	var pula := []
	var zapas := []
	for a in Katalog.augmenty.values():
		if not _dostepny(a):
			continue
		if a.get("rzadkosc", "srebrny") == rz:
			pula.append(a)
		else:
			zapas.append(a)
	while pula.size() < ile and not zapas.is_empty():
		pula.append(zapas.pop_at(rng.randi() % zapas.size()))
	var wynik := []
	while wynik.size() < ile and not pula.is_empty():
		var i := rng.randi() % pula.size()
		wynik.append(pula[i])
		pula.remove_at(i)
	return wynik

## Augment trafia do bohatera wskazanego we wpisie ("dla") albo wybranego.
func wez_augment(wpis: Dictionary, j: Jednostka) -> void:
	j.dodaj_augment(wpis)
	wybrane_augmenty.append(wpis.id)

# ---------------------------------------------------------------- sklep

const MIEJSCA := 6

func oferta_sklepu() -> Array:
	var lista := []
	for p in Katalog.przedmioty.values():
		if int(p.get("od_pokoju", 1)) <= pokoj and not p.get("ukryty", false):
			lista.append(p)
	lista.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.cena) < int(b.cena))
	return lista

func cena(wpis: Dictionary, j: Jednostka) -> int:
	## Składniki posiadane przez bohatera obniżają cenę przedmiotu złożonego.
	var c := int(wpis.cena)
	for s in wpis.get("sklad", []):
		for p in j.przedmioty:
			if p.wpis.id == s:
				c -= int(p.wpis.cena)
				break
	return maxi(c, 0)

func moze_kupic(wpis: Dictionary, j: Jednostka) -> String:
	if zloto < cena(wpis, j):
		return "Za mało złota"
	var zwalnia := 0
	for s in wpis.get("sklad", []):
		for p in j.przedmioty:
			if p.wpis.id == s:
				zwalnia += 1
				break
	if wpis.get("typ", "") == "zuzywalny":
		for p in j.przedmioty:
			if p.wpis.id == wpis.id:
				return ""
	if j.przedmioty.size() - zwalnia >= MIEJSCA:
		return "Brak miejsca"
	if wpis.get("unikalny", false):
		for p in j.przedmioty:
			if p.wpis.id == wpis.id:
				return "Już posiada"
	return ""

func kup(wpis: Dictionary, j: Jednostka) -> bool:
	if moze_kupic(wpis, j) != "":
		return false
	zloto -= cena(wpis, j)
	for s in wpis.get("sklad", []):
		for k in range(j.przedmioty.size()):
			if j.przedmioty[k].wpis.id == s:
				j.przedmioty.remove_at(k)
				break
	if wpis.get("typ", "") == "zuzywalny":
		for p in j.przedmioty:
			if p.wpis.id == wpis.id:
				p.ladunki += int(wpis.get("ladunki", 1))
				return true
	j.dodaj_przedmiot(wpis)
	var hp_przed := j.hp
	j.hp = minf(j.stat("zycie"), hp_przed + float(wpis.get("staty", {}).get("zycie", 0)))
	return true

func sprzedaj(j: Jednostka, indeks: int) -> int:
	if indeks < 0 or indeks >= j.przedmioty.size():
		return 0
	var p: Dictionary = j.przedmioty[indeks]
	var z := roundi(int(p.wpis.cena) * 0.6)
	zloto += z
	j.przedmioty.remove_at(indeks)
	j.hp = minf(j.hp, j.stat("zycie"))
	return z
