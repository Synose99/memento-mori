extends "res://skrypty/efekty/augmenty/augment.gd"
## Czysty rzut (cztery Perfect) zeruje odnowienie czaru i zwraca połowę
## jego kosztu.

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if z == "czar_po" and moj_czar(ctx) and ctx.oceny.size() == 4 and ile_perfect(ctx.oceny) == 4:
		wlasciciel.odnowienia[ctx.akcja.nr] = 0
		dodaj_skupienie(ceilf(float(ctx.akcja.czar.koszt) * float(p("zwrot", 0.5))))
