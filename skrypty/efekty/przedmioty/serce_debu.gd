extends Efekt
## Serce dębu Peruna: raz na walkę ocala przed śmiercią i daje osłonę.

var uzyte := false

func reaguj(z: String, ctx: Dictionary) -> void:
	if z == "walka_start":
		uzyte = false
	elif z == "smierc" and ctx.kto == wlasciciel and not uzyte and not ctx.ocal:
		uzyte = true
		ctx.ocal = true
		wlasciciel.hp = 1.0
		ctx.bitwa.chron(wlasciciel, "", wlasciciel.stat("zycie") * float(dane.get("oslona", 0.3)))
		ctx.bitwa.zapisz(wlasciciel.nazwa() + " · " + String(dane.nazwa) + " ocala od śmierci", "przedmiot")
