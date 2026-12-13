extends "res://skrypty/efekty/augmenty/augment.gd"
## Stan nałożony czarem rozlewa się na sąsiadów celu w szyku (każdy rzuca
## na Opór). parametry: warunek: "" albo "przytrzymanie" (drugi gest rzutu,
## przytrzymanie, musi mieć ocenę Perfect).

func pokazuje_wariant(ctx: Dictionary) -> bool:
	return true

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if z != "stan_nalozony" or ctx.kto != wlasciciel or ctx.akcja.is_empty():
		return
	if not moj_czar(ctx) or ctx.stan != ctx.akcja.czar.stan:
		return
	if String(p("warunek", "")) == "przytrzymanie":
		var oceny: Array = ctx.akcja.get("oceny", [])
		if oceny.size() < 2 or oceny[1] != "perfect":
			return
	var b := bitwa_z(ctx)
	ctx.akcja.sasiedzi_f01 = []
	for s in b.sasiedzi(ctx.cel):
		if b.sprobuj_stan(wlasciciel, s, ctx.stan):
			ctx.akcja.sasiedzi_f01.append(s.get_instance_id())
			ctx.akcja.stany.append(Katalog.stan(ctx.stan).nazwa + " · " + s.nazwa())
