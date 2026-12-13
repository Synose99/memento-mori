extends Node
## Kooperacja LAN. Połączenie jest otwierane tylko w poczekalni. Jeden
## kanał niezawodny: decyzja, pomiary wejścia, koniec ujęcia, kolejna tura.
## Nie wysyłamy obiektów, RNG w trakcie walki, obrażeń ani wyliczonych ocen.
signal poczekalnia
signal rozpoczecie(ziarno: int)
signal przerwano(powod: String)
signal odblokowano
signal rozkaz(rodzaj: String, nr: int, cel: String)

const PORT := 24680
const PROTOKOL := "mori/0.3.0/1"
const ROLE := ["Szeptucha", "Guślarz", "Bartnik", "Strażniczka"]
const DECYZJE := ["czar", "obrona", "rzecz", "dar", "kup", "sprzedaj", "dalej"]
var gracze: Array[int] = []
var trwa := false
var host := false
var polaczony := false
var moj_id := 0
var tempo := 1.0
var numer := 0
var steruje := 0
var gotowe := false
var _peer: ENetMultiplayerPeer
var _meldunki: Dictionary = {}
var _etap := ""
var _ostatni_ms := -1.0
var _klawisze: Array = []
var _kursor := 0.0
var _koniec := false
var _w_akcji := false
var _timeout := Timer.new()

func _ready() -> void:
	multiplayer.connected_to_server.connect(_dolaczono)
	multiplayer.peer_disconnected.connect(_rozlaczono)
	multiplayer.server_disconnected.connect(_utrata)
	multiplayer.connection_failed.connect(_utrata)
	_timeout.one_shot = true
	add_child(_timeout)
	_timeout.timeout.connect(_utrata)
	if multiplayer is SceneMultiplayer:
		multiplayer.allow_object_decoding = false
		# Tylko gospodarz dystrybuuje decyzje do pozostałych graczy.
		# Nie twórz także połączeń przekaźnikowych między klientami.
		multiplayer.server_relay = false

func zaloz(adres := "*", port := PORT) -> Error:
	zamknij()
	var p := ENetMultiplayerPeer.new()
	p.set_bind_ip(adres)
	var blad := p.create_server(port, 3)
	if blad != OK:
		return blad
	_peer = p
	host = true
	polaczony = true
	moj_id = 1
	gracze.assign([1])
	multiplayer.multiplayer_peer = p
	poczekalnia.emit()
	return OK

func dolacz(adres: String, port := PORT) -> Error:
	if not adres.is_valid_ip_address():
		return ERR_INVALID_PARAMETER
	zamknij()
	var p := ENetMultiplayerPeer.new()
	var blad := p.create_client(adres, port)
	if blad != OK:
		return blad
	_peer = p
	multiplayer.multiplayer_peer = p
	_timeout.start(10)
	return OK

func zamknij() -> void:
	_timeout.stop()
	trwa = false
	gotowe = false
	host = false
	polaczony = false
	moj_id = 0
	numer = 0
	steruje = 0
	gracze.clear()
	_meldunki.clear()
	_klawisze.clear()
	if _peer != null:
		var p := _peer
		_peer = null
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
		p.close()

func _blad(powod: String) -> void:
	if not _peer:
		return
	zamknij()
	przerwano.emit(powod)

func _utrata() -> void:
	_blad.call_deferred("Utracono połączenie z gospodarzem." if polaczony else "Brak odpowiedzi. Sprawdź adres IPv4 i wersję gry.")

func _rozlaczono(id: int) -> void:
	if not host or not gracze.has(id):
		return
	if trwa:
		_blad.call_deferred("Gracz %d opuścił wyprawę. Zakończono wspólną grę." % (gracze.find(id)+1))
	else:
		gracze.erase(id)
		_rozglos_sklad()

func _dolaczono() -> void:
	if _peer:
		moj_id = multiplayer.get_unique_id()
		_powitanie.rpc_id(1, PROTOKOL)

@rpc("any_peer", "call_remote", "reliable")
func _powitanie(wersja: String) -> void:
	var id := multiplayer.get_remote_sender_id()
	if not host or gracze.has(id):
		return
	if trwa or wersja != PROTOKOL or gracze.size() >= 4:
		_peer.disconnect_peer(id)
		return
	gracze.append(id)
	_rozglos_sklad()

func _rozglos_sklad() -> void:
	for id in gracze:
		if id != 1:
			_sklad.rpc_id(id, PackedInt32Array(gracze))
	poczekalnia.emit()

@rpc("authority", "call_remote", "reliable")
func _sklad(lista: PackedInt32Array) -> void:
	if trwa or lista.size() < 2 or lista.size() > 4 or lista[0] != 1 or not lista.has(moj_id):
		return
	_timeout.stop()
	gracze.assign(Array(lista))
	polaczony = true
	poczekalnia.emit()

func role(indeks: int) -> String:
	var nazwy := PackedStringArray()
	for i in range(4):
		if i % gracze.size() == indeks:
			nazwy.append(ROLE[i])
	return "  ·  ".join(nazwy)

func rozpocznij(ziarno: int, mnoznik: float) -> void:
	if not host or trwa or gracze.size() < 2:
		return
	_peer.refuse_new_connections = true
	for id in gracze:
		if id != 1:
			_start.rpc_id(id, ziarno, mnoznik)
	_start(ziarno,mnoznik)

@rpc("authority", "call_remote", "reliable")
func _start(ziarno: int, mnoznik: float) -> void:
	if trwa or not polaczony or not is_finite(mnoznik) or ziarno == 0:
		return
	trwa = true
	tempo = clampf(mnoznik,.5,2)
	rozpoczecie.emit(ziarno)

func moja_tura() -> bool:
	return gotowe and moj_id == steruje

func numer_gracza(peer: int) -> int:
	return gracze.find(peer) + 1

## Czekamy na najwolniejszy komputer tylko na granicy decyzji. Suma
## stanu obejmuje również liczby pseudolosowe i zasięg wymuszonego celu.
func tura(j: Jednostka, w: Wyprawa, obrona: Dictionary) -> void:
	var b := w.bitwa
	var s := [w.pokoj, b.runda, b.rng.state, b.aktywny.id, j.id, w.zloto, b.licznik]
	if not obrona.is_empty():
		s.append(int(obrona.nr))
	for a in b.wszyscy():
		s.append([a.id, a.hp, a.sk, a.oslona, a.stany, a.odnowienia])
		for p in a.przedmioty:
			s.append([p.wpis.id,p.ladunki,p.odnowienie])
		for dar in a.augmenty:
			s.append(dar.dane.id)
	punkt("walka", j.id, str(s))

func punkt(etap: String, bohater: int, stan: String) -> void:
	numer += 1
	gotowe = false
	_etap = etap
	steruje = gracze[(bohater-1)%gracze.size()] if bohater > 0 else 1
	_klawisze.clear()
	_kursor = 0.0
	_ostatni_ms = -1.0
	_koniec = false
	_w_akcji = false
	var kontrola := (etap + ":" + stan).sha256_text()
	if host:
		_przyjmij(1, numer, kontrola)
	else:
		_gotow.rpc_id(1, numer, kontrola)

@rpc("any_peer", "call_remote", "reliable")
func _gotow(n: int, suma: String) -> void:
	if host and trwa and suma.length() == 64:
		_przyjmij(multiplayer.get_remote_sender_id(),n,suma)

func _przyjmij(id: int, n: int, suma: String) -> void:
	if not gracze.has(id) or n < numer or n > numer+1 or (gotowe and n == numer):
		return
	if not _meldunki.has(n):
		_meldunki[n] = {}
	_meldunki[n][id] = suma
	if n == numer and _meldunki[n].size() == gracze.size():
		for peer in gracze:
			if _meldunki[n][peer] != suma:
				_blad.call_deferred("Stan drużyny różni się między komputerami. Sprawdź wersję gry.")
				return
		_meldunki.erase(n)
		_zgoda.rpc(n)
		_zgoda(n)

@rpc("authority", "call_remote", "reliable")
func _zgoda(n: int) -> void:
	if not trwa or n != numer:
		return
	gotowe = true
	odblokowano.emit()

func _wyslij(id: int, typ: String, nr: int, cel: String) -> void:
	if typ in ["obrona","czar"]:
		_w_akcji = true
	if host:
		for p in gracze:
			if p != 1 and p != id:
				_decyzja.rpc_id(p,numer,typ,nr,cel)
	else:
		_decyzja.rpc_id(1,numer,typ,nr,cel)

func wyslij(typ: String, nr: int, cel := "") -> void:
	if moja_tura() and not _w_akcji:
		_wyslij(moj_id,typ,nr,cel)

func _dozwolone(id: int, n: int) -> bool:
	return trwa and gotowe and n == numer and moj_id != steruje and id == (steruje if host else 1)

@rpc("any_peer", "call_remote", "reliable")
func _decyzja(n: int, typ: String, nr: int, cel: String) -> void:
	var id := multiplayer.get_remote_sender_id()
	if not _dozwolone(id,n) or _w_akcji or typ not in DECYZJE or cel.length() > 54 or nr < 0 or nr > 8:
		return
	if (_etap == "walka") != (typ in ["czar", "obrona", "rzecz"]):
		return
	if host:
		_wyslij(id,typ,nr,cel)
	elif typ in ["obrona","czar"]:
		_w_akcji = true
	rozkaz.emit(typ,nr,cel)

## Zegar należy do gracza wykonującego gesty. Obserwatorzy mają bufor
## 130 ms czasu rzeczywistego; ping nie jest doliczany do oceny klawisza.
func gest(ms: float, klawisz := "", wcisniety := false, koniec := false) -> void:
	if not moja_tura() or not _w_akcji or _koniec:
		return
	if klawisz.is_empty() and not koniec and ms - _ostatni_ms < 65 * tempo:
		return
	_ostatni_ms = ms
	_koniec = koniec
	_nadaj_gest(moj_id,ms,klawisz,wcisniety,koniec)

func _nadaj_gest(id: int, ms: float, klawisz: String, nacisk: bool, koniec: bool) -> void:
	if host:
		for p in gracze:
			if p != 1 and p != id:
				_znak.rpc_id(p,numer,ms,klawisz,nacisk,koniec)
	else:
		_znak.rpc_id(1,numer,ms,klawisz,nacisk,koniec)

@rpc("any_peer", "call_remote", "reliable")
func _znak(n: int, ms: float, klawisz: String, nacisk: bool, koniec: bool) -> void:
	var id := multiplayer.get_remote_sender_id()
	if not _dozwolone(id,n) or not _w_akcji or _koniec:
		return
	if not is_finite(ms) or ms < _ostatni_ms or ms < 0 or ms > 60000 or klawisz.length() > 5:
		return
	if _klawisze.size() > 512:
		_blad.call_deferred("Błąd odtwarzania sekwencji.")
		return
	_ostatni_ms = ms
	_koniec = koniec
	if not klawisz.is_empty():
		_klawisze.append([ms, klawisz, nacisk])
	if host:
		_nadaj_gest(id,ms,klawisz,nacisk,koniec)

func odtworz(r: Rytm, dt: float) -> float:
	if _ostatni_ms < 130 * tempo and not _koniec:
		return _kursor
	_kursor += dt * 1000.0 * tempo
	if not _koniec:
		_kursor = minf(_kursor, _ostatni_ms)
	while not _klawisze.is_empty() and _klawisze[0][0] <= _kursor:
		var e: Array = _klawisze.pop_front()
		r.wejscie(e[1], e[2], e[0])
	return _kursor

func _exit_tree() -> void:
	if _peer:
		zamknij()
