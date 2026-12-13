extends RefCounted
## Przygotowuje wydzieloną próbę. Każde wywołanie tworzy nowe jednostki i RNG.
const Model := preload("res://f01/bitwa_probna.gd")
const Link := preload("res://f01/proba_f01.gd")

## Edytor operuje wyłącznie na własnych jednostkach. Kopiujemy dane, nie
## obiekty efektów z referencjami do właścicieli, ofiar i trwających akcji.
static func projekt(nr: int, wzor: Wyprawa = null, pole := false) -> Wyprawa:
	var w := Wyprawa.new(155)
	w.pokoj = clampi(nr, 1, Wyprawa.POKOJE)
	w.zloto = 1500
	var b := kolejna(w)
	if wzor == null:
		return w
	for j in wzor.druzyna:
		_kopiuj(j, b.osoba(j.id), b, pole)
	w.wybrane_augmenty = wzor.wybrane_augmenty.duplicate()
	if pole and wzor.bitwa != null:
		for j in wzor.bitwa.potwory:
			_kopiuj(j, b.osoba(j.id), b, true)
	if wzor.bitwa is Model:
		flagi(wzor.bitwa, b)
		w.zloto = wzor.zloto
	return w

static func _kopiuj(j: Jednostka, cel: Jednostka, b: Model, stan: bool) -> void:
	cel.baza = j.baza.duplicate()
	for p in j.przedmioty:
		var nowy := cel.dodaj_przedmiot(p.wpis)
		nowy.ladunki = p.ladunki
	for dar in j.augmenty:
		cel.dodaj_augment(dar.dane)
	cel.hp = j.hp
	cel.sk = j.sk if stan else cel.stat("skupienie")
	if stan:
		cel.oslona = j.oslona
		cel.odbicie = j.odbicie
		cel.stany = j.stany.duplicate()
		for k in j.rany:
			if j.stany.has(k):
				var rana: Dictionary = j.rany[k]
				cel.rany[k] = {"zrodlo": b.osoba(rana.zrodlo.id), "ile": rana.ile}

static func flagi(z: Model, do_: Model) -> void:
	for k in ["tempo", "ocena", "pomiary", "darmowe", "bez_odnowien", "niesmiertelni_bohaterowie", "niesmiertelne_potwory"]:
		do_.set(k, z.get(k))

static func kolejna(w: Wyprawa) -> Model:
	var poprzednia := w.bitwa as Model
	var pelna := w.nowa_walka()
	var b := Model.new(w.druzyna, pelna.potwory, w.rng.randi())
	b.trudnosc = pelna.trudnosc
	if poprzednia:
		flagi(poprzednia, b)
	w.bitwa = b
	return b

static func nowa(fragment := "", pojedynek := false, ziarno := 155) -> Dictionary:
	var p := Link.dekoduj(fragment)
	if not fragment.is_empty() and p.is_empty():
		return {}
	var w := Wyprawa.new(ziarno)
	# W linku pokój jest wyborem obrazu. Generuj obsadę bez mnożnika głębokości.
	var b: Model
	if pojedynek:
		var h := Jednostka.new(1 if p.is_empty() else p.bohater.id)
		var m := Jednostka.new(5 if p.is_empty() else p.potwor.id)
		w.druzyna.assign([h])
		b = Model.new([h], [m], ziarno)
	else:
		var pelna := w.nowa_walka()
		b = Model.new(w.druzyna, pelna.potwory, ziarno)
		b.trudnosc = pelna.trudnosc
	w.pokoj = p.get("lokacja", 3)
	w.bitwa = b
	b.rozpocznij()
	if not p.is_empty() and b.wczytaj(fragment) != "":
		return {}
	return {"wyprawa":w, "bitwa":b, "ustawienia":p}

## Monotoniczny zegar lokalny dla _ms(), wspólny dla klawiszy, Rytmu, dźwięku i teatru.
## Zmiana tempa i pauza nie przesuwają przebytych klatek. Upływ podawany w µs.
class Zegar extends RefCounted:
	var _od := 0
	var _baza := 0.0
	var _tempo := 1.0

	func start(us: int, tempo := 1.0) -> void:
		_od = us
		_baza = 0.0
		_tempo = clampf(tempo, 0.25, 2.0)

	func ms(us: int) -> float:
		return _baza + maxi(0, us - _od) * _tempo / 1000.0

	func zmien(us: int, tempo: float) -> void:
		_baza = ms(us)
		_od = maxi(_od,us)
		_tempo = 0.0 if tempo == 0 else clampf(tempo, 0.25, 2.0)
