extends RefCounted
## Most dla wersji 0.2.0. Nie wywołuje zdarzeń walki i nie korzysta z jej RNG.
## Raz na akcję zapisuje parametry SPRZED kontaktów. Przy zmianie akcji
## zwalnia wszystkie dodatkowe sylwetki. Jedna instancja na jedno zbliżenie.
var _akcja:Dictionary={}
var _stale:Dictionary={}
var _osoby:Array=[]
var _adresy:Dictionary={}

func _rozstaw(obraz,lista:Array,swoi:bool) -> void:
	var j:=0
	var ile:=lista.size()
	for osoba in lista:
		var x:float=[128.,624.,782.][mini(j,2)] if ile>=3 else [165.,655.][mini(j,1)]
		if ile==1:x=675. if int(osoba.slot)>1 else 166.
		var p:=Vector2(x if swoi else 1600.-x,659.-(48. if j>1 else 0.))
		_adresy[osoba]=p
		var aktor=obraz.Aktor.new()
		var cien=obraz.Cien.new()
		var ruch=obraz.Odruch.new()
		aktor.position=p
		aktor.z_index=-4 if j<2 else -5
		cien.z_index=-6
		cien.aktor=aktor
		obraz.add_child(cien)
		obraz.add_child(aktor)
		aktor.ustaw(osoba.id,obraz.WYS[osoba.id-1]*(.67 if j<2 else .58))
		preload("res://skrypty/widok/tusz_f01.gd").aktor(aktor)
		_osoby.append([osoba,aktor,cien,ruch,swoi])
		j+=1

func _miejsca(lista:Array) -> PackedVector2Array:
	var pkt:=PackedVector2Array()
	for osoba in lista:
		if _adresy.has(osoba):pkt.append(_adresy[osoba])
	return pkt

func _poczatek(obraz,bitwa,a:Dictionary) -> void:
	for zestaw in _osoby:
		for i in [1,2]:
			if is_instance_valid(zestaw[i]):
				zestaw[i].hide()
				zestaw[i].queue_free()
	_osoby.clear()
	_adresy.clear()
	_akcja=a
	_stale={}
	var ids=a.get("wariant",{}).get("augmenty",[])
	if ids.is_empty() or not a.atak:return
	var kto=a.kto
	var cel=a.cel
	_stale={"zdrowie":kto.procent_zycia(),"oslona_celu":clampf(cel.oslona,0.,40.),
		"stany":mini(4,cel.negatywne_stany().size()),"wiezy":cel.stany.has("wiezy") if int(kto.id)==2 else false}
	var wybrani:Dictionary={}
	for efekt in kto.augmenty:
		var id:String=efekt.dane.id
		if id not in ids:continue
		if id=="serce_pieca":_stale.ladunek=efekt.zar
		if id=="krolowa_roju":_stale.pszczoly=efekt.pszczoly
	for dodatkowy in a.dodatkowe_cele:
		var nazwa:String=dodatkowy.get("augment_f01","")
		if nazwa in ["dwie_dusze","kruki_do_pary","dym_nad_laka"]:
			if not wybrani.has(nazwa):wybrani[nazwa]=[]
			wybrani[nazwa].append(dodatkowy.cel)
	if not bitwa:return
	var sas:Array=bitwa.sasiedzi(kto)
	var sas_w:Array=bitwa.sasiedzi(cel)
	var druzyna:Array=[]
	var wrogowie:Array=[]
	for j in bitwa.zywi(bitwa.sojusznicy(kto)):
		if j!=kto:druzyna.append(j)
	for j in bitwa.zywi(bitwa.sojusznicy(cel)):
		if j!=cel:wrogowie.append(j)
	var lewa:Array=[]
	var prawa:Array=[]
	for id in ids:
		if id in ["kondukt_widm","zielnik_pelni"]:lewa.assign(druzyna)
		elif id in ["szew_dla_sasiada","rosa_dla_wszystkich","wosk_na_dwoje","ognisko_domowe"] and lewa.is_empty():lewa.assign(sas)
		if id in ["krolowa_roju","zaduszny_ogien"]:prawa.assign(wrogowie)
		if id in ["rozsiew_paproci","makowe_pole","lepki_roj","rozzarzone_pekniecie"]:
			for o in sas_w:
				if not prawa.has(o):prawa.append(o)
		for o in wybrani.get(id,[]):
			if o!=cel and not prawa.has(o):prawa.append(o)
	_rozstaw(obraz,lewa,true)
	_rozstaw(obraz,prawa,false)
	_adresy[cel]=obraz.prawy.position
	_stale.sojusznicy=_miejsca(sas)
	_stale.druzyna=_miejsca(druzyna)
	_stale.sasiedzi_celu=_miejsca(sas_w)
	for id in wybrani:
		var punkty:=_miejsca(wybrani[id])
		if id=="dym_nad_laka":
			if int(cel.slot)>=2:punkty.append(obraz.prawy.position)
			_stale.zwarcie=punkty
		elif id=="dwie_dusze":_stale.drugi_cel=punkty[0] if not punkty.is_empty() else null
		elif id=="kruki_do_pary":_stale.najslabszy=punkty[0] if not punkty.is_empty() else obraz.prawy.position
	if "krolowa_roju" in ids:
		_stale.roj_po_kontakcie=true
		_stale.cele_roju=PackedVector2Array()

func _adresy_z_id(lista:Array) -> PackedVector2Array:
	var pkt:=PackedVector2Array()
	for id in lista:
		for j in _adresy:
			if j.get_instance_id()==id:
				pkt.append(_adresy[j])
				break
	return pkt

func kontekst(obraz,bitwa,a:Dictionary,f:float) -> Dictionary:
	if not is_same(a,_akcja):_poczatek(obraz,bitwa,a)
	var w:=_stale.duplicate()
	if not w.is_empty():
		w.trafienia=a.get("trafienia",0)
		var oceny:Array=a.get("oceny",[])
		w.przytrzymanie=oceny[1] if oceny.size()>1 else ""
		# Id stanu dostajemy po rozstrzygnięciu oporu, niezależnie od języka HUD.
		w.sen=a.get("stan_f01","")=="sen"
		w.cisza=a.get("stan_f01","")=="cisza"
		if int(a.kto.id)==3:w.wiezy=a.get("stan_f01","")=="wiezy"
		if a.has("sasiedzi_f01"):
			w.sasiedzi_celu=_adresy_z_id(a.sasiedzi_f01)
		if a.has("roj_f01"):
			w.cele_roju=_adresy_z_id(a.roj_f01)
			w.pszczoly=w.cele_roju.size()
		var zrodlo:int=a.cel.get_instance_id()
		var gdzie:int=zrodlo
		for skok in a.get("skoki_f01",[]):
			if skok[0]==gdzie:gdzie=skok[1]
		if gdzie!=zrodlo:
			var adres:=_adresy_z_id([gdzie])
			if not adres.is_empty():
				w.przeskok=true
				w.cel_przeskoku=adres[0]
	w.merge(a.get("wariant",{}),true)
	for i in range(_osoby.size()):
		var p=_osoby[i]
		var aktor=p[1]
		aktor.naloz(p[3].oblicz(aktor._id,{},0.,1.,"",[],[],f/48.+i,true))
		p[2].queue_redraw()
		var zanik:=1. if p[0].zyje() else 1.-smoothstep(obraz.wpis.t[6]+3.,282.,f)
		var rozblysk:=0.
		var jest_cel:bool=p[4] or aktor.position in w.get("sasiedzi_celu",[]) or aktor.position==w.get("najslabszy") or aktor.position==w.get("drugi_cel") or aktor.position in w.get("zwarcie",[])
		if jest_cel:
			for j in range(3):
				rozblysk+=exp(-pow((f-obraz.wpis.t[4+j]-12.-(i%2)*4.)/7.,2.))
		var lot=w.get("cele_roju",[])
		for k in range(lot.size()):
			if lot[k]==aktor.position:
				rozblysk+=exp(-pow((f-obraz.wpis.t[6]-18.-3.*k)/4.,2.))
		rozblysk=clampf(rozblysk,0.,1.)
		aktor.modulate=Color(.61,.63,.66,.92).lerp(Color(.98,.88,.74),rozblysk*.59)
		aktor.modulate.a*=zanik
		p[2].modulate.a=zanik*.73
	return w
