extends Efekt
## Złoto z przedmiotu (Sakwa skarbnika, Pióro Raroga): za wygraną walkę
## ("za_wygrana") i za zabicie przez nosiciela ("za_zabicie"). Trafia do
## bitwa.lup, które Wyprawa dolicza po wygranej.

var wyplacone_w = null  ## bitwa, w której już doliczono wygraną

func reaguj(z: String, ctx: Dictionary) -> void:
	if z == "zabicie" and ctx.kto == wlasciciel:
		ctx.bitwa.lup += int(dane.get("za_zabicie", 0))
	elif z == "walka_koniec" and ctx.wygrana and wyplacone_w != ctx.bitwa:
		wyplacone_w = ctx.bitwa
		ctx.bitwa.lup += int(dane.get("za_wygrana", 0))
