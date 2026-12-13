extends "res://skrypty/efekty/augmenty/augment.gd"
## Zabicie wroga oddaje skupienie i skraca odnowienia wszystkich czarów.

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if z == "zabicie" and ctx.kto == wlasciciel:
		dodaj_skupienie(float(p("skupienie", 3)))
		for nr in wlasciciel.odnowienia.keys():
			wlasciciel.odnowienia[nr] = maxi(0, wlasciciel.odnowienia[nr] - int(p("odnowienie", 1)))
