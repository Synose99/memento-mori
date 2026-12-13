extends "res://skrypty/efekty/augmenty/augment.gd"
## Trzy Perfect w obronie (czarem obronnym albo unikiem) zwracają
## napastnikowi ile + moc × Moc obrażeń.

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if z == "obrona_po" and ctx.cel == wlasciciel and ile_perfect(ctx.oceny) >= 3 and ctx.kto.zyje():
		var r := bitwa_z(ctx).zran(ctx.kto, float(p("ile", 10)) + float(p("moc", 0.3)) * wlasciciel.stat("moc"), wlasciciel)
		ctx.akcja.kontry += r
