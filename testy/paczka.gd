extends SceneTree
## Zewnętrzna próba eksportu. Uruchamiaj z --main-pack "Memento Mori.exe".
## Ścieżki do obrazów, nagrań i efektów składane w grze są dynamiczne.
var bledy := 0

func _init() -> void:
	_probuj.call_deferred()

func _ma(istnieje: bool, sciezka: String) -> void:
	if not istnieje:
		bledy += 1
		push_error("Paczka · " + sciezka)

func _probuj() -> void:
	Katalog.wczytaj()
	var bank = load("res://skrypty/audio/bank.gd")
	var aktor = load("res://teatr/obsada/aktor.gd")
	_ma(not ResourceLoader.exists("res://testy/uruchom.gd"), "scenariusze testowe trafiły do gry")
	for dane in bank.ZASOBY.values():
		var t: AudioStream = load(dane[0])
		_ma(t != null and t.get_length() > 0., dane[0])
	for typ in ["przedmioty","augmenty"]:
		var lista: Dictionary = Katalog.przedmioty if typ == "przedmioty" else Katalog.augmenty
		for d in lista.values():
			_ma(Styl.ikona(d.ikona) != null, d.ikona)
			if not d.get("skrypt","").is_empty():
				_ma(ResourceLoader.exists(d.skrypt), d.skrypt)
	for nr in range(1,11):
		var plik := "res://zasoby/tla/%02d.webp" % nr
		_ma(ResourceLoader.exists(plik), plik)
	for nr in range(1,6):
		var plik := "res://zasoby/szlak/gesty_%d.webp" % nr
		_ma(ResourceLoader.exists(plik), plik)
	for nr in range(1,9):
		var a = aktor.new()
		a.ustaw(nr,500,true)
		_ma(a._liczba == 96 and not a._osie_skory.is_empty(), "Siatka IV %d" % nr)
		for c: Dictionary in Katalog.czary_postaci(nr):
			a.poza(c,c.t[3],true,1.0)
			_ma(a.punkt("dlon").is_finite() and a._klip.size() == 578*96*8, c.id)
		_ma(Styl.portret(nr, 180) != null, "portret %d" % nr)
		a.free()
	# Załaduj cały widok z shaderami i HUD-em oraz pierwszy pokój.
	var gra = load("res://sceny/gra.tscn").instantiate()
	root.add_child(gra)
	await process_frame
	gra.nowa_wyprawa()
	await process_frame
	_ma(gra.ekran.pole.aktorzy.size() == 8, "szyk")
	gra.ekran.przerwij()
	gra.dzwieki.reset()
	await create_timer(.25).timeout
	gra.queue_free()
	await process_frame
	print("PACZKA: %d nagrań, %d czarów, %d rzeczy, %d darów, błędne: %d" % [bank.ZASOBY.size(),Katalog.czary.size(),Katalog.przedmioty.size(),Katalog.augmenty.size(),bledy])
	quit(1 if bledy else 0)
