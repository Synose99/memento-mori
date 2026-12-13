class_name Efekt
extends RefCounted
## Zachowanie przedmiotu, augmentu lub stanu. Wpis w JSON może wskazać
## skrypt dziedziczący po tej klasie w polu "skrypt".
##
## Zdarzenia (ctx to słownik, pola można zmieniać, by wpłynąć na wynik):
##  walka_start      {bitwa}
##  runda_start      {bitwa, runda}
##  tura_start       {bitwa, kto}
##  czar_przed       {bitwa, akcja, kto, cel, czar, nr, mnoznik, wariant, dodatkowe_cele,
##                    stan, stan_tury}
##                   mnoznik: float mocy czaru, wariant: słownik dla teatru
##                   (pigment: Color, skala: float, echo: bool, nazwa: String,
##                   augmenty: Array[String]); stan: klucz stanu, który nałoży czar
##                   (można zamienić), stan_tury: dodatkowe tury tego stanu
##  kontakt_przed    {bitwa, akcja, kto, cel, i, ocena, obrazenia, kryt, szansa_kryt}
##  kontakt_cel      {bitwa, akcja, kto, cel, i, ocena, obrazenia}  (do każdego
##                   żywego sojusznika celu, także celu; po krytyku, przed raną)
##  kontakt_po       {bitwa, akcja, kto, cel, i, ocena, wynik}
##  trafiony         {bitwa, akcja, kto, cel, wynik}  (wywoływane na celu)
##  obrona_po        {bitwa, akcja, kto, cel, oceny, odparte}
##  czar_po          {bitwa, akcja, kto, oceny, moc, obrazenia}
##  leczenie         {bitwa, kto, cel, ile, czar}
##  stan_nalozony    {bitwa, akcja, kto, cel, stan}  (do napastnika i do celu;
##                   akcja jest pusta, gdy stan nałożył augment, nie czar)
##  zabicie          {bitwa, kto, ofiara}
##  smierc           {bitwa, kto, zabojca}  (można ustawić ctx.ocal = true)
##  przedmiot        {bitwa, kto, cel, przedmiot}  (po użyciu przedmiotu, do nosiciela)
##  walka_koniec     {bitwa, wygrana}
## Efekt przedmiotu może dopisać złoto do bitwa.lup (wypłata po wygranej).

var wlasciciel   ## Jednostka, do której przypięto efekt.
var dane: Dictionary = {}  ## Wpis z JSON.
var zrodlo := ""  ## "przedmiot", "augment" lub "stan".

## Staty zależne od sytuacji, doliczane do stałych z JSON.
func staty(_j) -> Dictionary:
	return {}

func reaguj(_zdarzenie: String, _ctx: Dictionary) -> void:
	pass

## Dla przedmiotów aktywnych i zużywalnych: czy można użyć teraz.
func mozna_uzyc(_bitwa) -> bool:
	return true

## Użycie aktywne. Zwraca opis do dziennika.
func uzyj(_bitwa, _cel) -> String:
	return ""
