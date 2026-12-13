extends "res://skrypty/efekty/augmenty/augment.gd"
## Czar zadaje więcej, im mniej zdrowia ma właściciel: +1% za każdy 1%
## brakującego zdrowia, najwyżej "najwiecej".

func pokazuje_wariant(_ctx: Dictionary) -> bool:
	return wlasciciel.procent_zycia() < 0.75

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if z == "czar_przed" and moj_czar(ctx):
		ctx.mnoznik *= 1.0 + minf(float(p("najwiecej", 0.6)), 1.0 - wlasciciel.procent_zycia())
