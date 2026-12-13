extends "res://skrypty/efekty/augmenty/augment.gd"
## Straż w szyku: gdy wróg trafia sojusznika na polu dystansowym (0–1),
## właściciel przejmuje część ciosu (udzial) na siebie, po swoim pancerzu.

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if z != "kontakt_cel" or not wlasciciel.zyje():
		return
	var cel: Jednostka = ctx.cel
	if cel == wlasciciel or cel.slot > 1 or cel.strona != wlasciciel.strona or float(ctx.obrazenia) <= 0:
		return
	var przejete := roundf(float(ctx.obrazenia) * float(p("udzial", 0.35)))
	ctx.obrazenia = float(ctx.obrazenia) - przejete
	var po_pancerzu := roundf(przejete * 100.0 / (100.0 + maxf(wlasciciel.stat("pancerz"), 0.0)))
	bitwa_z(ctx).zran(wlasciciel, po_pancerzu, ctx.kto)
