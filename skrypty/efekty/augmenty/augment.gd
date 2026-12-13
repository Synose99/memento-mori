extends Efekt
## Wspólna baza augmentów. Pola wpisu w dane/augmenty.json:
##  "czary": id czarów, które augment zmienia. Pusta lista: wszystkie czary
##           bohatera z pola "dla" (albo właściciela, gdy "dla" = 0).
##  "parametry": liczby do strojenia bez zmiany kodu.
##  "wariant": wygląd zmienionego czaru (pigment, skala, echo, nazwa,
##           animacja). Trafia do ctx.wariant w zdarzeniu czar_przed.
## Podklasy nadpisują zdarzenie() zamiast reaguj().

func p(klucz: String, domyslna: Variant = 0.0) -> Variant:
	return dane.get("parametry", {}).get(klucz, domyslna)

func dotyczy(czar: Dictionary) -> bool:
	var lista: Array = dane.get("czary", [])
	if not lista.is_empty():
		return czar.get("id", "") in lista
	var dla := int(dane.get("dla", 0))
	return dla == 0 or int(czar.get("kto", 0)) == dla

## Czy zdarzenie dotyczy czaru właściciela objętego augmentem.
func moj_czar(ctx: Dictionary) -> bool:
	if ctx.get("kto") != wlasciciel:
		return false
	var akcja: Dictionary = ctx.get("akcja", {})
	return akcja.get("atak", false) and dotyczy(akcja.get("czar", {}))

func reaguj(z: String, ctx: Dictionary) -> void:
	if z == "czar_przed" and moj_czar(ctx) and dane.has("wariant") and pokazuje_wariant(ctx):
		nadaj_wariant(ctx.wariant)
	zdarzenie(z, ctx)

## Podklasy: reakcja na zdarzenie.
func zdarzenie(_z: String, _ctx: Dictionary) -> void:
	pass

## Podklasy: czy ten rzut wygląda inaczej (np. tylko gdy ładunek jest pełny).
func pokazuje_wariant(_ctx: Dictionary) -> bool:
	return true

## Kilka augmentów na jednym czarze: ostatni pigment wygrywa, skala bierze
## największą, echo sumuje się, nazwy łączą się kropką.
func nadaj_wariant(w: Dictionary) -> void:
	var d: Dictionary = dane.wariant
	if d.has("pigment"):
		w.pigment = Color(String(d.pigment))
	if d.has("skala"):
		w.skala = clampf(maxf(float(w.get("skala", 1.0)), float(d.skala)), 0.5, 2.0)
	if d.get("echo", false):
		w.echo = true
	if d.has("nazwa"):
		w.nazwa = String(d.nazwa) if not w.has("nazwa") else String(w.nazwa) + " · " + String(d.nazwa)
	if d.has("animacja") and ResourceLoader.exists(String(d.animacja)):
		w.animacja = d.animacja
	if not w.has("augmenty"):
		w.augmenty = []
	w.augmenty.append(dane.get("id", ""))

# ---------------------------------------------------------- pomocnicze

func bitwa_z(ctx: Dictionary) -> Bitwa:
	return ctx.bitwa

func wrogowie_zywi(b: Bitwa) -> Array[Jednostka]:
	return b.zywi(b.wrogowie(wlasciciel))

func sojusznicy_zywi(b: Bitwa) -> Array[Jednostka]:
	return b.zywi(b.sojusznicy(wlasciciel))

## Sojusznik z najmniejszym procentem zdrowia (bez właściciela, jeśli bez_siebie).
func najranniejszy(b: Bitwa, bez_siebie := true) -> Jednostka:
	var naj: Jednostka = null
	for j in sojusznicy_zywi(b):
		if bez_siebie and j == wlasciciel:
			continue
		if naj == null or j.procent_zycia() < naj.procent_zycia():
			naj = j
	return naj

func ile_perfect(oceny: Array) -> int:
	var n := 0
	for o in oceny:
		if o == "perfect":
			n += 1
	return n

func dodaj_skupienie(ile: float) -> void:
	wlasciciel.sk = minf(wlasciciel.stat("skupienie"), wlasciciel.sk + ile)
