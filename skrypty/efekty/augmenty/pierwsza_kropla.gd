extends "res://skrypty/efekty/augmenty/augment.gd"
## Gdy pierwsze stuknięcie rzutu ma ocenę Perfect, pierwszy kontakt czaru
## trafia krytycznie.

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if z == "kontakt_przed" and moj_czar(ctx) and ctx.i == 0:
		var oceny: Array = ctx.akcja.get("oceny", [])
		if not oceny.is_empty() and oceny[0] == "perfect":
			ctx.szansa_kryt = 100.0
