extends Node2D
## Odcisk przypływu lub zaćmienia za głową strażnika. Środek odczytujemy
## z siatki po ruchu, także w klatce kontaktu i podczas osuwania.
var _czas := 0.0
var _woda := false
var _promien := 0.0
var _aktor: Node2D
var _spokojnie := false

func _ready() -> void:
	var ustawienia := get_node_or_null("/root/Ustawienia")
	_spokojnie = ustawienia != null and ustawienia.get("ogranicz_ruch") == true

static func ustaw(aktor: Node2D, j: Jednostka, wysokosc: float) -> void:
	var k = aktor.get_node_or_null("Korona")
	if not j.straznik:
		if k:
			k.hide()
			k.set_process(false)
		return
	if not k:
		k = new()
		k.name = "Korona"
		k.show_behind_parent = true
		k._aktor = aktor
		aktor.add_child(k)
	k._woda = j.id == 6
	k._promien = 0.187 * wysokosc
	k.visible = true
	k.position = aktor.punkt("glowa")
	k.process_priority = 32
	k.set_process(true)
	k.queue_redraw()

func _process(dt: float) -> void:
	position = _aktor.punkt("glowa")
	if not _spokojnie:
		_czas += dt
		queue_redraw()

func _draw() -> void:
	var r := _promien
	var barwa := Color("#65dddf") if _woda else Color("#ffb559")
	var t := _czas*.15
	for n in range(11):
		draw_circle(Vector2.ZERO,r*(1.54-n*.066), Color(barwa, .023))
	if not _woda:
		draw_circle(Vector2.ZERO,r*.9, Color("#08070cdc"), true, -1, true)
	for k in 2:
		for n in 7:
			var a := n*TAU/7.0 + t*(1 if k else -1)
			draw_arc(Vector2.ZERO, r*(.92+.105*k),a,a+.82,22,Color(barwa,.77 if k == 0 else .37),r*.022 if k == 0 else 1.1,true)
	for i in 28:
		var a := i*TAU/28 + t
		var d := Vector2.from_angle(a)
		var bok := d.orthogonal()
		var wys := 1.24+.07*cos(t*11+i*8) if i%4 == 0 else 1.12
		if _woda:
			draw_arc(d*r*wys, r*(.033 if i%4 == 0 else .017),0,TAU,20,Color(barwa,.72),1.2,true)
		else:
			draw_colored_polygon(PackedVector2Array([d*r*.96, (d*1.04+bok*.027)*r,d*r*wys,(d*1.04-bok*.027)*r]),Color(barwa,.76))
