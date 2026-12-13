extends "res://skrypty/efekty/augmenty/augment.gd"
## Pierwszy kontakt czaru zabiera celowi osłonę (najwyżej "najwiecej")
## i przelewa ją na właściciela.

func pokazuje_wariant(ctx: Dictionary) -> bool:
	return ctx.cel.oslona > 0

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if z == "kontakt_przed" and moj_czar(ctx) and ctx.i == 0 and ctx.cel.oslona > 0:
		var cel: Jednostka = ctx.cel
		var ile := minf(cel.oslona, float(p("najwiecej", 40)))
		cel.oslona -= ile
		cel.odbicie = minf(cel.odbicie, cel.oslona)
		bitwa_z(ctx).chron(wlasciciel, "", ile)
