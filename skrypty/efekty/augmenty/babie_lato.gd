extends "res://skrypty/efekty/augmenty/augment.gd"
## Każdy stan nakładany czarem trwa o "tury" dłużej.

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if z == "czar_przed" and moj_czar(ctx):
		ctx.stan_tury = int(ctx.stan_tury) + int(p("tury", 1))
