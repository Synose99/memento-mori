extends SceneTree
## Próba rzeczywistej sceny, nie atrapy HUD. Po -- można podać
## --kadry=C:/... dla plansz GL. W trybie headless sprawdza ten sam przebieg.
var gra
var bledy: Array[String] = []
var kadry := ""
var liczba := 0

func _init() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--kadry=") and DisplayServer.get_name() != "headless":
			kadry = arg.trim_prefix("--kadry=")
			DirAccess.make_dir_recursive_absolute(kadry)
	_start.call_deferred()

func sprawdz(warunek: bool, opis: String) -> void:
	liczba += 1
	if not warunek:
		bledy.append(opis)
		push_error(opis)

func kadr(nazwa: String, czas := 0.24) -> void:
	await create_timer(czas).timeout
	if kadry:
		await RenderingServer.frame_post_draw
		var plik := kadry.path_join(nazwa + ".png")
		sprawdz(root.get_texture().get_image().save_png(plik) == OK, "Zapis " + nazwa)

func klawisz(kod: Key) -> void:
	for on in [true, false]:
		var e := InputEventKey.new()
		e.physical_keycode = kod
		e.keycode = kod
		e.pressed = on
		root.push_input(e, true)
	await process_frame

func klik(p: Vector2) -> void:
	var ruch := InputEventMouseMotion.new()
	ruch.position = p
	root.push_input(ruch, true)
	for on in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = p
		e.pressed = on
		root.push_input(e, true)
	await process_frame

func stan(nazwa: String, limit := 8.0) -> void:
	var do_us := Time.get_ticks_usec() + int(limit * 1000000)
	while gra.ekran and gra.ekran.stan != nazwa and Time.get_ticks_usec() < do_us:
		await process_frame
	sprawdz(gra.ekran != null and gra.ekran.stan == nazwa, "Oczekiwany stan: " + nazwa)

func _start() -> void:
	gra = load("res://sceny/gra.tscn").instantiate()
	root.add_child(gra)
	await kadr("01-menu", .8)
	gra.ustawienia()
	await kadr("02-opcje")
	await klawisz(KEY_ESCAPE)
	gra.jak_grac()
	await kadr("03-pomoc")
	await klawisz(KEY_4)
	for i in 3:
		await klawisz(KEY_RIGHT)
	await kadr("03b-wyrzut")
	await klik(Vector2(541, 839))
	await stan("wybor_celu")
	sprawdz(gra.w_probie() and gra.ekran.aktywny.id == 4 and gra.ekran.wybrany_nr == 4, "Trening wybranego czaru")
	await klawisz(KEY_F2)
	gra.okno.get_child(0)._wybierz("wyjdz")
	await klawisz(KEY_ESCAPE)
	# Własny, deterministyczny start. Żadnych zapisów w profilu użytkownika.
	gra.wyprawa = Wyprawa.new(831)
	var w: Wyprawa = gra.wyprawa
	w.zloto = 800
	var j := w.druzyna[0]
	j.baza.szybkosc = 99
	j.baza.zryw = 100
	j.dodaj_przedmiot(Katalog.przedmioty.garsc_popiolu)
	j.dodaj_augment(Katalog.augmenty.rozsiew_paproci)
	gra.walka()
	await stan("wybor_czaru")
	sprawdz(gra.ekran.aktywny == j, "Rozpoczyna Szeptucha")
	await kadr("04-walka", .55)
	await klawisz(KEY_TAB)
	sprawdz(gra.ekran.hud.karta.visible, "Karta przez Tab")
	await kadr("05-karta")
	await klawisz(KEY_ESCAPE)
	await klawisz(KEY_L)
	sprawdz(gra.ekran.hud.dziennik.visible, "Dziennik przez L")
	await kadr("06-dziennik")
	await klawisz(KEY_ESCAPE)
	await klawisz(KEY_Z)
	sprawdz(gra.ekran.stan == "wybor_celu", "Wybór celu przedmiotu")
	await klawisz(KEY_ENTER)
	sprawdz(j.przedmioty[0].ladunki == 1 and gra.ekran.stan == "wybor_czaru", "Użycie rzeczy bez utraty tury")
	await klik(Vector2(551, 780))
	sprawdz(gra.ekran.stan == "wybor_celu", "Karta reaguje na klik")
	await klawisz(KEY_RIGHT)
	await kadr("07-cel")
	await klawisz(KEY_ESCAPE)
	sprawdz(gra.ekran.stan == "wybor_czaru" and gra.okno == null, "Esc anuluje cel")
	await klawisz(KEY_ESCAPE)
	sprawdz(gra.ekran._zamrozony, "Pauza")
	await kadr("08-pauza")
	await klawisz(KEY_ESCAPE)
	var los := w.rng.state
	var hp := j.hp
	await klawisz(KEY_F2)
	var ed = gra.okno.get_child(0)
	ed._liczby.hp.value = 55
	sprawdz(j.hp == hp and ed.model.osoba(1).hp == 55, "Izolacja szkicu")
	ed._zmien_karte(1)
	await kadr("09-stany")
	ed._zmien_karte(2)
	await kadr("10-przedmioty")
	ed._zmien_karte(3)
	await kadr("11-augmenty")
	ed._zmien_pokoj(6)
	ed._zmien_ture(5)
	ed.wybrany_czar = 1
	ed.cel = 4
	ed.petla = true
	ed.model.tempo = 2.0
	ed.model.pomiary = true
	ed.model.ocena = "perfect"
	ed._rysuj()
	await kadr("12-proba")
	ed._wybierz("walka")
	await stan("wybor_obrony")
	sprawdz(gra.ekran.akcja.cel.id == 4 and gra.ekran.akcja.kto.id == 5 and gra.ekran.akcja.nr == 1, "Wymuszenie wroga i celu")
	await kadr("13-obrona")
	await klawisz(KEY_Q)
	await stan("zblizenie")
	await create_timer(.32).timeout
	await klawisz(KEY_ESCAPE)
	var ms: float = gra.ekran._ms()
	await create_timer(.28).timeout
	sprawdz(gra.dzwieki._pauza and is_equal_approx(gra.ekran._ms(), ms), "Zatrzymanie zegara i audio")
	await klawisz(KEY_ESCAPE)
	await kadr("14-zblizenie", 1.3)
	await stan("przejscie")
	sprawdz(gra.ekran.akcja.widziane == 3 and gra.ekran.bitwa.licznik.perfect == 3, "Jedna ocena na kontakt po pauzie")
	await stan("wybor_obrony")
	await klawisz(KEY_F2)
	ed = gra.okno.get_child(0)
	ed._wybierz("augment")
	await kadr("15-dary")
	sprawdz(gra.strona == "augment", "Skok do darów")
	var dary: int = gra.wyprawa.wybrane_augmenty.size()
	await klik(Vector2(747,723))
	sprawdz(gra.strona == "sklep" and gra.wyprawa.wybrane_augmenty.size() == dary+1, "Wybór daru")
	await kadr("16-sklep")
	var przedmioty: int = gra.wyprawa.druzyna[0].przedmioty.size()
	var zloto: int = gra.wyprawa.zloto
	await klik(Vector2(608,334))
	await klik(Vector2(1318,712))
	sprawdz(gra.wyprawa.zloto < zloto and gra.wyprawa.druzyna[0].przedmioty.size() == przedmioty + 1, "Zakup")
	var cena: int = zloto - gra.wyprawa.zloto
	await klik(Vector2(138 + przedmioty*102,535))
	await kadr("16b-sprzedaz")
	await klik(Vector2(1318,712))
	sprawdz(gra.wyprawa.zloto == zloto - cena + roundi(.6*cena), "Sprzedaż i zwrot")
	await klawisz(KEY_TAB)
	await kadr("17-karta-kram")
	await klawisz(KEY_ESCAPE)
	sprawdz(gra.okno == null and gra.strona == "sklep", "Karta w kramie")
	await klawisz(KEY_F2)
	gra.okno.get_child(0)._wybierz("przegrana")
	await kadr("18-koniec")
	sprawdz(gra.strona == "koniec", "Wymuszenie porażki")
	await klawisz(KEY_F2)
	gra.okno.get_child(0)._wybierz("wyjdz")
	sprawdz(gra.wyprawa == w and w.rng.state == los and j.hp == hp, "Próba nie zmienia kampanii ani RNG")
	sprawdz(gra.ekran.stan == "wybor_czaru" and not gra.ekran._zamrozony and not gra.dzwieki._pauza, "Powrót do tury")
	await klawisz(KEY_1)
	await klik(Vector2(820, 660)) # pomiędzy polami
	await klawisz(KEY_ENTER)
	await stan("zblizenie")
	await klawisz(KEY_F2)
	sprawdz(gra.okno == null and gra.ekran.czeka_proba, "Nie przerwano ręcznego QTE")
	await kadr("19-czar", .65)
	await kadr("20-oczekiwanie", 2.9)
	await stan("przejscie", 10)
	await process_frame
	sprawdz(gra.okno != null and gra.ekran._zamrozony and gra.dzwieki._rytm == null, "Otwarcie F2 na granicy akcji")
	await klawisz(KEY_ESCAPE)
	await kadr("21-powrot", .86)
	print("ODBIÓR: %d sprawdzeń, błędne: %d" % [liczba, bledy.size()])
	gra.ekran.przerwij()
	gra.dzwieki.reset()
	await create_timer(.2).timeout
	gra.queue_free()
	await process_frame
	quit(0 if bledy.is_empty() else 1)
