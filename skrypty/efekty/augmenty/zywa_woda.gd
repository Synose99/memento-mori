extends "res://skrypty/efekty/augmenty/augment.gd"
## Raz na walkę zamiast paść właściciel wraca z "procent" zdrowia
## i zrzuca negatywne stany.

var _uzyte := false

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if z == "walka_start":
		_uzyte = false
	elif z == "smierc" and ctx.kto == wlasciciel and not _uzyte:
		_uzyte = true
		ctx.ocal = true
		wlasciciel.hp = roundf(wlasciciel.stat("zycie") * float(p("procent", 0.3)))
		for k in wlasciciel.negatywne_stany():
			wlasciciel.stany.erase(k)
		wlasciciel.rany.clear()
		bitwa_z(ctx).zapisz(wlasciciel.nazwa() + " pije żywą wodę", "stan")
