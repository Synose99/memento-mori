extends "res://skrypty/efekty/augmenty/augment.gd"
## Cios, który zabierze co najmniej "prog" zdrowia jednym kontaktem,
## daje osłonę ile + procent × Zdrowie (raz na atak).

var _ostatni: Dictionary = {}

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if z != "trafiony" or ctx.cel != wlasciciel or is_same(ctx.akcja, _ostatni):
		return
	var max_hp: float = wlasciciel.stat("zycie")
	if float(ctx.wynik.obrazenia) >= max_hp * float(p("prog", 0.1)):
		_ostatni = ctx.akcja
		bitwa_z(ctx).chron(wlasciciel, "", float(p("ile", 10)) + max_hp * float(p("procent", 0.05)))
