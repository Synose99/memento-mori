extends "res://skrypty/efekty/augmenty/augment.gd"
## Czar, który trafił, znaczy cel Znamieniem: do końca jego następnej
## akcji otrzymuje o 15% więcej obrażeń od całej drużyny (Bitwa.ZNAMIE).

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if z == "czar_po" and moj_czar(ctx) and ctx.akcja.trafienia > 0 and ctx.akcja.cel.zyje():
		var cel: Jednostka = ctx.akcja.cel
		cel.stany.znamie = maxi(int(cel.stany.get("znamie", 0)), int(p("tury", 1)))
