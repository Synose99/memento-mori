extends "res://skrypty/efekty/augmenty/augment.gd"
## Co "co_ile" czar właściciela wraca echem: cel dostaje jeszcze "udzial"
## obrażeń całego czaru.

var licznik := 0

func pokazuje_wariant(_ctx: Dictionary) -> bool:
	return (licznik + 1) % int(p("co_ile", 3)) == 0

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if z == "czar_przed" and moj_czar(ctx):
		licznik += 1
	elif z == "czar_po" and moj_czar(ctx) and licznik % int(p("co_ile", 3)) == 0:
		var cel: Jednostka = ctx.akcja.cel
		if cel.zyje() and ctx.akcja.obrazenia > 0:
			var r := bitwa_z(ctx).zran(cel, roundf(ctx.akcja.obrazenia * float(p("udzial", 0.4))), wlasciciel)
			ctx.akcja.obrazenia += r
			ctx.akcja.stany.append("Echo %d" % roundi(r))
