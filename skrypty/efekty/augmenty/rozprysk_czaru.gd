extends "res://skrypty/efekty/augmenty/augment.gd"
## Część obrażeń każdego kontaktu spada na sąsiadów celu w szyku.
## parametry: udzial (stały ułamek), za_serie (ułamek za każdy poziom Serii).

func pokazuje_wariant(_ctx: Dictionary) -> bool:
	return float(p("udzial", 0.0)) > 0 or wlasciciel.seria > 0

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if z != "kontakt_po" or not moj_czar(ctx):
		return
	var obr := float(ctx.wynik.obrazenia)
	var czesc: float = float(p("udzial", 0.0)) + float(p("za_serie", 0.0)) * wlasciciel.seria
	if obr <= 0 or czesc <= 0:
		return
	var b := bitwa_z(ctx)
	for s in b.sasiedzi(ctx.cel):
		var r := b.zran(s, roundf(obr * czesc), wlasciciel)
		ctx.wynik.rozprysk += r
		ctx.akcja.obrazenia += r
