extends "res://skrypty/efekty/augmenty/augment.gd"
## Raz na rundę negatywny stan nałożony na właściciela wraca do tego,
## kto go nałożył. Stan schodzi z właściciela od razu, a napastnik dostaje
## go na początku następnej tury (inaczej koniec jego akcji zdjąłby Ciszę
## czy Ślepotę, zanim zadziała).

var _uzyte := false
var _do_oddania: Array = []   ## {kto, stan, tury}

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if z == "runda_start":
		_uzyte = false
	elif z == "tura_start":
		for d in _do_oddania:
			var kto: Jednostka = d.kto
			if kto.zyje():
				kto.stany[d.stan] = maxi(int(kto.stany.get(d.stan, 0)), int(d.tury))
		_do_oddania.clear()
	elif z == "stan_nalozony" and ctx.cel == wlasciciel and not _uzyte:
		var k: String = ctx.stan
		var kto: Jednostka = ctx.kto
		if not Katalog.stan(k).get("negatywny", false) or not kto.zyje() or kto == wlasciciel:
			return
		_uzyte = true
		_do_oddania.append({"kto": kto, "stan": k, "tury": int(wlasciciel.stany.get(k, 1))})
		wlasciciel.stany.erase(k)
		bitwa_z(ctx).zapisz("%s odczynia %s na: %s" % [wlasciciel.nazwa(), Katalog.stan(k).nazwa, kto.nazwa()], "stan")
