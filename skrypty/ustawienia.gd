extends Node
## Ustawienia gracza zapisywane w user://ustawienia.cfg.
const PLIK := "user://ustawienia.cfg"
var glosnosc := 0.8
var pelny_ekran := false
var jakosc_lekka := false
var szybkosc_wrogow := 1.0
var pomoc_rytmu := true

func _ready() -> void:
	var c := ConfigFile.new()
	if c.load(PLIK) == OK:
		glosnosc = c.get_value("dzwiek", "glosnosc", glosnosc)
		pelny_ekran = c.get_value("obraz", "pelny_ekran", pelny_ekran)
		jakosc_lekka = c.get_value("obraz", "jakosc_lekka", jakosc_lekka)
		pomoc_rytmu = c.get_value("gra", "pomoc_rytmu", pomoc_rytmu)
	zastosuj()

func zastosuj() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(glosnosc, 0.0001)))
	if not DisplayServer.get_name() == "headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if pelny_ekran else DisplayServer.WINDOW_MODE_WINDOWED)

func zapisz() -> void:
	var c := ConfigFile.new()
	c.set_value("dzwiek", "glosnosc", glosnosc)
	c.set_value("obraz", "pelny_ekran", pelny_ekran)
	c.set_value("obraz", "jakosc_lekka", jakosc_lekka)
	c.set_value("gra", "pomoc_rytmu", pomoc_rytmu)
	c.save(PLIK)
	zastosuj()
