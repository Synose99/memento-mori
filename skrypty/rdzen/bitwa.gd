class_name Bitwa
extends RefCounted
## Zasady jednej walki 4 na 4. Bez węzłów i rysowania: widok wywołuje
## funkcje w rytmie animacji, a testy mogą rozegrać całą walkę od razu.
##
## Szyk każdej strony: pola 0 i 1 są skrajne (dystans), 2 i 3 przy środku
## (zwarcie). Zwarcie sięga tylko pól 2–3 przeciwnika, dopóki ktoś tam
## stoi. Dystans sięga wszystkich.

signal wpis(tekst: String, rodzaj: String)

const UDZIALY := [0.28, 0.31, 0.41]
const STANY_SAMOOBRONY := ["odbicie", "mur", "odnowa", "ssanie"]
const STANY_OBRONNE := ["wiezy", "paraliz", "przyciagniecie", "rozbicie"]
const ZNAMIE := 0.15   ## Znamię: cel otrzymuje o 15% więcej obrażeń z czarów

var bohaterowie: Array[Jednostka] = []
var potwory: Array[Jednostka] = []
var rng := RandomNumberGenerator.new()
var runda := 0
var kolejka: Array[Jednostka] = []
var aktywny: Jednostka
var zamiary: Dictionary = {}   ## Jednostka -> {nr, cel}
var trudnosc := 1.12
var dziennik: Array = []
var licznik := {"perfect": 0, "good": 0, "bad": 0, "miss": 0}
var niesmiertelni_bohaterowie := false
var lup := 0   ## dodatkowe złoto z przedmiotów, doliczane po wygranej (Wyprawa.po_wygranej)

func _init(druzyna: Array, wrogowie: Array, ziarno := 0) -> void:
	Katalog.wczytaj()
	if ziarno != 0:
		rng.seed = ziarno
	else:
		rng.randomize()
	for j in druzyna:
		bohaterowie.append(j)
	for j in wrogowie:
		potwory.append(j)
	_rozstaw(bohaterowie)
	_rozstaw(potwory)

func _rozstaw(lista: Array[Jednostka]) -> void:
	var wolne_d := [0, 1]
	var wolne_z := [3, 2]
	for j in lista:
		if j.rola == "zwarcie" and not wolne_z.is_empty():
			j.slot = wolne_z.pop_front()
		elif not wolne_d.is_empty():
			j.slot = wolne_d.pop_front()
		else:
			j.slot = wolne_z.pop_front()

# ------------------------------------------------------------------ szyk

func wszyscy() -> Array[Jednostka]:
	var w: Array[Jednostka] = []
	w.append_array(bohaterowie)
	w.append_array(potwory)
	return w

func sojusznicy(j: Jednostka) -> Array[Jednostka]:
	return bohaterowie if j.bohater() else potwory

func wrogowie(j: Jednostka) -> Array[Jednostka]:
	return potwory if j.bohater() else bohaterowie

func zywi(lista: Array[Jednostka]) -> Array[Jednostka]:
	var w: Array[Jednostka] = []
	for j in lista:
		if j.zyje():
			w.append(j)
	return w

func na_polu(lista: Array[Jednostka], slot: int) -> Jednostka:
	for j in lista:
		if j.slot == slot and j.zyje():
			return j
	return null

## Kogo może wybrać za cel dana postać.
func cele(kto: Jednostka) -> Array[Jednostka]:
	var wrog := zywi(wrogowie(kto))
	if kto.rola != "zwarcie":
		return wrog
	var blisko: Array[Jednostka] = []
	for j in wrog:
		if j.slot >= 2:
			blisko.append(j)
	return blisko if not blisko.is_empty() else wrog

func sasiedzi(j: Jednostka) -> Array[Jednostka]:
	var w: Array[Jednostka] = []
	for s in sojusznicy(j):
		if s != j and s.zyje() and absi(s.slot - j.slot) == 1:
			w.append(s)
	return w

# ------------------------------------------------------------- zdarzenia

func _emituj(zdarzenie: String, ctx: Dictionary, tylko: Jednostka = null) -> void:
	ctx.bitwa = self
	var lista: Array[Jednostka] = wszyscy()
	if tylko != null:
		lista = [tylko]
	for j in lista:
		for e in j.efekty():
			e.reaguj(zdarzenie, ctx)

func zapisz(tekst: String, rodzaj := "") -> void:
	dziennik.push_front({"runda": runda, "tekst": tekst, "rodzaj": rodzaj})
	if dziennik.size() > 200:
		dziennik.pop_back()
	wpis.emit(tekst, rodzaj)

# ----------------------------------------------------------------- tury

func rozpocznij() -> void:
	_emituj("walka_start", {})
	nowa_runda()

func straznik() -> Jednostka:
	for j in potwory:
		if j.straznik and j.zyje():
			return j
	return null

## Zasada miejsca działa tylko w obecności jego strażnika. Korzysta z
## istniejących zasobów, nie wymaga osobnego zegara ani losowania.
func _przyplyw(kierunek: int) -> void:
	for j in zywi(potwory):
		if j.slot >= 2:
			j.oslona = clampf(j.oslona + kierunek*12, 0, 5000)
			j.odbicie = minf(j.odbicie, j.oslona)

func _zacmienie(kierunek: int) -> void:
	for j in zywi(bohaterowie):
		j.sk = clampf(j.sk + kierunek, 0, j.stat("skupienie"))

func _znak_straznika() -> void:
	var s := straznik()
	if s == null:
		return
	if s.id == 6:
		_przyplyw(1)
		zapisz("Przypływ · front wroga zyskuje po 12 osłony", "stan")
	else:
		_zacmienie(-1)
		zapisz("Zaćmienie · drużyna traci po 1 skupienia", "stan")

func nowa_runda() -> void:
	runda += 1
	kolejka.clear()
	var w := zywi(wszyscy())
	var los := {}
	for j in w:
		los[j] = rng.randf()
	w.sort_custom(func(a: Jednostka, b: Jednostka) -> bool:
		var sa := a.stat("szybkosc")
		var sb := b.stat("szybkosc")
		return sa > sb if sa != sb else los[a] > los[b])
	var zrywy: Array[Jednostka] = []
	for j in w:
		if rng.randf() * 100.0 < j.stat("zryw"):
			zrywy.append(j)
	for j in zrywy:
		w.erase(j)
	kolejka.append_array(zrywy)
	kolejka.append_array(w)
	for j in zrywy:
		zapisz(j.nazwa() + " zrywa się przed wszystkich", "tempo")
	_emituj("runda_start", {"runda": runda})
	_znak_straznika()
	zaplanuj_potwory()

func zaplanuj_potwory() -> void:
	zamiary.clear()
	for p in zywi(potwory):
		zamiary[p] = plan_si(p)

## Następna postać w kolejce. Zwraca {kto, pominieta, powod}.
## Jeśli runda się skończyła, zaczyna nową.
func nastepna_tura() -> Dictionary:
	if wynik() != "":
		return {}
	while true:
		while not kolejka.is_empty() and not kolejka[0].zyje():
			kolejka.pop_front()
		if kolejka.is_empty():
			nowa_runda()
			continue
		break
	aktywny = kolejka.pop_front()
	return _start_tury(aktywny)

func _start_tury(j: Jednostka) -> Dictionary:
	var reg := j.stat("regeneracja")
	if reg > 0 and j.hp < j.stat("zycie"):
		lecz(j, j, reg, false)
	_rany(j)
	if not j.zyje():
		return {"kto": j, "pominieta": true, "powod": "Rana"}
	j.sk = minf(j.stat("skupienie"), j.sk + j.stat("odnowa_skupienia"))
	j._przyspieszenie_zapas += 1.0 + j.stat("przyspieszenie") / 100.0
	var tyk := floori(j._przyspieszenie_zapas)
	j._przyspieszenie_zapas -= tyk
	for nr in j.odnowienia.keys():
		j.odnowienia[nr] = maxi(0, j.odnowienia[nr] - tyk)
	for p in j.przedmioty:
		p.odnowienie = maxi(0, p.odnowienie - 1)
	var neg := j.negatywne_stany()
	if not neg.is_empty() and rng.randf() * 100.0 < j.stat("nieustepliwosc"):
		var k: String = neg[rng.randi() % neg.size()]
		j.stany.erase(k)
		zapisz("%s zrzuca %s" % [j.nazwa(), Katalog.stan(k).nazwa], "stan")
	_emituj("tura_start", {"kto": j})
	if j.stany.has("sen") or j.stany.has("strach"):
		var powod := "Sen" if j.stany.has("sen") else "Strach"
		zapisz(j.nazwa() + " traci turę · " + powod, "stan")
		_starzej(j, false)
		j.stany.erase("sen")
		j.stany.erase("strach")
		j.stany.czujnosc = 1
		return {"kto": j, "pominieta": true, "powod": powod}
	return {"kto": j, "pominieta": false, "powod": ""}

func wynik() -> String:
	if zywi(potwory).is_empty():
		return "wygrana"
	if zywi(bohaterowie).is_empty():
		return "przegrana"
	return ""

# ---------------------------------------------------------------- czary

func czary(j: Jednostka) -> Array:
	return Katalog.czary_postaci(j.id)

## Czy czar nr 1–5 jest dostępny. Zwraca "" albo powód.
func blokada(j: Jednostka, nr: int) -> String:
	var c: Dictionary = czary(j)[nr - 1]
	if j.odnowienia.get(nr, 0) > 0:
		return "Odnowienie: %d" % j.odnowienia[nr]
	if j.bohater() and j.sk < float(c.koszt):
		return "Za mało skupienia"
	return ""

func podglad(kto: Jednostka, czar: Dictionary, mnoznik := 1.0) -> Dictionary:
	var st := kto.stany
	var skala := mnoznik * (1.0 if kto.bohater() else trudnosc)
	if st.has("cisza"): skala *= 0.65
	if st.has("slepota"): skala *= 0.70
	if st.has("wyrzut"): skala *= 0.75
	if st.has("impet"): skala *= 1.2
	var moc := 1.0 + kto.stat("moc") / 100.0
	var total := maxf(1.0, (float(czar.moc) * moc + kto.stat("obrazenia")) * skala)
	var ward := float(czar.get("oslona", 0)) * moc * skala
	var heal := (float(czar.get("leczenie", 0)) + kto.stat("leczenie")) if float(czar.get("leczenie", 0)) > 0 else 0.0
	return {"total": total, "ward": ward, "heal": heal}

## Rozpoczyna czar. Bohater rzuca z QTE, potwór atakuje bohatera, który
## broni się QTE. Zwraca akcję przekazywaną do kontakt() i zakoncz().
func start_czaru(kto: Jednostka, nr: int, cel: Jednostka) -> Dictionary:
	var czar: Dictionary = czary(kto)[nr - 1]
	var akcja := {
		"kto": kto, "cel": cel, "nr": nr, "czar": czar, "atak": kto.bohater(),
		"tryb": "cast" if kto.bohater() else "unik", "obrona": Katalog.obrony.unik,
		"mnoznik": 1.0, "wariant": {}, "dodatkowe_cele": [],
		"trafienia": 0, "odparte": 0, "obrazenia": 0.0, "leczenie": 0.0, "kryty": 0,
		"oslona": 0.0, "kontry": 0.0, "widziane": 0, "wydarzenia": [], "stany": [],
		"pelne_zdrowie": cel.hp >= cel.stat("zycie"), "oceny": [],
		"stan": czar.stan, "stan_tury": 0,
	}
	if kto.bohater():
		kto.sk -= float(czar.koszt)
	var ctx := {"akcja": akcja, "kto": kto, "cel": cel, "czar": czar, "nr": nr, "mnoznik": 1.0,
		"wariant": akcja.wariant, "dodatkowe_cele": akcja.dodatkowe_cele,
		"stan": akcja.stan, "stan_tury": 0}
	_emituj("czar_przed", ctx, kto)
	akcja.mnoznik = ctx.mnoznik
	akcja.stan = ctx.stan
	akcja.stan_tury = int(ctx.stan_tury)
	akcja.podglad = podglad(kto, czar, akcja.mnoznik)
	return akcja

func dostepne_obrony(j: Jednostka) -> Array:
	var lista := []
	var wl := Katalog.obrona_postaci(j.id)
	if not wl.is_empty():
		var powod := ""
		if j.stany.has("paraliz"): powod = "Paraliż"
		elif j.sk < float(wl.koszt): powod = "Za mało skupienia"
		lista.append({"obrona": wl, "powod": powod})
	# Więzy oraz wyczerpane skupienie mogły pozostawić gracza bez żadnej
	# legalnej decyzji. W tej jednej sytuacji można jeszcze próbować uniku.
	var zwiazany := j.stany.has("wiezy")
	var awaryjny: bool = zwiazany and (lista.is_empty() or lista[0].powod != "")
	lista.append({"obrona": Katalog.obrony.unik, "powod": "Więzy" if zwiazany and not awaryjny else "", "awaryjny": awaryjny})
	return lista

func wybierz_obrone(akcja: Dictionary, id_obrony: String) -> void:
	var o: Dictionary = Katalog.obrony.get(id_obrony, Katalog.obrony.unik)
	akcja.obrona = o
	akcja.tryb = "unik" if id_obrony == "unik" else "obrona"
	if akcja.tryb == "obrona":
		akcja.cel.sk -= float(o.koszt)

## Okna QTE dla akcji wg statystyk wykonującego.
func okna(akcja: Dictionary) -> Dictionary:
	if akcja.atak:
		var k: Jednostka = akcja.kto
		return {"perfect": 80.0 + k.stat("wyczucie"), "good": 200.0 + k.stat("wyczucie") + k.stat("tolerancja"),
			"opanowanie": k.stat("opanowanie")}
	var c: Jednostka = akcja.cel
	return {"perfect": 28.0 + c.stat("refleks"), "good": 78.0 + c.stat("refleks") * 1.5,
		"opanowanie": c.stat("opanowanie")}

func _czesc(n: float, i: int) -> float:
	if i == 2:
		return n - roundf(n * UDZIALY[0]) - roundf(n * UDZIALY[1])
	return roundf(n * UDZIALY[i])

## Kontakt i (0–2). oceny: oceny ataku (4) albo obrony (3); moc: moc rytmu.
func kontakt(akcja: Dictionary, i: int, oceny: Array, moc: float) -> Dictionary:
	if i != akcja.widziane or i > 2:
		return {}
	akcja.widziane += 1
	akcja.oceny = oceny
	var wynik := {"i": i, "obrazenia": 0.0, "leczenie": 0.0, "oslona": 0.0, "utrata": 0.0,
		"kontra": 0.0, "kryt": false, "uwaga": "", "rozprysk": 0.0}
	var kto: Jednostka = akcja.kto
	var cel: Jednostka = akcja.cel
	if not kto.zyje() or not cel.zyje():
		return wynik
	var czar: Dictionary = akcja.czar
	var p: Dictionary = akcja.podglad
	var atak: bool = akcja.atak
	var mnoz := moc if atak else 1.0
	if atak:
		var perf := 0
		for o in oceny:
			if o == "perfect": perf += 1
		mnoz *= 1.0 + kto.stat("rezonans") / 100.0 * perf
		mnoz *= 1.0 + kto.stat("seria") / 100.0 * kto.seria
	var ocena: String = oceny[i] if i < oceny.size() and oceny[i] != null else "miss"
	if not atak:
		ocena = oceny[i] if i < oceny.size() and oceny[i] != null else "miss"
	# Osłona czarów obronnych rzucającego.
	var ward := _czesc(p.ward * mnoz, i)
	if ward > 0:
		var dodano := chron(kto, akcja.stan, ward)
		wynik.oslona = dodano
		akcja.oslona += dodano
	var ile := _czesc(p.total * mnoz, i)
	var trafia := true
	if atak:
		var szansa := cel.stat("unik") - kto.stat("precyzja")
		if moc < 0.999 and rng.randf() * 100.0 < szansa:
			ile = 0.0
			trafia = false
			wynik.uwaga = "Unik"
	else:
		var o: Dictionary = akcja.obrona
		ile = roundf(ile * float(o.redukcja[ocena]))
		if akcja.tryb == "obrona":
			ile = roundf(ile * (1.0 - cel.stat("obrona") / 100.0))
		if akcja.tryb == "unik" and ile > 0 and rng.randf() * 100.0 < cel.stat("unik"):
			ile = 0.0
		if ile <= 0:
			wynik.uwaga = "Obrona" if akcja.tryb == "obrona" else "Unik"
			akcja.odparte += 1
			trafia = false
		_premia_obrony(akcja, ocena, wynik)
	if ile > 0:
		ile = _redukcja(kto, cel, czar, ile)
		if cel.procent_zycia() < 0.4:
			ile *= 1.0 + kto.stat("egzekucja") / 100.0
		if cel.stany.has("znamie"):
			ile *= 1.0 + ZNAMIE
	var szansa_kryt := 0.0 if kto.stany.has("slepota") else kto.stat("kryt")
	var ctx := {"akcja": akcja, "kto": kto, "cel": cel, "i": i, "ocena": ocena,
		"obrazenia": ile, "kryt": false, "szansa_kryt": szansa_kryt, "pelne_zdrowie": akcja.pelne_zdrowie}
	_emituj("kontakt_przed", ctx, kto)
	ile = float(ctx.obrazenia)
	if ile > 0 and rng.randf() * 100.0 < float(ctx.szansa_kryt):
		var nadwyzka := kto.stat("sila_kryt") / 100.0 - 1.0
		nadwyzka *= 1.0 - cel.stat("hart_krytyczny") / 100.0
		ile *= 1.0 + nadwyzka
		wynik.kryt = true
		akcja.kryty += 1
	ile = roundf(ile)
	if ile > 0 and akcja.stan == "rozbicie" and akcja.trafienia == 0 and not kto.stany.has("cisza"):
		var peka := minf(cel.oslona, 24.0)
		cel.oslona -= peka
		cel.odbicie = minf(cel.odbicie, cel.oslona)
		wynik.utrata += peka
	# Strona celu może przejąć albo zmniejszyć cios (augmenty obronne, straż w szyku).
	if ile > 0:
		var przyj := {"akcja": akcja, "kto": kto, "cel": cel, "i": i, "ocena": ocena, "obrazenia": ile}
		for s in zywi(sojusznicy(cel)):
			_emituj("kontakt_cel", przyj, s)
		ile = roundf(maxf(0.0, float(przyj.obrazenia)))
	if ile > 0:
		akcja.trafienia += 1
	var zadane := zran(cel, ile, kto, wynik)
	wynik.obrazenia = zadane
	akcja.obrazenia += zadane
	if zadane > 0 and cel.stat("ciernie") > 0 and kto.zyje():
		var c := zran(kto, cel.stat("ciernie"), cel)
		wynik.kontra += c
		akcja.kontry += c
	if zadane > 0:
		var lek := 0.0
		if akcja.stan == "ssanie":
			lek += roundf(zadane * 0.55) + _czesc(kto.stat("leczenie"), i)
		lek += zadane * kto.stat("wampiryzm") / 100.0
		if lek > 0:
			wynik.leczenie += lecz(kto, kto, lek, false)
	if float(p.heal) > 0:
		wynik.leczenie += lecz(kto, kto, _czesc(float(p.heal) * mnoz, i))
	akcja.leczenie += wynik.leczenie
	# Rozprysk na sąsiadów celu w szyku.
	var rozprysk := kto.stat("rozprysk")
	if zadane > 0 and rozprysk > 0:
		for s in sasiedzi(cel):
			var r := zran(s, roundf(zadane * rozprysk / 100.0), kto)
			wynik.rozprysk += r
			akcja.obrazenia += r
	# Dodatkowe cele z augmentów: ułamek obrażeń kontaktu.
	for extra in akcja.dodatkowe_cele:
		var dc: Jednostka = extra.cel
		if dc.zyje() and dc != cel and zadane > 0:
			akcja.obrazenia += zran(dc, roundf(zadane * float(extra.get("udzial", 0.5))), kto)
	var po := {"akcja": akcja, "kto": kto, "cel": cel, "i": i, "ocena": ocena, "wynik": wynik}
	_emituj("kontakt_po", po, kto)
	if zadane > 0:
		_emituj("trafiony", {"akcja": akcja, "kto": kto, "cel": cel, "wynik": wynik}, cel)
	if i == 2:
		_nadaj_stan(akcja, moc if atak else (1.0 if akcja.trafienia == 3 else 0.8))
	akcja.wydarzenia.append(wynik)
	return wynik

func _redukcja(kto: Jednostka, cel: Jednostka, czar: Dictionary, ile: float) -> float:
	var obr := 0.0
	if czar.get("rodzaj", "duchowe") == "cielesne":
		obr = cel.stat("pancerz") - kto.stat("przebicie_p")
	else:
		obr = cel.stat("hart") - kto.stat("przebicie_h")
	obr = maxf(obr, -50.0)
	return ile * 100.0 / (100.0 + obr)

func _premia_obrony(akcja: Dictionary, ocena: String, wynik: Dictionary) -> void:
	if akcja.tryb != "obrona":
		return
	var o: Dictionary = akcja.obrona
	var cel: Jednostka = akcja.cel
	var kto: Jednostka = akcja.kto
	if ocena == "perfect" and o.has("perfect_leczy"):
		wynik.leczenie += lecz(cel, cel, float(o.perfect_leczy) + cel.stat("leczenie") * 0.5)
	if ocena == "perfect" and o.has("perfect_skupienie"):
		cel.sk = minf(cel.stat("skupienie"), cel.sk + float(o.perfect_skupienie))
	if ocena in ["perfect", "good"] and o.has("kontra") and kto.zyje():
		var c := zran(kto, float(o.kontra) + cel.stat("moc") * 0.25, cel)
		wynik.kontra += c
		akcja.kontry += c
	if ocena in ["perfect", "good"] and o.has("oslona_za_kontakt"):
		chron(cel, "", float(o.oslona_za_kontakt))

## Zadaje obrażenia po osłonie. Zwraca utracone zdrowie.
func zran(cel: Jednostka, ile: float, zrodlo: Jednostka = null, wynik := {}) -> float:
	if ile <= 0 or not cel.zyje():
		return 0.0
	var wchlon := minf(cel.oslona, ile)
	var odbite := minf(wchlon, cel.odbicie)
	cel.odbicie -= odbite
	cel.oslona -= wchlon
	if wynik.has("utrata"):
		wynik.utrata += wchlon
	var reszta := ile - wchlon
	var min_hp := 1.0 if (niesmiertelni_bohaterowie and cel.bohater()) else 0.0
	var strata := clampf(roundf(reszta), 0.0, maxf(cel.hp - min_hp, 0.0))
	cel.hp -= strata
	cel.przyjete += strata
	if zrodlo != null:
		zrodlo.zadane += strata
	if odbite > 0 and zrodlo != null and zrodlo.zyje() and zrodlo != cel:
		var k := zran(zrodlo, ceilf(odbite * 0.5), cel)
		if wynik.has("kontra"):
			wynik.kontra += k
	if cel.hp <= 0:
		var ctx := {"kto": cel, "zabojca": zrodlo, "ocal": false}
		_emituj("smierc", ctx, cel)
		if ctx.ocal and cel.hp <= 0:
			cel.hp = 1.0
		if cel.hp <= 0:
			cel.stany.clear()
			zapisz(cel.nazwa() + " pada", "smierc")
			if zrodlo != null:
				_emituj("zabicie", {"kto": zrodlo, "ofiara": cel}, zrodlo)
	return strata

func lecz(cel: Jednostka, zrodlo: Jednostka, ile: float, przez_czar := true) -> float:
	if not cel.zyje() or ile <= 0:
		return 0.0
	var mnoz := 1.0 + cel.stat("przyjmowanie_leczenia") / 100.0
	var ctx := {"kto": zrodlo, "cel": cel, "ile": ile * mnoz, "czar": przez_czar}
	_emituj("leczenie", ctx, zrodlo)
	var dodane := clampf(roundf(float(ctx.ile)), 0.0, cel.stat("zycie") - cel.hp)
	cel.hp += dodane
	zrodlo.wyleczone += dodane
	return dodane

func chron(j: Jednostka, stan: String, ile: float) -> float:
	var dodane := roundf(ile * (1.0 + j.stat("sila_oslon") / 100.0))
	j.oslona = clampf(j.oslona + dodane, 0.0, 5000.0)
	if stan == "odbicie" and not j.stany.has("cisza"):
		j.odbicie = minf(j.oslona, j.odbicie + dodane)
	if stan == "mur" and not j.stany.has("cisza"):
		j.stany.impet = 2
	return dodane

func _nadaj_stan(akcja: Dictionary, sila: float) -> void:
	var kto: Jednostka = akcja.kto
	var cel: Jednostka = akcja.cel
	var k: String = akcja.stan
	if not cel.zyje() or not kto.zyje() or akcja.trafienia == 0 or kto.stany.has("cisza") or k in STANY_SAMOOBRONY:
		return
	if (not akcja.atak and akcja.trafienia < 2) or (akcja.atak and sila < 0.70):
		return
	var tury := (2 if k in STANY_OBRONNE else 1) + int(akcja.get("stan_tury", 0))
	if sprobuj_stan(kto, cel, k, tury, akcja):
		akcja.stan_f01 = k
		akcja.stany.append(Katalog.stan(k).nazwa)
	else:
		akcja.stany.append("Odparto stan")

## Próba nałożenia stanu z rzutem na Opór (minus Siła stanów napastnika).
## tury 0: domyślnie 2 dla stanów obronnych, 1 dla pozostałych.
## Po udanej próbie emituje "stan_nalozony" do napastnika i celu.
func sprobuj_stan(kto: Jednostka, cel: Jednostka, k: String, tury := 0, akcja := {}) -> bool:
	if not cel.zyje():
		return false
	var opor := cel.stat("opor") - kto.stat("sila_stanow")
	if (k in ["sen", "strach"] and cel.stany.has("czujnosc")) or rng.randf() * 100.0 < opor:
		return false
	if tury <= 0:
		tury = 2 if k in STANY_OBRONNE else 1
	cel.stany[k] = maxi(int(cel.stany.get(k, 0)), tury)
	if k == "wiezy": cel.stany.erase("paraliz")
	if k == "paraliz": cel.stany.erase("wiezy")
	if k == "przyciagniecie": cel.sk = maxf(0.0, cel.sk - 2.0)
	var ctx := {"akcja": akcja, "kto": kto, "cel": cel, "stan": k}
	_emituj("stan_nalozony", ctx, kto)
	_emituj("stan_nalozony", ctx, cel)
	return true

# ------------------------------------------------------------------ rany

## Rana (Żar, Jad, Oparzenie pokrzywą...): obrażenia na początku każdej
## tury celu, dopóki trwa stan o tym samym kluczu. Omija pancerz i hart.
## Nowa rana tego samego rodzaju nie sumuje się, zostaje silniejsza.
func nadaj_rane(cel: Jednostka, zrodlo: Jednostka, klucz: String, ile: float, tury := 2) -> void:
	if not cel.zyje() or ile <= 0:
		return
	cel.stany[klucz] = maxi(int(cel.stany.get(klucz, 0)), tury)
	var stara: Dictionary = cel.rany.get(klucz, {})
	cel.rany[klucz] = {"ile": maxf(roundf(ile), float(stara.get("ile", 0.0))), "zrodlo": zrodlo}

func _rany(j: Jednostka) -> void:
	for k in j.rany.keys():
		if not j.stany.has(k) or not j.zyje():
			j.rany.erase(k)
			continue
		var r: Dictionary = j.rany[k]
		var z := zran(j, float(r.ile), r.zrodlo)
		if z > 0:
			zapisz("%s · %s −%d" % [j.nazwa(), Katalog.stan(k).nazwa, roundi(z)], "stan")

func _starzej(j: Jednostka, w_obronie: bool) -> void:
	for k in j.stany.keys():
		if (k in STANY_OBRONNE) != w_obronie:
			continue
		j.stany[k] -= 1
		if j.stany[k] <= 0:
			j.stany.erase(k)

## Kończy akcję. oceny: wszystkie oceny QTE. Zwraca podsumowanie.
func zakoncz(akcja: Dictionary, oceny: Array) -> String:
	var kto: Jednostka = akcja.kto
	var cel: Jednostka = akcja.cel
	var czar: Dictionary = akcja.czar
	for o in oceny:
		if o != null and licznik.has(o):
			licznik[o] += 1
	if akcja.atak:
		var czysty := oceny.size() == 4 and oceny.all(func(o: Variant) -> bool: return o == "perfect")
		if czysty and cel.straznik and cel.id == 8:
			_zacmienie(1)
			akcja.stany.append("Prześwit · +1 skupienia dla drużyny")
		kto.seria = mini(kto.seria + 1, 5) if czysty else 0
		if float(czar.koszt) > 0 and rng.randf() * 100.0 < kto.stat("oszczednosc"):
			kto.sk = minf(kto.stat("skupienie"), kto.sk + float(czar.koszt))
			akcja.stany.append("Zwrot skupienia")
	else:
		var trzy := oceny.size() == 3 and oceny.all(func(o: Variant) -> bool: return o == "perfect")
		if trzy and kto.straznik and kto.id == 6:
			_przyplyw(-1)
			akcja.stany.append("Odpływ · −12 osłony na froncie")
		var o: Dictionary = akcja.obrona
		if akcja.tryb == "obrona" and trzy and o.has("trzy_perfect_stan") and kto.zyje():
			akcja.po_obronie_f01 = o.trzy_perfect_stan
			akcja.stany.append(Katalog.stan(o.trzy_perfect_stan).nazwa + " napastnika")
		_emituj("obrona_po", {"akcja": akcja, "kto": kto, "cel": cel, "oceny": oceny, "odparte": akcja.odparte}, cel)
	kto.odnowienia[akcja.nr] = int(czar.odnowienie)
	# Zwykłe stany trwają jedną turę. Mur nadaje Impet o długości 2,
	# aby po rozliczeniu bieżącej akcji pozostał na następny czar.
	_starzej(kto, false)
	_starzej(cel, true)
	# Nowy stan obowiązuje od następnej akcji, po wygaśnięciu poprzedniego.
	if akcja.has("po_obronie_f01") and kto.zyje():
		kto.stany[akcja.po_obronie_f01] = 1
	_emituj("czar_po", {"akcja": akcja, "kto": kto, "oceny": oceny, "moc": 1.0, "obrazenia": akcja.obrazenia}, kto)
	var czesci: Array[String] = ["%d obrażeń" % roundi(akcja.obrazenia)]
	if akcja.oslona > 0: czesci.append("+%d osłony" % roundi(akcja.oslona))
	if akcja.leczenie > 0: czesci.append("+%d HP" % roundi(akcja.leczenie))
	if akcja.kontry > 0: czesci.append("%d oddane" % roundi(akcja.kontry))
	if akcja.kryty > 0: czesci.append("%d× krytyk" % akcja.kryty)
	if akcja.odparte > 0 and not akcja.atak: czesci.append("%d× odparte" % akcja.odparte)
	czesci.append_array(akcja.stany)
	var obrona_txt := "" if akcja.atak else " / " + String(akcja.obrona.nazwa)
	var txt := "%s → %s · %s%s · %s" % [kto.nazwa(), cel.nazwa(), czar.nazwa, obrona_txt, " · ".join(czesci)]
	zapisz(txt, "czar")
	if wynik() == "wygrana":
		_emituj("walka_koniec", {"wygrana": true})
	elif wynik() == "przegrana":
		_emituj("walka_koniec", {"wygrana": false})
	return txt

# ------------------------------------------------------------ przedmioty

## Przedmioty aktywne i zużywalne nie kończą tury.
func mozna_uzyc(j: Jednostka, indeks: int) -> String:
	if indeks < 0 or indeks >= j.przedmioty.size():
		return "Brak"
	var p: Dictionary = j.przedmioty[indeks]
	var typ: String = p.wpis.get("typ", "pasywny")
	if typ == "pasywny":
		return "Pasywny"
	if p.odnowienie > 0:
		return "Odnowienie: %d" % p.odnowienie
	if typ == "zuzywalny" and p.ladunki <= 0:
		return "Zużyty"
	if not p.efekt.mozna_uzyc(self):
		return "Nie teraz"
	if cele_przedmiotu(j, indeks).is_empty():
		return "Brak celu"
	return ""

## Kogo może wskazać przedmiot wg pola "cel": "ja" (domyślnie), "sojusznik"
## (dowolny z drużyny, także nosiciel) albo "wrog" (dowolny, bez zasięgu).
func cele_przedmiotu(j: Jednostka, indeks: int) -> Array[Jednostka]:
	var w: Array[Jednostka] = []
	if indeks < 0 or indeks >= j.przedmioty.size():
		return w
	var p: Dictionary = j.przedmioty[indeks]
	var kandydaci: Array[Jednostka] = [j]
	match String(p.wpis.get("cel", "ja")):
		"sojusznik": kandydaci = sojusznicy(j)
		"wrog": kandydaci = wrogowie(j)
	for c in kandydaci:
		var ok: bool = p.efekt.cel_dozwolony(self, c) if p.efekt.has_method("cel_dozwolony") else c.zyje()
		if ok:
			w.append(c)
	return w

## Używa przedmiotu. cel: postać z cele_przedmiotu(); null wybiera nosiciela,
## a gdy nie może być celem, pierwszą dozwoloną postać.
func uzyj_przedmiotu(j: Jednostka, indeks: int, cel: Jednostka = null) -> String:
	if mozna_uzyc(j, indeks) != "":
		return ""
	var dozwolone := cele_przedmiotu(j, indeks)
	if cel == null:
		cel = j if dozwolone.has(j) else dozwolone[0]
	elif not dozwolone.has(cel):
		return ""
	var p: Dictionary = j.przedmioty[indeks]
	var txt: String = p.efekt.uzyj(self, cel)
	p.odnowienie = int(p.wpis.get("odnowienie", 0))
	if p.wpis.get("typ", "") == "zuzywalny":
		p.ladunki -= 1
		if p.ladunki <= 0:
			j.przedmioty.remove_at(indeks)
	var na := "" if cel == j else " → " + cel.nazwa()
	zapisz("%s używa: %s%s%s" % [j.nazwa(), p.wpis.nazwa, na, (" · " + txt) if txt != "" else ""], "przedmiot")
	_emituj("przedmiot", {"kto": j, "cel": cel, "przedmiot": p.wpis}, j)
	if wynik() != "":
		_emituj("walka_koniec", {"wygrana": wynik() == "wygrana"})
	return txt

# ------------------------------------------------------------------ SI

## Wybór czaru i celu przez potwora (albo bohatera w trybie auto).
func plan_si(j: Jednostka) -> Dictionary:
	var lista := []
	for nr in range(1, 6):
		if blokada(j, nr) == "":
			lista.append(nr)
	if lista.is_empty():
		lista = [1]
	var najlepszy: int = lista[0]
	var waga := -1.0
	for nr in lista:
		var c: Dictionary = czary(j)[nr - 1]
		var w := float(c.moc) * (1.0 + float(c.odnowienie) * 0.15) + rng.randf() * 14.0
		if w > waga:
			waga = w
			najlepszy = nr
	var mozliwe := cele(j)
	if mozliwe.is_empty():
		return {}
	var suma := 0.0
	var wagi: Array[float] = []
	for c in mozliwe:
		var w := 10.0 + c.stat("groza")
		if c.procent_zycia() < 0.4:
			w *= 1.5
		wagi.append(w)
		suma += w
	var los := rng.randf() * suma
	var cel: Jednostka = mozliwe[0]
	for k in range(mozliwe.size()):
		los -= wagi[k]
		if los <= 0:
			cel = mozliwe[k]
			break
	return {"nr": najlepszy, "cel": cel}

## Zamiar potwora na tę turę: plan z początku rundy, jeśli wciąż ważny.
func zamiar(j: Jednostka) -> Dictionary:
	var z: Dictionary = zamiary.get(j, {})
	if z.is_empty() or not z.cel.zyje() or not cele(j).has(z.cel) or blokada(j, z.nr) != "":
		z = plan_si(j)
		zamiary[j] = z
	return z

## Rozgrywa całą akcję bez widoku (testy, symulacja). Oceny auto.
func rozegraj_auto(kto: Jednostka, nr: int, cel: Jednostka, ocena := "perfect", obrona := "") -> Dictionary:
	var a := start_czaru(kto, nr, cel)
	if not a.atak:
		var o := obrona
		if o == "":
			o = dostepne_obrony(cel)[0].obrona.id if dostepne_obrony(cel)[0].powod == "" else "unik"
		wybierz_obrone(a, o)
	var okn := okna(a)
	var r := Rytm.new(a.czar.t, a.czar.klawisze if a.atak else a.czar.klawisze_obrony, a.atak, okn, ocena, false, okn.opanowanie)
	r.postep(99999.0)
	for i in range(3):
		kontakt(a, i, r.oceny, r.moc)
	zakoncz(a, r.oceny)
	a.rytm = r
	return a
