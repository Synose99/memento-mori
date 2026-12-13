extends "res://skrypty/efekty/uzycie.gd"
## Żywa woda: wskrzesza poległego sojusznika.

func cel_dozwolony(bitwa, cel) -> bool:
	return cel != null and not cel.zyje() and bitwa.sojusznicy(wlasciciel).has(cel)

func uzyj(_bitwa, cel) -> String:
	cel.stany.clear()
	cel.oslona = 0
	cel.odbicie = 0
	cel.hp = maxf(1.0, roundf(cel.stat("zycie") * float(dane.get("wskrzesza", 0.3))))
	return "%s wraca do walki (%d HP)" % [cel.nazwa(), roundi(cel.hp)]
