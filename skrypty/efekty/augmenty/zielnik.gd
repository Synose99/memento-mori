extends "res://skrypty/efekty/augmenty/augment.gd"
## Każdy Perfect w czarach właściciela daje kroplę (najwyżej "krople").
## Przy pełnym zielniku następny czar zużywa krople: mocniejszy o "mnoznik"
## i leczy całą drużynę o "leczy" + Moc leczenia.

var krople := 0
var _pelny := false

func pokazuje_wariant(_ctx: Dictionary) -> bool:
	return krople >= int(p("krople", 8))

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if not moj_czar(ctx):
		return
	if z == "czar_przed":
		_pelny = krople >= int(p("krople", 8))
		if _pelny:
			ctx.mnoznik *= float(p("mnoznik", 1.5))
	elif z == "czar_po":
		if _pelny:
			var b := bitwa_z(ctx)
			for j in sojusznicy_zywi(b):
				ctx.akcja.leczenie += b.lecz(j, wlasciciel, float(p("leczy", 12)) + wlasciciel.stat("leczenie"))
			krople = 0
			_pelny = false
		krople = mini(int(p("krople", 8)), krople + ile_perfect(ctx.oceny))
