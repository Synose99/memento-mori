extends RefCounted
## Stan między pokojami. Zapis sprzed losowania kolejki / darów powtarza
## ten sam wybór po wznowieniu. Bez obiektów Godota i ścieżek z pliku.
const PLIK := "user://szlak.json"
const FORMAT := 1
const LADUNKI := {"zielnik_pelni":"krople", "krolowa_roju":"pszczoly", "serce_pieca":"zar", "echo_kurhanu":"licznik"}

static func migawka(w: Wyprawa, etap: String, nagroda := 0) -> Dictionary:
	var dane := {"format":FORMAT, "etap":etap, "pokoj":w.pokoj, "zloto":w.zloto,
		"nagroda":nagroda, "los":str(w.rng.state), "historia":w.historia.duplicate(true), "postacie":[]}
	for j in w.druzyna:
		var h := {"id":j.id, "hp":j.hp, "zadane":j.zadane, "wyleczone":j.wyleczone,
			"przyjete":j.przyjete, "reszta":j._przyspieszenie_zapas, "przedmioty":[], "dary":[]}
		for p in j.przedmioty:
			h.przedmioty.append([p.wpis.id, p.ladunki])
		for a in j.augmenty:
			h.dary.append([a.dane.id, a.get(LADUNKI[a.dane.id]) if LADUNKI.has(a.dane.id) else 0])
		dane.postacie.append(h)
	return dane

static func _liczba(n: Variant, minimum := 0.0, maksimum := 1.0e9) -> bool:
	return (n is int or n is float) and is_finite(n) and n >= minimum and n <= maksimum

static func zgodny(d: Dictionary) -> bool:
	if d.get("format") != FORMAT or d.get("etap") not in ["walka", "augment", "sklep"]:
		return false
	if not _liczba(d.get("pokoj"), 1, Wyprawa.POKOJE) or not _liczba(d.get("zloto")) or not _liczba(d.get("nagroda")):
		return false
	if not str(d.get("los")).is_valid_int() or not d.get("historia") is Array or not d.get("postacie") is Array or d.postacie.size() != 4:
		return false
	Katalog.wczytaj()
	for i in range(4):
		var h: Variant = d.postacie[i]
		if not h is Dictionary or h.get("id") != i + 1:
			return false
		for k in ["hp", "zadane", "wyleczone", "przyjete", "reszta"]:
			if not _liczba(h.get(k)):
				return false
		for k in ["przedmioty", "dary"]:
			if not h.get(k) is Array or h[k].size() > Wyprawa.MIEJSCA:
				return false
			for wpis in h[k]:
				if not wpis is Array or wpis.size() != 2 or not _liczba(wpis[1]):
					return false
				if k == "przedmioty":
					if not Katalog.przedmioty.has(wpis[0]):
						return false
				else:
					if not Katalog.augmenty.has(wpis[0]) or int(Katalog.augmenty[wpis[0]].get("dla", 0)) not in [0,i+1]:
						return false
	return true

static func odtworz(d: Dictionary) -> Wyprawa:
	if not zgodny(d):
		return null
	var w := Wyprawa.new(155)
	w.pokoj = int(d.pokoj)
	w.zloto = int(d.zloto)
	w.rng.state = int(d.los)
	w.historia = d.historia.duplicate(true)
	for h in d.postacie:
		var j := w.druzyna[int(h.id)-1]
		for p in h.przedmioty:
			var wpis := j.dodaj_przedmiot(Katalog.przedmioty[p[0]])
			wpis.ladunki = int(p[1])
		for a in h.dary:
			w.wez_augment(Katalog.augmenty[a[0]], j)
			if LADUNKI.has(a[0]):
				j.augmenty.back().set(LADUNKI[a[0]], float(a[1]) if a[0] == "serce_pieca" else int(a[1]))
		j.hp = minf(float(h.hp), j.stat("zycie"))
		j.zadane = h.zadane
		j.przyjete = h.przyjete
		j.wyleczone = h.wyleczone
		j._przyspieszenie_zapas = h.reszta
		j.sk = j.stat("skupienie")
	return w

static func wczytaj(plik := PLIK) -> Dictionary:
	if not FileAccess.file_exists(plik):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(plik)) != OK:
		return {}
	var d: Variant = json.data
	return d if d is Dictionary and zgodny(d) else {}

static func zapisz(w: Wyprawa, etap: String, nagroda := 0, plik := PLIK) -> bool:
	var tmp := plik + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if not f:
		return false
	f.store_string(JSON.stringify(migawka(w, etap, nagroda), "", false, true))
	f.close()
	if wczytaj(tmp).is_empty():
		return false
	return DirAccess.rename_absolute(tmp, plik) == OK

static func skasuj(plik := PLIK) -> void:
	if FileAccess.file_exists(plik):
		DirAccess.remove_absolute(plik)
