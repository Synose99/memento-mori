extends "res://skrypty/efekty/augmenty/augment.gd"
## Czary są mocniejsze o "za_sasiada" za każdego żywego sąsiada w szyku.

func pokazuje_wariant(ctx: Dictionary) -> bool:
	return not bitwa_z(ctx).sasiedzi(wlasciciel).is_empty()

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if z == "czar_przed" and moj_czar(ctx):
		ctx.mnoznik *= 1.0 + float(p("za_sasiada", 0.08)) * bitwa_z(ctx).sasiedzi(wlasciciel).size()
