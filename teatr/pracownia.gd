extends Node2D
const Aktor=preload("res://teatr/obsada/aktor.gd")
const Pigment=preload("res://teatr/malarstwo.gdshader")
const Oleje=preload("res://teatr/pigment.gdshader")
const Tafla=preload("res://teatr/odbicie.gdshader")
const WYS=[497.,520.,510.,509.,565.,500.,531.,519.]
const KSIEGA=["szeptucha","guslarz","bartnik","strazniczka","leszy","wodnik","poludnica","zmora"]
const KOLORY=[
"fece67","f3875c","cbdc78","e9bb58","87dfef","ffad64","a9c5e1","d1b695","b98381","ffbf67",
"ffd272","ffc473","fdb54b","cca889","ffbe50","ff7e3c","ef7750","7aefe2","ffa355","ffc571",
"afb97b","c7a46d","b8b2a1","ffca82","dfb86e","75acbe","96b6a4","a0dae6","b2dae6","94c8ed",
"ffdf9a","fdb85e","fcb667","f98c6d","e1b06d","bea1c8","cca0ad","e49088","c8d2ff","9392bf"]
const PUNTOS=["dlon","druga","oko","glowa","piers","brzuch","stopa","tyl","rekwizyt"]

class Cien extends Node2D:
	var aktor
	func _draw() -> void:
		if aktor==null or aktor._png==null:
			return
		var yz:float=maxf(aktor.punkt("tyl").y,aktor.punkt("stopa").y)
		var lot:=clampf((-yz-23.)/180.,0.,1.)
		var m:=Transform2D(Vector2(1.,0.),Vector2(0.39 if aktor.position.x>800. else -0.39,-.204),aktor.position)
		var zero:Vector2=aktor._zero
		var s:float=aktor._skala
		draw_set_transform_matrix(m*Transform2D(0.,Vector2.ONE*s,0.,-zero*s))
		if aktor._siatka:
			draw_mesh(aktor._siatka,aktor._png,Transform2D.IDENTITY,Color(.012,.009,.006,.42-.33*lot))
		else:
			draw_texture(aktor._png,Vector2.ZERO,Color(.012,.009,.006,.42-.33*lot))
		draw_set_transform(aktor.position,0,Vector2(1,.125))
		for j in range(12):
			draw_circle(Vector2.ZERO,178.-j*11.,Color(.013,.009,.007,.084-.032*lot))
		for key in ["stopa","tyl"]:
			var v:Vector2=aktor.punkt(key)
			var ground:=smoothstep(-52.,-9.,v.y)
			for j in range(8):
				draw_circle(Vector2(v.x,-8.),68.-j*7.,Color(.009,.005,.004,ground*.22))
		draw_set_transform(Vector2.ZERO)

class Powierzchnia extends Node2D:
	var aktor
	var f:float
	var sila:float
	var p:Vector2
	func _draw() -> void:
		if sila<.004 or aktor==null or not aktor._siatka:return
		var odwroc:=Transform2D(Vector2(1.,0.),Vector2(.031,-.209),p)
		var wielkosc:float=aktor._skala
		draw_set_transform_matrix(odwroc*Transform2D(0.,Vector2.ONE*wielkosc,0.,-aktor._zero*wielkosc))
		draw_mesh(aktor._siatka,aktor._png)
		draw_set_transform(Vector2.ZERO)

