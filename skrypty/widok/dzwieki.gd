extends "res://skrypty/audio/obrzed_audio.gd"
## Jeden odtwarzacz wyprawy. Pole i zbliżenie korzystają ze wspólnego zegara.
## Mikser należy do gry, dzięki czemu ustawienia są wspólne dla wszystkich ekranów.

func _ready() -> void:
	super()
	ustaw_miks(Ustawienia.miks)

func poczatek_walki(przed: Dictionary) -> void:
	_poza_czarem(przed)

func ustaw_poziom(klucz: String, wartosc: Variant) -> void:
	Ustawienia.miks[klucz] = wartosc
	ustaw_miks(Ustawienia.miks)
	Ustawienia.zapisz()

func opcje(kolumna: VBoxContainer) -> void:
	var nazwy := {"muzyka":"Muzyka", "otoczenie":"Otoczenie", "efekty":"Efekty", "qte":"Gesty QTE"}
	for klucz: String in nazwy:
		var rzad := HBoxContainer.new()
		var tytul := Styl.napis(str(nazwy[klucz]), 22)
		tytul.custom_minimum_size.x = 160.0
		rzad.add_child(tytul)
		var suwak := HSlider.new()
		suwak.max_value = 1.0
		suwak.step = 0.01
		suwak.value = float(Ustawienia.miks[klucz])
		suwak.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		suwak.custom_minimum_size.y = 30.0
		suwak.tooltip_text = str(nazwy[klucz])
		rzad.add_child(suwak)
		var procent := Styl.napis("%d%%" % roundi(suwak.value * 100), 18)
		procent.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		procent.custom_minimum_size.x = 62.0
		rzad.add_child(procent)
		suwak.value_changed.connect(func(x: float) -> void:
			procent.text = "%d%%" % roundi(x * 100)
			ustaw_poziom(klucz, x))
		kolumna.add_child(rzad)
	var filtr := CheckBox.new()
	filtr.text = "Złagodź ostre dźwięki"
	filtr.button_pressed = bool(Ustawienia.miks.lagodna_gora)
	filtr.toggled.connect(func(on: bool) -> void: ustaw_poziom("lagodna_gora", on))
	kolumna.add_child(filtr)
