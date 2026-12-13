extends Efekt
## Ogólne działanie przedmiotów aktywnych i zużywalnych opisane w JSON:
##  "leczy": HP, "skupienie": pkt, "oslona": pkt, "stan_sobie": klucz stanu,
##  "oczyszcza": true (zdejmuje negatywne stany).
## Specjalne zachowania dostają własny skrypt dziedziczący po tym.

func mozna_uzyc(_bitwa) -> bool:
	return wlasciciel != null and wlasciciel.zyje()

func uzyj(bitwa, _cel) -> String:
	var j: Jednostka = wlasciciel
	var opis: Array[String] = []
	if dane.has("leczy"):
		opis.append("+%d HP" % bitwa.lecz(j, j, float(dane.leczy)))
	if dane.has("skupienie"):
		var przed := j.sk
		j.sk = minf(j.stat("skupienie"), j.sk + float(dane.skupienie))
		opis.append("+%d skupienia" % roundi(j.sk - przed))
	if dane.has("oslona"):
		opis.append("+%d osłony" % roundi(bitwa.chron(j, "", float(dane.oslona))))
	if dane.has("stan_sobie"):
		j.stany[dane.stan_sobie] = 2
		opis.append(Katalog.stan(dane.stan_sobie).nazwa)
	if dane.get("oczyszcza", false):
		for k in j.negatywne_stany():
			j.stany.erase(k)
		opis.append("oczyszczenie")
	return ", ".join(opis)
