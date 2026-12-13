class_name Jednostka
extends RefCounted
## Jedna postać w walce: bohater albo potwór.

const SLOTY_DYSTANS := [0, 1]  ## skrajne pola
const SLOTY_ZWARCIE := [2, 3]  ## pola przy środku

var id: int
var dane: Dictionary
var strona: String   ## "bohater" | "potwor"
var rola: String     ## "dystans" | "zwarcie"
var straznik := false
var slot := 0
var baza: Dictionary = {}
var hp := 1.0
var oslona := 0.0
var odbicie := 0.0   ## część osłony, która zwraca połowę wchłoniętych obrażeń
var sk := 9.0        ## aktualne skupienie
var stany: Dictionary = {}       ## klucz -> pozostałe tury
var rany: Dictionary = {}        ## klucz stanu -> {ile, zrodlo}: obrażenia na początku tury
var odnowienia: Dictionary = {}  ## nr czaru 1–5 -> pozostałe tury
var _przyspieszenie_zapas := 0.0
var seria := 0       ## kolejne czyste rzuty
var przedmioty: Array = []   ## {wpis, efekt, ladunki, odnowienie}
var augmenty: Array[Efekt] = []
var zadane := 0.0
var wyleczone := 0.0
var przyjete := 0.0

func _init(id_postaci: int, skala := 1.0) -> void:
	id = id_postaci
	dane = Katalog.postac(id)
	strona = dane.strona
	rola = dane.rola
	baza = Staty.domyslne()
	for k in dane.staty:
		baza[k] = float(dane.staty[k])
	if skala != 1.0:
		baza.zycie = roundf(baza.zycie * skala)
		baza.moc = roundf(baza.moc * (0.5 + skala * 0.5))
	hp = stat("zycie")
	sk = stat("skupienie")

func nazwa() -> String:
	if straznik:
		return "Pan brodu" if id == 6 else "Ćma zaćmienia"
	return dane.nazwa

func regula() -> String:
	if not straznik:
		return ""
	if id == 6:
		return "Co rundę obaj wrogowie z przodu zyskują po 12 osłony. Trzy Perfect w obronie przed Panem brodu kruszą po 12 osłony u obu."
	return "Co rundę Ćma odbiera każdemu bohaterowi 1 skupienia. Cztery Perfect w czarze wymierzonym w Ćmę przywracają każdemu 1 skupienia."

func bohater() -> bool:
	return strona == "bohater"

func zyje() -> bool:
	return hp > 0.0

func efekty() -> Array[Efekt]:
	var e: Array[Efekt] = []
	for p in przedmioty:
		e.append(p.efekt)
	e.append_array(augmenty)
	return e

## Wartość statystyki po przedmiotach, augmentach i stanach.
func stat(klucz: String) -> float:
	var v: float = baza.get(klucz, 0.0)
	for e in efekty():
		var st: Dictionary = e.dane.get("staty", {})
		v += float(st.get(klucz, 0.0))
		v += float(e.staty(self).get(klucz, 0.0))
	match klucz:
		"pancerz":
			if stany.has("wiezy"): v -= 12
			if stany.has("rozbicie"): v -= 20
		"hart":
			if stany.has("rozbicie"): v -= 20
		"obrona":
			if stany.has("przyciagniecie"): v -= 15
		"unik":
			if stany.has("wiezy"): v = 0
		"kryt":
			if stany.has("slepota"): v = 0
	return Staty.ogranicz(klucz, v)

func procent_zycia() -> float:
	return hp / maxf(stat("zycie"), 1.0)

func dodaj_przedmiot(wpis: Dictionary) -> Dictionary:
	var p := {"wpis": wpis, "efekt": Katalog.utworz_efekt(wpis, "przedmiot"),
		"ladunki": int(wpis.get("ladunki", 0)), "odnowienie": 0}
	p.efekt.wlasciciel = self
	przedmioty.append(p)
	return p

func dodaj_augment(wpis: Dictionary) -> Efekt:
	var e := Katalog.utworz_efekt(wpis, "augment")
	e.wlasciciel = self
	augmenty.append(e)
	return e

func negatywne_stany() -> Array:
	var lista := []
	for k in stany:
		if Katalog.stan(k).get("negatywny", false):
			lista.append(k)
	return lista
