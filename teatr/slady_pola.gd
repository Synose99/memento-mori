extends Node2D
## Ślady między turami. Wpięcie po _kamera.add_child(pole) w BitwaWidok.
## Czas i obowiązywanie stanu należą do pola oraz Bitwy.
const Slad = preload("res://teatr/obrony/slad.gd")
const Aktor = preload("res://teatr/obsada/aktor.gd")
const Pracownia = preload("res://teatr/pracownia.gd")
const STANY := ["zar", "pokrzywa", "znamie", "zaduszny"]

var _pole: Node2D
var _ustawienia: Node
var _slady: Dictionary[String, Slad] = {}

func podlacz(pole: Node2D) -> void:
	_pole = pole
	name = "SladyPolaF01"
	# Pole liczy i zatwierdza skórę w swoim _process. Czytamy gotowe kotwice.
	process_priority = pole.process_priority + 1
	z_index = 1  # nad aktorami, poniżej osobnego CanvasLayer z tabliczkami
	pole.add_child(self)

func _ready() -> void:
	_ustawienia = get_node_or_null("/root/Ustawienia")
	visibility_changed.connect(_widocznosc)
	_widocznosc()

func _widocznosc() -> void:
	var widac := is_visible_in_tree()
	set_process(widac)
	if widac:
		odswiez()

func _process(_delta: float) -> void:
	odswiez()

func odswiez() -> void:
	var aktorzy: Dictionary = _pole.get("aktorzy")
	var czas: float = _pole.get("czas")
	var lekko := is_instance_valid(_ustawienia) and bool(_ustawienia.get("jakosc_lekka"))
	var obecne: Dictionary[String, bool] = {}
	for j in aktorzy:
		# Słownik ran może jeszcze przechowywać dane wygasłej rany.
		var stany: Dictionary = j.stany
		if stany.is_empty() or not j.zyje():
			continue
		var aktor: Aktor = aktorzy[j]
		if not is_instance_valid(aktor) or not aktor.is_visible_in_tree() or aktor._id <= 0:
			continue
		var m := global_transform.affine_inverse() * aktor.global_transform
		var stopy := m * aktor.punkt("stopa").lerp(aktor.punkt("tyl"), 0.5)
		var piers := m * aktor.punkt("piers")
		# Każdy aktor ma własną wysokość referencyjną w zbliżeniu.
		var wysokosc: float = _pole.call("wysokosc", j)
		var skala := wysokosc * m.y.length() / float(Pracownia.WYS[aktor._id - 1])
		for id: String in STANY:
			if int(stany.get(id, 0)) <= 0:
				continue
			var klucz := "%d/%s" % [aktor.get_instance_id(), id]
			obecne[klucz] = true
			var slad: Slad = _slady.get(klucz)
			if not is_instance_valid(slad):
				slad = Slad.new()
				add_child(slad)
				_slady[klucz] = slad
			slad.szybko = lekko
			slad.self_modulate = aktor.self_modulate
			slad.pokaz(id, stopy, piers, czas, skala, aktor.modulate.a)
	for klucz in _slady.keys():
		if obecne.has(klucz):
			continue
		var stary: Slad = _slady[klucz]
		_slady.erase(klucz)
		if is_instance_valid(stary):
			stary.hide()
			stary.queue_free()
