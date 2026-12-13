extends Control
## Interaktywna partytura Strażniczki V. Każdy arkusz zawiera siedem
## póz z Blendera: cztery gesty i trzy kontakty na osi czaru z Katalogu.
const U = preload("res://skrypty/widok/oprawa.gd")
const FAZY := ["Znak", "Forma", "Chwyt", "Wyrzut", "Kontakt I", "Kontakt II", "Kontakt III"]
const PODPOWIEDZI := [
	"Naciśnij, gdy dwa łuki dotkną obręczy. Nie musisz trzymać pierwszego klawisza.",
	"Wciśnij i przytrzymaj, aż obręcz się wypełni. Jeśli puścisz za wcześnie, stracisz część mocy.",
	"Złap czar spacją. Trzymaj ją, aż znakiem wyrzutu stanie się strzałka w górę.",
	"Puść spację w rytm gestu. Dłuższy chwyt zatrzymuje dłoń i opóźnia wszystkie trzy trafienia.",
	"Pierwsze trafienie. Teraz nie naciskaj niczego. To cel musiałby odpowiedzieć na ten znak.",
	"Drugie trafienie. Każdy kontakt osobno rozlicza unik, osłonę, obrażenia i kontrę.",
	"Trzecie trafienie zamyka serię. Niektóre dary zmieniają jej zakończenie lub dosięgają kolejnych celów.",
]
var _gra: Node
var _nr := 1
var _krok := 0
var _strona: Control
var _atlas: Texture2D

func ustaw(gra: Node) -> void:
	_gra = gra
	theme = Styl.motyw()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	U.podpis(self, Rect2(450, 28, 700, 29), "Szlak popiołu")
	U.tytul(self, Rect2(300, 58, 1000, 65), "Jak grać", 48)
	_strona = U.pole(self, Rect2(65, 125, 737, 655))
	var p := U.panel(self, Rect2(835, 154, 677, 628))
	var teksty := [
		["Szyk  ·  4 na 4", "Pokonaj potwory w dziesięciu pokojach. Zwarcie dosięga dwóch miejsc przy środku, a po przełamaniu frontu także tyłów. Dystans sięga każdego."],
		["Twoja tura  ·  1–5", "Wybierz kartę i kliknij cel albo wskaż go strzałkami i zatwierdź Enterem. Turkusowa liczba na karcie to koszt skupienia. Pierwszy czar jest darmowy."],
		["Obrona  ·  Q lub E", "Q to czar obronny bohatera. E to unik bez kosztu. Przy każdym z trzech uderzeń naciśnij wskazany klawisz, gdy łuki domkną krąg."],
		["Ekwipunek  ·  Z X C V B N", "Użycie rzeczy nie kończy tury. Składniki obniżają cenę ulepszeń. Po nieparzystych pokojach wybierasz dar dla jednej postaci."],
		["Skróty", "Tab — karta postaci pod kursorem. L — dziennik. Esc — cofnij wybór lub wstrzymaj. F2 — pracownia walki. W ustawieniach możesz spowolnić rytuały."],
	]
	for i in range(teksty.size()):
		var y := 24 + 118*i
		U.napis(p, Rect2(37, y, 598, 34), teksty[i][0], 23, Styl.ZLOTO, Styl.czcionka())
		U.opis(p, Rect2(37, y+37, 597, 78), teksty[i][1], 17, Styl.PAPIER).vertical_alignment = VERTICAL_ALIGNMENT_TOP
		if i < 4:
			U.linia(p, Rect2(37,y+113,595,1))
	U.przycisk(self, Rect2(83, 811, 180, 56), "Wróć", gra._zamknij_strone)
	U.przycisk(self, Rect2(288, 811, 478, 56), "Przećwicz ze Strażniczką", _cwicz, 21, true)
	_wybierz(1, 0)
	U.pokaz(self)

func _cwicz() -> void:
	_gra.trening(_nr)

func _wybierz(nr: int, krok: int) -> void:
	_nr = nr
	_krok = krok
	U.oproznij(_strona)
	var czary := Katalog.czary_postaci(4)
	var czar: Dictionary = czary[nr-1]
	_atlas = load("res://zasoby/szlak/gesty_%d.webp" % nr)
	var kadr := AtlasTexture.new()
	kadr.atlas = _atlas
	kadr.region = Rect2(krok*512,0,512,512)
	kadr.filter_clip = true
	var obraz := TextureRect.new()
	obraz.texture = kadr
	obraz.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_strona.add_child(obraz)
	obraz.position = Vector2(-28,-15)
	obraz.size = Vector2(455,455)
	U.podpis(_strona, Rect2(368, 61, 334, 27), "Strażniczka", 13)
	U.tytul(_strona, Rect2(327, 96, 418, 50), czar.nazwa, 31)
	var polecenie: String = ["Naciśnij", "Przytrzymaj", "Chwyć", "Puść", "Kontakt", "Kontakt", "Kontakt"][krok]
	if krok < 4:
		polecenie += "  " + ("spację" if krok > 1 else Rytm.etykieta(Rytm.klucz(czar.klawisze[krok])))
	else:
		polecenie += "  %d / 3" % (krok-3)
	U.tytul(_strona, Rect2(352, 184, 371, 58), polecenie, 29, Styl.ZLOTO)
	var opis := U.opis(_strona, Rect2(368, 252, 345, 144), PODPOWIEDZI[krok], 19, Styl.PAPIER)
	opis.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	opis.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	for i in range(7):
		var przycisk := U.przycisk(_strona, Rect2(13+102*i, 441, 97, 45), FAZY[i], _wybierz.bind(nr, i), 15)
		przycisk.tooltip_text = "Klatka %d   ·   %.2f s" % [czar.t[i], czar.t[i] / 48.0]
		if i == krok:
			przycisk.add_theme_stylebox_override("normal", Styl.ramka(Color("#584326"), Styl.ZLOTO, 1, 3))
		przycisk.add_theme_stylebox_override("hover", Styl.ramka(Color("#55452c"), Styl.ZLOTO, 1, 2))
	U.podpis(_strona, Rect2(5, 512, 715, 25), "Wybierz rytuał", 13)
	for i in range(5):
		var b := U.przycisk(_strona, Rect2(104+i*105, 549, 94, 94), "", _wybierz.bind(i+1, 0))
		b.tooltip_text = czary[i].nazwa
		U.obraz(b, Rect2(0,0,94,94), Styl.ikona_czaru(czary[i]))
		if i == nr-1:
			U.linia(_strona, Rect2(116+i*105,649,70,2), Styl.ZLOTO)

func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.physical_keycode >= KEY_1 and e.physical_keycode <= KEY_5:
			_wybierz(e.physical_keycode - KEY_0, 0)
		elif e.physical_keycode in [KEY_LEFT, KEY_RIGHT]:
			_wybierz(_nr, posmod(_krok + (1 if e.physical_keycode == KEY_RIGHT else -1), 7))
		else:
			return
		get_viewport().set_input_as_handled()
