extends Node
## Ustawienia gracza zapisywane w user://ustawienia.cfg.
const PLIK := "user://ustawienia.cfg"
var glosnosc := 0.8
var miks := {"muzyka": 0.76, "otoczenie": 0.85, "efekty": 0.92, "qte": 1.0, "lagodna_gora": false}
var pelny_ekran := false
var jakosc_lekka := false
var stale_znaki := false
var ogranicz_ruch := false
var tempo_rytualow := 1.0
var pomoc_rytmu := true

func _ready() -> void:
	var c := ConfigFile.new()
	if c.load(PLIK) == OK:
		glosnosc = c.get_value("dzwiek", "glosnosc", glosnosc)
		for klucz: String in miks:
			miks[klucz] = c.get_value("dzwiek", klucz, miks[klucz])
		pelny_ekran = c.get_value("obraz", "pelny_ekran", pelny_ekran)
		jakosc_lekka = c.get_value("obraz", "jakosc_lekka", jakosc_lekka)
		stale_znaki = c.get_value("gra", "stale_znaki", stale_znaki)
		ogranicz_ruch = c.get_value("obraz", "ogranicz_ruch", ogranicz_ruch)
		pomoc_rytmu = c.get_value("gra", "pomoc_rytmu", pomoc_rytmu)
		tempo_rytualow = clampf(c.get_value("gra", "tempo_rytualow", 1.0), .5, 2.0)
	zastosuj()

func zastosuj() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(glosnosc, 0.0001)))
	if not DisplayServer.get_name() == "headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if pelny_ekran else DisplayServer.WINDOW_MODE_WINDOWED)

func zapisz() -> void:
	var c := ConfigFile.new()
	c.set_value("dzwiek", "glosnosc", glosnosc)
	for klucz: String in miks:
		c.set_value("dzwiek", klucz, miks[klucz])
	c.set_value("obraz", "pelny_ekran", pelny_ekran)
	c.set_value("obraz", "jakosc_lekka", jakosc_lekka)
	c.set_value("gra", "stale_znaki", stale_znaki)
	c.set_value("obraz", "ogranicz_ruch", ogranicz_ruch)
	c.set_value("gra", "pomoc_rytmu", pomoc_rytmu)
	c.set_value("gra", "tempo_rytualow", tempo_rytualow)
	c.save(PLIK)
	zastosuj()
