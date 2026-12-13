extends "res://skrypty/efekty/augmenty/augment.gd"
## Osłona z czaru trafia też do sojuszników.
## parametry: udzial (0–1), komu: "sasiedzi" (w szyku), "druzyna" (wszyscy
## poza właścicielem), "najranniejszy"; stan: "" albo "odbicie".

func _komu(b: Bitwa) -> Array[Jednostka]:
	var w: Array[Jednostka] = []
	match String(p("komu", "sasiedzi")):
		"druzyna":
			for j in sojusznicy_zywi(b):
				if j != wlasciciel:
					w.append(j)
		"najranniejszy":
			var j := najranniejszy(b)
			if j != null:
				w.append(j)
		_:
			w = b.sasiedzi(wlasciciel)
	return w

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if z == "kontakt_po" and moj_czar(ctx) and float(ctx.wynik.oslona) > 0:
		var b := bitwa_z(ctx)
		for j in _komu(b):
			b.chron(j, String(p("stan", "")), float(ctx.wynik.oslona) * float(p("udzial", 0.5)))
