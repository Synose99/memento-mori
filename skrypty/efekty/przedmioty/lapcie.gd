extends Efekt
## Skrzydlate łapcie: Impet na początku walki.

func reaguj(z: String, _ctx: Dictionary) -> void:
	if z == "walka_start" and wlasciciel.zyje():
		wlasciciel.stany.impet = 1
