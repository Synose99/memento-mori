extends "res://skrypty/efekty/augmenty/augment.gd"
## Czar trafia dodatkowe cele ułamkiem obrażeń każdego kontaktu.
## parametry: udzial (0–1), wybor: "sasiad" (sąsiedzi celu w szyku),
## "najslabszy", "losowy", "zwarcie" (pozostali wrogowie na polach 2–3),
## kopiuj_stan: gdy główny cel dostanie stan czaru, dodatkowe też próbują.

var _akcja: Dictionary = {}
var _cele: Array[Jednostka] = []

func _wybierz(b: Bitwa, cel: Jednostka) -> Array[Jednostka]:
	var inni: Array[Jednostka] = []
	for j in wrogowie_zywi(b):
		if j != cel:
			inni.append(j)
	var w: Array[Jednostka] = []
	if inni.is_empty():
		return w
	match String(p("wybor", "losowy")):
		"sasiad":
			w = b.sasiedzi(cel)
		"zwarcie":
			for j in inni:
				if j.slot >= 2:
					w.append(j)
		"najslabszy":
			var naj: Jednostka = inni[0]
			for j in inni:
				if j.hp < naj.hp:
					naj = j
			w.append(naj)
		_:
			w.append(inni[b.rng.randi() % inni.size()])
	return w

func pokazuje_wariant(ctx: Dictionary) -> bool:
	return not _wybierz(ctx.bitwa, ctx.cel).is_empty()

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if z == "czar_przed" and moj_czar(ctx):
		_akcja = ctx.akcja
		_cele = _wybierz(ctx.bitwa, ctx.cel)
		for j in _cele:
			ctx.dodatkowe_cele.append({"cel": j, "udzial": float(p("udzial", 0.4)), "augment_f01": dane.id})
	elif z == "stan_nalozony" and p("kopiuj_stan", false) and ctx.kto == wlasciciel \
			and is_same(ctx.akcja, _akcja) and ctx.cel == _akcja.get("cel"):
		for j in _cele:
			if j.zyje():
				bitwa_z(ctx).sprobuj_stan(wlasciciel, j, ctx.stan)
