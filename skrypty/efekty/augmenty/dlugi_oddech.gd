extends "res://skrypty/efekty/augmenty/augment.gd"
## Przytrzymanie (drugi gest rzutu) z oceną Perfect daje po czarze
## osłonę: ile + moc × Moc.

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if z == "czar_po" and moj_czar(ctx):
		var oceny: Array = ctx.oceny
		if oceny.size() > 1 and oceny[1] == "perfect":
			ctx.akcja.oslona += bitwa_z(ctx).chron(wlasciciel, "", float(p("ile", 10)) + float(p("moc", 0.25)) * wlasciciel.stat("moc"))
