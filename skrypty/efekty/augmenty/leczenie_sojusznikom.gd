extends "res://skrypty/efekty/augmenty/augment.gd"
## Leczenie z czaru trafia też do sojuszników.
## parametry: udzial (0–1), komu: "sasiedzi" (w szyku) albo "najranniejszy".

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if z == "kontakt_po" and moj_czar(ctx) and float(ctx.wynik.leczenie) > 0:
		var b := bitwa_z(ctx)
		var komu: Array[Jednostka] = b.sasiedzi(wlasciciel)
		if String(p("komu", "sasiedzi")) == "najranniejszy":
			komu = []
			var j := najranniejszy(b)
			if j != null:
				komu.append(j)
		for j in komu:
			b.lecz(j, wlasciciel, float(ctx.wynik.leczenie) * float(p("udzial", 0.5)))
