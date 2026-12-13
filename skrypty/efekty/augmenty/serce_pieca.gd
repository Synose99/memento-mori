extends "res://skrypty/efekty/augmenty/augment.gd"
## Osłona, którą właściciel traci od ciosów, ładuje piec (najwyżej
## "najwiecej"). Czar przy ładunku od "prog" uwalnia żar: dodatkowe
## obrażenia celu równe ładunkowi, z pominięciem pancerza.

var zar := 0.0

func pokazuje_wariant(_ctx: Dictionary) -> bool:
	return zar >= float(p("prog", 20))

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if z == "kontakt_cel" and ctx.cel == wlasciciel:
		zar = minf(float(p("najwiecej", 80)), zar + minf(wlasciciel.oslona, float(ctx.obrazenia)))
	elif z == "czar_po" and moj_czar(ctx) and zar >= float(p("prog", 20)) and ctx.akcja.cel.zyje():
		var r := bitwa_z(ctx).zran(ctx.akcja.cel, roundf(zar), wlasciciel)
		ctx.akcja.obrazenia += r
		ctx.akcja.stany.append("Serce pieca %d" % roundi(r))
		zar = 0.0
