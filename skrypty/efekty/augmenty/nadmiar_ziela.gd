extends "res://skrypty/efekty/augmenty/augment.gd"
## Leczenie od właściciela ponad pełne zdrowie celu zamienia się w osłonę
## (udzial nadwyżki).

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if z != "leczenie" or ctx.kto != wlasciciel:
		return
	var cel: Jednostka = ctx.cel
	var nadmiar := float(ctx.ile) - (cel.stat("zycie") - cel.hp)
	if nadmiar > 0:
		bitwa_z(ctx).chron(cel, "", nadmiar * float(p("udzial", 0.6)))
