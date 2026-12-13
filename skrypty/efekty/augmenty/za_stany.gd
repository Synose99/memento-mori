extends "res://skrypty/efekty/augmenty/augment.gd"
## Czar zadaje więcej za każdy negatywny stan na celu (rany też się liczą).
## parametry: za_stan (ułamek), najwiecej (liczba stanów).

func pokazuje_wariant(ctx: Dictionary) -> bool:
	return not ctx.cel.negatywne_stany().is_empty()

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if z == "czar_przed" and moj_czar(ctx):
		var n := mini(ctx.cel.negatywne_stany().size(), int(p("najwiecej", 4)))
		ctx.mnoznik *= 1.0 + float(p("za_stan", 0.2)) * n
