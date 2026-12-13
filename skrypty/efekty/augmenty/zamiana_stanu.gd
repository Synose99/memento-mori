extends "res://skrypty/efekty/augmenty/augment.gd"
## Gdy cel ma już stan "jesli", czar nakłada zamiast swojego stan "na"
## i zadaje więcej (mnoznik).

func pokazuje_wariant(ctx: Dictionary) -> bool:
	return ctx.cel.stany.has(String(p("jesli", "wiezy")))

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if z == "czar_przed" and moj_czar(ctx) and pokazuje_wariant(ctx):
		ctx.stan = String(p("na", "paraliz"))
		ctx.mnoznik *= float(p("mnoznik", 1.3))
