extends "res://skrypty/efekty/augmenty/augment.gd"
## Po czarze cel poniżej progu zdrowia ginie. Zabicie tym czarem oddaje
## skupienie. parametry: prog (0–1), skupienie.

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if z != "czar_po" or not moj_czar(ctx):
		return
	var cel: Jednostka = ctx.akcja.cel
	var b := bitwa_z(ctx)
	if cel.zyje() and cel.procent_zycia() < float(p("prog", 0.15)):
		b.zran(cel, cel.hp + cel.oslona + 1.0, wlasciciel)
		ctx.akcja.wariant.egzekucja = not cel.zyje()
		b.zapisz("%s dopala duszę: %s" % [wlasciciel.nazwa(), cel.nazwa()], "czar")
	if not cel.zyje():
		dodaj_skupienie(float(p("skupienie", 3)))
