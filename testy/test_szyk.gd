extends "res://testy/przypadek.gd"

func test_role_zajmuja_wlasciwe_pola() -> void:
	var b := walka()
	for j in b.wszyscy():
		if j.rola == "dystans":
			sprawdz(j.slot in [0, 1], "%s dystans na polu %d" % [j.nazwa(), j.slot])
		else:
			sprawdz(j.slot in [2, 3], "%s zwarcie na polu %d" % [j.nazwa(), j.slot])

func test_zwarcie_celuje_tylko_blisko() -> void:
	var b := walka()
	var bartnik := jednostka(b, 3)
	for c in b.cele(bartnik):
		sprawdz(c.slot >= 2, "zwarcie sięga %s na polu %d" % [c.nazwa(), c.slot])
	sprawdz(b.cele(bartnik).size() == 2, "zwarcie ma 2 cele")

func test_dystans_celuje_we_wszystkich() -> void:
	var b := walka()
	sprawdz(b.cele(jednostka(b, 2)).size() == 4, "dystans ma 4 cele")

func test_pusty_front_odslania_tyl() -> void:
	var b := walka()
	jednostka(b, 5).hp = 0
	jednostka(b, 6).hp = 0
	var c := b.cele(jednostka(b, 4))
	sprawdz(c.size() == 2 and c[0].rola == "dystans", "po upadku frontu zwarcie sięga tyłu")
