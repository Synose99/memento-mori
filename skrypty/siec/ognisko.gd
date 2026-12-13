extends Control
## Widoczna tylko po wybraniu „Wspólnej wyprawy”. Gospodarz zarządza
## sakwą; przydział bohaterów jest znany wszystkim przed rozpoczęciem.
const Krag := preload("res://skrypty/siec/krag.gd")
const U := preload("res://skrypty/widok/oprawa.gd")
var siec: Krag
var _osoby: Control
var _stan: Label
var _adres: LineEdit
var _polacz: Button
var _host: Button
var _rusz: Button
var _lokalny: Label
var _laczenie := false

func ustaw(s: Krag, wyjdz: Callable) -> void:
	siec = s
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = Styl.motyw()
	U.podpis(self, Rect2(250,46,1100,42), "Sieć lokalna  ·  2 do 4 graczy")
	U.tytul(self, Rect2(250,91,1100,69), "Wspólna wyprawa", 48)
	var p := U.panel(self, Rect2(158,205,568,510))
	U.podpis(p, Rect2(30,36,508,34), "Przy ognisku")
	_host = U.przycisk(p, Rect2(61,101,446,58), "Załóż pokój", _zaloz, 22, true)
	_lokalny = U.napis(p, Rect2(14,167,540,34), "Port %d  ·  UDP" % Krag.PORT, 17, Styl.SZALWIA, Styl.sans(true), HORIZONTAL_ALIGNMENT_CENTER)
	U.linia(p, Rect2(59,217,450,1))
	_adres = LineEdit.new()
	_adres.placeholder_text = "Adres IPv4 gospodarza"
	_adres.max_length = 45
	_adres.text_submitted.connect(func(_t: String) -> void: _dolacz())
	p.add_child(_adres)
	_adres.position = Vector2(61,247)
	_adres.size = Vector2(289,48)
	_polacz = U.przycisk(p,Rect2(361,247,146,48),"Dołącz",_dolacz)
	var info := U.opis(p,Rect2(56,310,458,164), "Uruchomcie tę samą wersję gry w jednej sieci. Każdy rzuca czary i broni swoich bohaterów na własnej klawiaturze. Gospodarz kupuje przedmioty i rozdziela dary.",17)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_osoby = U.pole(self, Rect2(787,192,657,536))
	_stan = U.napis(self, Rect2(148,722,1304,51), "", 19, Styl.SZALWIA, Styl.sans(true), HORIZONTAL_ALIGNMENT_CENTER)
	U.przycisk(self,Rect2(381,788,321,60),"Wróć do menu",wyjdz)
	_rusz = U.przycisk(self,Rect2(735,788,474,60),"Wyruszcie razem",_start,22,true)
	siec.poczekalnia.connect(_lista)
	_lista()
	U.pokaz(self)

func _zaloz() -> void:
	if not siec.polaczony and not _laczenie and siec.zaloz() != OK:
		_blad("Nie udało się założyć pokoju. Sprawdź, czy inna gra już nie używa tego portu.")

func _dolacz() -> void:
	if siec.polaczony or _laczenie:
		return
	var adres := _adres.text.strip_edges()
	if not adres.is_valid_ip_address() or ":" in adres:
		_blad("Wpisz adres IPv4 gospodarza.")
		return
	if siec.dolacz(adres) != OK:
		_blad("Nie udało się połączyć. Sprawdź adres gospodarza.")
		return
	_laczenie = true
	_lista()
	_stan.text = "Łączenie…"

func _start() -> void:
	if siec.host and siec.gracze.size() > 1:
		siec.rozpocznij(randi_range(1, 2147483646), Ustawienia.tempo_rytualow)

func _blad(tekst: String) -> void:
	_stan.add_theme_color_override("font_color", Styl.ZAR)
	_stan.text = tekst

func _lista() -> void:
	_stan.add_theme_color_override("font_color", Styl.SZALWIA)
	_rusz.disabled = not siec.host or siec.gracze.size() < 2
	_host.disabled = siec.polaczony or _laczenie
	_polacz.disabled = _host.disabled
	_adres.editable = not _host.disabled
	_stan.text = "Wspólny szlak nie zmienia zapisu gry solo."
	if siec.host:
		var adresy := PackedStringArray()
		for ip in IP.get_local_addresses():
			if ip.begins_with("192.168.") or ip.begins_with("10.") or (ip.begins_with("172.") and int(ip.get_slice(".",1)) in range(16,32)):
				adresy.append(ip)
		_lokalny.text = "Adres: " + "  /  ".join(adresy.slice(0,2)) if not adresy.is_empty() else "Podaj drużynie swój adres IPv4."
		_lokalny.tooltip_text = "\n".join(adresy)
		_stan.text = "Czekasz na resztę drużyny." if _rusz.disabled else "Możesz rozpocząć wyprawę."
	elif siec.polaczony:
		_stan.text = "Gospodarz rozpocznie wyprawę."
	U.oproznij(_osoby)
	for i in range(4):
		var y := 13 + 132*i
		var p := U.panel(_osoby,Rect2(0,y,657,114))
		if i >= siec.gracze.size():
			p.modulate.a = .67
			U.tytul(p, Rect2(10,30,637,51), "Wolne miejsce", 21, Styl.KURZ)
			continue
		var opis := "Gospodarz" if i == 0 else "Gracz %d" % (i+1)
		if siec.gracze[i] == siec.moj_id:
			opis += "   ·   Ty"
		U.napis(p, Rect2(32,17,344,35),opis,24,Styl.ZLOTO,Styl.czcionka())
		if siec.gracze.size() == 1:
			U.napis(p, Rect2(32,55,562,37),"Bohaterowie zostaną przydzieleni po dołączeniu drużyny.",17)
			continue
		U.napis(p, Rect2(32,55,487,37),siec.role(i),17,Styl.PAPIER)
		for k in range(i,4,siec.gracze.size()):
			var x := 546 - floori(k / float(siec.gracze.size())) * 77
			U.obraz(p, Rect2(x,15,84,84), Styl.portret(k+1), "kolo", "kregi.0")
