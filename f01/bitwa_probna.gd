extends Bitwa
## Opcjonalna odmiana Bitwy dla F2. Wyłącznie dla nowej, osobnej próby.
## Operuje na klasach gry. Nie podmienia Katalogu, nie zapisuje ustawień użytkownika.
const Link := preload("res://f01/proba_f01.gd")
var tempo := 1.0
var ocena := "manual"
var pomiary := false
var darmowe := false
var bez_odnowien := false
var niesmiertelne_potwory := false
var powtarzaj_id := 0
var wymuszone: Dictionary = {}
var uwagi: Array[String] = []

func _init(druzyna: Array, przeciwnicy: Array, ziarno := 1) -> void:
	super(druzyna, przeciwnicy, ziarno)

func osoba(id: int) -> Jednostka:
	for j: Jednostka in wszyscy():
		if j.id == id:
			return j
	return null

func _liczba(v: Variant, od: float, do_: float) -> bool:
	return (v is float or v is int) and is_finite(v) and v >= od and v <= do_

## Zwrot "" oznacza powodzenie. Bez częściowego zapisu przy błędzie formularza.
func ustaw(id: int, pola: Dictionary) -> String:
	var j := osoba(id)
	if j == null:
		return "Brak jednostki."
	for k: Variant in pola:
		if k not in ["staty","hp","sk","oslona","oczysc","odnow"]:
			return "Nieznane pole."
	if not pola.get("staty", {}) is Dictionary or not pola.get("oczysc", false) is bool or not pola.get("odnow", false) is bool:
		return "Nieprawidłowy typ pola."
	var zmiany: Dictionary = pola.get("staty", {})
	var baza := j.baza.duplicate()
	for k: Variant in zmiany:
		if not k is String or not Staty.istnieje(k):
			return "Nieznana statystyka."
		var d := Staty.definicja(k)
		if not _liczba(zmiany[k], d[4], d[5]):
			return "Wartość poza zakresem · " + Staty.nazwa(k)
		baza[k] = float(zmiany[k])
	for k: String in ["hp","sk","oslona"]:
		if pola.has(k) and not _liczba(pola[k], 0, 40 if k == "sk" else 9999):
			return "Wartość poza zakresem · " + k
	j.baza = baza
	if pola.get("oczysc",false):
		j.stany.clear()
		j.rany.clear()
		j.odbicie = 0.0
	if pola.get("odnow",false):
		j.odnowienia.clear()
		for p: Dictionary in j.przedmioty:
			p.odnowienie = 0
	j.hp = minf(float(pola.get("hp",j.hp)), j.stat("zycie"))
	j.sk = minf(float(pola.get("sk",j.sk)), j.stat("skupienie"))
	j.oslona = float(pola.get("oslona",j.oslona))
	j.odbicie = minf(j.oslona,j.odbicie)
	return ""

func stan(id: int, klucz: String, tury: int, rana := 0.0, zrodlo := 0) -> String:
	var j := osoba(id)
	if j == null or not Katalog.stany.has(klucz) or tury < 0 or tury > 99:
		return "Sprawdź postać, ID stanu i liczbę tur."
	if tury == 0:
		j.stany.erase(klucz)
		j.rany.erase(klucz)
	elif klucz in ["zar", "jad", "pokrzywa", "zaduszny"]:
		var kto := osoba(zrodlo)
		if not j.zyje() or kto == null or not _liczba(rana, 1, 9999):
			return "Rana potrzebuje żywego celu, źródła i wartości obrażeń."
		nadaj_rane(j, kto, klucz, rana, tury)
	else:
		if klucz == "wiezy":
			j.stany.erase("paraliz")
		if klucz == "paraliz":
			j.stany.erase("wiezy")
		j.stany[klucz] = tury
	return ""

## Jawne ID z aktualnego katalogu, nigdy indeks z linku WWW.
func dodaj(id: int, klucz: String, dar := false) -> String:
	var j := osoba(id)
	if j == null:
		return "Brak postaci."
	if dar:
		if not j.bohater() or not Katalog.augmenty.has(klucz):
			return "Wybierz bohatera i augment."
		var wpis: Dictionary = Katalog.augmenty[klucz]
		if int(wpis.get("dla",0)) not in [0,id]:
			return "Augment innej postaci."
		for e: Efekt in j.augmenty:
			if e.dane.id == klucz:
				return "Augment już nadany."
		j.dodaj_augment(wpis)
	else:
		if not Katalog.przedmioty.has(klucz) or j.przedmioty.size() >= Wyprawa.MIEJSCA:
			return "Nieznany przedmiot lub brak miejsca."
		var wpis: Dictionary = Katalog.przedmioty[klucz]
		for p: Dictionary in j.przedmioty:
			if p.wpis.id == klucz and wpis.get("unikalny",false):
				return "Przedmiot unikalny już nadany."
		j.dodaj_przedmiot(wpis)
	return ""

## Przesuwa wybraną postać na początek kolejki. Nie wywołuje dodatkowej tury w widoku.
func nastepny(id: int, powtarzaj := false) -> String:
	var j := osoba(id)
	if j == null or not j.zyje():
		return "Wybierz żywą postać."
	kolejka.erase(j)
	kolejka.push_front(j)
	powtarzaj_id = id if powtarzaj else 0
	return ""

func zaplanuj(id: int, nr: int, cel_id: int, stale := false) -> String:
	var j := osoba(id)
	var cel := osoba(cel_id)
	if j == null or j.bohater() or not j.zyje() or nr < 1 or nr > 5:
		return "Niepoprawny napastnik lub czar."
	if cel == null or not cele(j).has(cel):
		return "Cel poza zasięgiem szyku."
	var powod := blokada(j,nr)
	if powod != "":
		return powod
	zamiary[j] = {"nr":nr, "cel":cel}
	if stale:
		wymuszone[j] = zamiary[j].duplicate()
	else:
		wymuszone.erase(j)
	return ""

func zamiar(j: Jednostka) -> Dictionary:
	if wymuszone.has(j):
		var z: Dictionary = wymuszone[j]
		if cele(j).has(z.cel) and blokada(j, z.nr) == "":
			return z.duplicate()
	return super.zamiar(j)

func nastepna_tura() -> Dictionary:
	if powtarzaj_id:
		var j := osoba(powtarzaj_id)
		if j == null or not j.zyje():
			powtarzaj_id = 0
		else:
			nastepny(powtarzaj_id, true)
	return super.nastepna_tura()

func blokada(j: Jednostka, nr: int) -> String:
	if nr < 1 or nr > 5:
		return "Niepoprawny numer czaru."
	if not bez_odnowien and not darmowe:
		return super.blokada(j,nr)
	if not bez_odnowien and j.odnowienia.get(nr,0) > 0:
		return "Odnowienie: %d" % j.odnowienia[nr]
	if not darmowe and j.bohater() and j.sk < float(czary(j)[nr-1].koszt):
		return "Za mało skupienia"
	return ""

func start_czaru(kto: Jednostka, nr: int, cel: Jednostka) -> Dictionary:
	if darmowe and kto.bohater():
		kto.sk += float(czary(kto)[nr-1].koszt)
	var a := super.start_czaru(kto,nr,cel)
	if darmowe and kto.bohater():
		# Nie zwracaj kosztu, którego nigdy nie pobrano. Katalog współdzielą wszystkie bitwy.
		a.czar = a.czar.duplicate()
		a.czar.koszt = 0
	return a

func dostepne_obrony(j: Jednostka) -> Array:
	var sk := j.sk
	if darmowe:
		j.sk = maxf(sk, float(Katalog.obrona_postaci(j.id).get("koszt", 0)))
	var lista := super.dostepne_obrony(j)
	j.sk = sk
	return lista

func wybierz_obrone(a: Dictionary, id: String) -> void:
	var j: Jednostka = a.cel
	var sk := j.sk
	super.wybierz_obrone(a,id)
	if darmowe:
		j.sk = sk

func zran(cel: Jednostka, ile: float, zrodlo: Jednostka = null, wynik_kontaktu := {}) -> float:
	if niesmiertelne_potwory and not cel.bohater():
		ile = minf(ile, cel.oslona + maxf(0.0, floorf(cel.hp - 1.0)))
	return super.zran(cel,ile,zrodlo,wynik_kontaktu)

func zakoncz(a: Dictionary, oceny: Array) -> String:
	var wynik_akcji := super.zakoncz(a,oceny)
	if bez_odnowien:
		a.kto.odnowienia.clear()
	return wynik_akcji

## Na świeżym modelu, po rozpocznij() i przed pierwszym nastepna_tura().
## Nie modyfikuje innych jednostek ani ekwipunku. Kod nie wykonuje żądań sieciowych.
func wczytaj(fragment: String) -> String:
	var p := Link.dekoduj(fragment)
	if p.is_empty():
		return "Niepoprawny fragment próby."
	var h := osoba(p.bohater.id)
	var m := osoba(p.potwor.id)
	if runda != 1 or aktywny != null or h == null or m == null or not m.odnowienia.is_empty():
		return "Użyj świeżej walki z obiema postaciami przed pierwszą turą."
	uwagi.assign(p.uwagi)
	for strona: String in Link.STRONY:
		var v: Dictionary = p[strona]
		var powod := ustaw(v.id, {"staty":v.staty, "hp":v.hp, "sk":v.sk, "oslona":v.oslona})
		if powod != "":
			return powod
	tempo = p.tempo
	ocena = p.tryb
	trudnosc = p.trudnosc
	pomiary = p.flagi.trace
	darmowe = p.flagi.free
	niesmiertelni_bohaterowie = p.flagi.immortal
	niesmiertelne_potwory = p.flagi.undying
	nastepny(p[p.tura].id, p.flagi.loop)
	var cel := h
	if not cele(m).has(h):
		cel = cele(m).front()
		uwagi.append("Szyk 4 na 4 zmienił cel na " + cel.nazwa() + ".")
	return zaplanuj(m.id,p.zamiar,cel.id,p.wymuszenie != 0)

## Po odłączeniu widoku, przed wyrzuceniem wyłącznie próbnego modelu.
func zamknij() -> void:
	for j: Jednostka in wszyscy():
		for e: Efekt in j.efekty():
			e.wlasciciel = null
		j.rany.clear()
		j.augmenty.clear()
		j.przedmioty.clear()
	wymuszone.clear()
	zamiary.clear()
