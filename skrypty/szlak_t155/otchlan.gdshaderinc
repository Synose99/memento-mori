// Skażony bór. Współrzędne punktów zaczepienia pochodzą z malowideł.
// Długości liczymy w wysokościach kadru. Animujemy rozproszenie i cień
// nad oryginalnym pigmentem. Podłoże, rośliny i skała zachowują kształt.
// Wartość w samym źródle współdzielona z lampami padającymi na modele.
uniform float puls_glebi;
const float OT_FORMAT = 1.777778;

// Rozsiane nieregularnie drobiny w układzie poruszającym się ze strugą.
// Zarodnik ma jasną łuskę i półprzezroczystą otoczkę. Przedział położeń
// środka wewnątrz komórki wystarcza do wygaszenia obu przed jej granicą.
float ot_pyl(vec2 pole, float t, float rozmiar) {
	vec2 kom = floor(pole);
	float a = hash(kom);
	float b = hash(kom.yx + vec2(3.2, 1.7));
	vec2 ruch = vec2(sin(6.283*a + t), cos(6.283*b + 1.21*t));
	vec2 d = fract(pole) - vec2(0.5) + (vec2(a,b)-0.5)*0.51 + ruch*0.095;
	float r = rozmiar*(0.6 + 0.65*a);
	vec2 z = d / vec2(1.25*r,r);
	float plomyk = plama(z) + 0.105*plama(z*0.37);
	float iskra = 0.62 + 0.38*sin(38.1*b + 1.55*t);
	return plomyk * iskra * smoothstep(0.19,0.65,b);
}

vec3 ot_kurhan(vec2 p, vec3 papier, float t, float wiatr) {
	vec3 blask = vec3(0.0);
	// Zimny podmuch przechodzi przez szczeliny między dalekimi pniami.
	if (p.x < 0.35 && p.y < 0.55) {
		vec2 wz = vec2(p.x-0.18, p.y-0.315 + 0.65*(p.x-0.18));
		float okno = plama(wz/vec2(0.107,0.102));
		float opar = szum(wz*vec2(13.0,28.0) + vec2(0.41*t, -0.07*t));
		float dal = smoothstep(0.0,0.17,papier.g);
		float woal = szum(wz*vec2(8.7,12.0) + vec2(t*0.26+opar*0.62, 0.02*t));
		blask += vec3(0.17,0.53,0.56) * okno * (opar + woal - 0.97)
			* (0.011 + 0.19*dal) * (1.0-smoothstep(0.29,0.35,p.x));
	}
	if (p.x < 0.25 || p.x > 0.86 || p.y < 0.035 || p.y > 0.93) {
		return blask;
	}

	// Odległość od kępy hub w kierunku, w którym uchodzą zarodniki.
	vec2 q = (p-vec2(0.669,0.488))*vec2(-OT_FORMAT,1.0);
	float x = max(0.0, q.x);
	float faza = 0.92*t + 0.12*sin(2.07*t);
	float zarodnia = puls_glebi;
	float grzybnia = max(0.0, papier.g - 0.81*papier.b);

	// Wilgotny blask przebiega od spodu korzenia po blaszkach, po kości
	// i po grzbiecie korzenia poniżej. Ciemny oczodół zostaje w cieniu.
	float garb = q.y - 0.40*q.x;
	float kora = plama((vec2(q.x,garb) - vec2(0.032,-0.062))/vec2(0.27,0.038));
	float dolny_konar = plama((vec2(q.x,q.y-0.27*q.x) - vec2(0.0,0.133))/vec2(0.216,0.036));
	float zyla = 0.5 + 0.5*sin(2.05*t - 29.0*q.x - 12.0*q.y);
	float fala = smoothstep(0.51, 0.99, zyla) * (0.52 + 0.48*zarodnia);
	float kosc = plama((q-vec2(-0.079,0.044))/vec2(0.067,0.056));
	blask += vec3(0.52,0.72,0.31) * (0.012 + 1.76*grzybnia)
		* (kora*fala + dolny_konar*(1.1*fala + 0.43*zarodnia) + kosc*zarodnia*1.27);
	float kapelusz = plama(vec2(q.x, garb)/vec2(0.049,0.016));
	float brzeg = smoothstep(0.075,0.35,grzybnia);
	blask += vec3(0.74,0.9,0.42) * kapelusz * (0.056 + 0.35*brzeg)
		* (0.13 + 0.88*zarodnia + 0.31*sin(faza*3.06 + 112.0*q.x - 68.0*garb));
	blask += vec3(0.32,0.61,0.31)*plama(q/vec2(0.131,0.078))*(0.016+0.136*zarodnia);

	// Najpierw osiadanie pod blaszkami, potem ciepła smuga podnosi pył
	// ukośnie do góry. Podmuch zakręca z opóźnieniem jej bardziej lotny brzeg.
	if (q.x > -0.03 && x < 0.69 && p.y < 0.73) {
		float wiek = x*7.5;
		float wznos = smoothstep(0.01,0.62,x);
		float odchylenie = 0.069*smoothstep(-0.018,0.132,q.x)
			- wznos*(0.235 - 0.055*wiatr) + x*0.042*sin(16.0*x - 1.44*t);
		float szer = 0.029 + 0.11*smoothstep(0.0,0.47,x);
		float h = (q.y - odchylenie) / szer;
		float linia = smoothstep(-0.03,0.043,q.x)*(1.0 - smoothstep(0.33,0.69,x))
			* smoothstep(0.035,0.15,p.y)*(1.0-smoothstep(0.64,0.73,p.y));
		if (abs(h) < 2.85) {
			float uniesienie = 0.5 + 0.5*sin(faza - wiek + 0.24);
			float front = 0.26 + 0.74*uniesienie*uniesienie;
			float strumien = x - t*0.132;
			float wir = szum(vec2(strumien*9.5, h*1.35 - t*0.16));
			float d = h + (wir-0.5)*1.13;
			float opar = szum(vec2(19.0*strumien, d*3.93 + 0.17*t));
			float grzbiet = szum(vec2(strumien*23.0 + wir*1.6, d*5.7 + opar*1.72));
			float gaz = (0.032 + 0.32*opar*wir + 0.11*grzbiet*wir) * exp(-d*d);
			float pyly = ot_pyl(vec2(strumien*27.0, (q.y-odchylenie)*33.0+2.42),t,0.061);
			float bliskie = ot_pyl(vec2((x-0.094*t)*12.1, q.y*15.0 - odchylenie*13.0 + 0.39),t*0.74,0.047);
			float kurz = (0.59*pyly + 0.89*bliskie)*exp(-h*h*0.35);
			blask += linia*front*(vec3(0.34,0.59,0.29)*gaz + vec3(0.83,0.93,0.59)*kurz);
		}
	}
	// Cięższe drobiny lecą wprost w dół, aż docierają do dolnego korzenia.
	// Pojawiają się w kilku kępach pod rozdzielonymi blaszkami.
	if (q.y > -0.02 && q.y < 0.163 && abs(q.x) < 0.137) {
		float spadek = q.y - 0.28*q.x;
		float odchylenie = 0.25*wiatr*q.y + q.y*0.19*sin(t*1.84-13.4*q.y);
		float z = q.x+odchylenie;
		float pas = smoothstep(-0.02,0.019,spadek)*(1.0-smoothstep(0.092,0.135,spadek));
		pas *= 1.0-smoothstep(0.13,0.163,q.y);
		float grzyb = plama(vec2(z/0.04,0.0));
		float proszek = ot_pyl(vec2(z*51.6,spadek*27.8-2.37*t),t,0.058);
		float nitki = szum(vec2(z*96.0,spadek*14.5 - 1.12*t));
		float osyp = 0.65+0.35*sin(faza-6.0*spadek);
		blask += vec3(0.72,0.86,0.52)*osyp*pas*grzyb*(0.49*proszek + 0.046*nitki*nitki);
	}
	float plaski = plama((q-vec2(0.101,0.28))/vec2(0.196,0.041));
	blask += vec3(0.41,0.65,0.21) * (0.013 + grzybnia*0.59)*plaski*(zarodnia + 0.23*zyla);
	return blask;
}

// Łagodny wdech, silniejsze parcie, długie wytracanie prędkości.
// Każda porcja skroplonego oddechu ma własną fazę zależną od drogi.
float ot_pluca(float s) {
	float n = 0.5 + 0.5*sin(0.924*s + 0.12*sin(1.7*s));
	return n*n*(1.38 - 0.38*n);
}

vec3 ot_glaz(vec2 p, vec3 papier, float t, float wiatr) {
	if (p.x < 0.056 || p.x > 0.87 || p.y > 0.82) {
		return vec3(0.0);
	}
	vec2 q = (p - vec2(0.302,0.414))*vec2(OT_FORMAT,1.0);
	float x = max(q.x,0.0);
	float puls = puls_glebi;
	vec3 blask = vec3(0.0);

	// Wilgoć na twarzy i stopniu urwiska. Tylko te płaszczyzny, które
	// już łapią światło, rozjaśniają się podczas wydechu.
	if (q.x < 0.25) {
		float oddech = 0.17 + 0.83*puls;
		float profil = plama((q + vec2(0.013,0.01))/vec2(0.115,0.187));
		float lico = plama((q + vec2(0.199,0.141))/vec2(0.106,0.059));
		float mokry = smoothstep(0.008,0.15,papier.b);
		float wargi = plama(vec2(q.x-0.017, q.y+0.25*q.x)/vec2(0.046,0.014));
		blask += vec3(0.37,0.69,0.93) * (profil*(0.01+0.081*mokry)*oddech
			+ lico*mokry*ot_pluca(t+0.79)*0.065 + wargi*puls*0.19);
		blask += vec3(0.41,0.67,0.92)*plama((q-vec2(0.025,0.32))/vec2(0.185,0.055))
			* mokry*0.088*ot_pluca(t-0.52);
	}
	if (q.x < -0.015) {
		return blask;
	}

	// Za ustami zwalnia struga. Cząstki bliżej nieba stygną później.
	float wiek = x*(3.74+2.1*x);
	float zrodlo = t-wiek;
	float powietrze = ot_pluca(zrodlo);
	float cisnienie = 0.16 + 0.84*powietrze;
	float ogon = 1.0-smoothstep(0.34,0.838,x);
	float wydech = smoothstep(-0.015,0.025,q.x)*ogon*cisnienie;
	float zafalowanie = sin(zrodlo*1.41+x*6.53) + 0.44*sin(zrodlo*2.7 + x*3.0);
	float os = -0.24*x + x*(0.032*wiatr + 0.105*zafalowanie) - 0.082*x*x;
	float szer = 0.0071 + x*(0.226+0.024*sin(zrodlo*2.24));
	float h = (q.y - os)/szer;

	if (abs(h) < 3.8 && x < 0.838) {
		// Długie, zwężające się smugi i suche prześwity na ich obrzeżach.
		float s = -zrodlo;
		float wir = szum(vec2(s*1.27, h*0.84 + 0.27*t));
		float podzial = szum(vec2(s*2.18 - 0.13*t, h*1.51 + 1.7*wir));
		float w = h + (wir-0.5)*1.76 + (podzial-0.5)*0.75;
		float pioro = szum(vec2(s*3.07 + 2.74*wir, w*4.3 + 0.19*t));
		float wlosie = szum(vec2(s*4.91 + 2.6*podzial, w*11.74 + pioro*2.4));
		float detal = 0.28 + 0.44*pioro + 0.28*wlosie;
		float para = exp(-w*w*1.82) * (0.32+0.8*wir) * detal;
		float nurt = exp(-w*w*0.39) * (0.6*pioro + 0.4*podzial);
		float rozdzial = smoothstep(0.0,0.2,x);
		float grzywa = w + rozdzial*(0.92 + 0.52*wir + 0.34*cos(s*3.2));
		float smuga = exp(-grzywa*grzywa*3.1)*pioro*rozdzial;
		float opad = w - rozdzial*(0.96 + 0.49*podzial);
		smuga += exp(-opad*opad*4.9)*podzial*0.64*rozdzial;
		float rozproszenie = 1.0/(1.0 + 2.48*x);
		vec3 para_wodna = vec3(0.29,0.42,0.76)*(0.154*nurt + 0.245*smuga)
			+ vec3(0.55,0.78,0.93)*0.53*para*rozproszenie;
		blask += wydech*para_wodna;
	}
	if (x > 0.38) {
		float poglos = ot_pluca(t-3.17);
		float prog = plama((q-vec2(0.671,0.026))/vec2(0.165,0.175));
		float odbicie = smoothstep(0.008,0.19,papier.b);
		blask += vec3(0.20,0.47,0.84)*poglos*prog*odbicie*0.16;
	}

	// Chłodna mgła, która opadła na dno poprzedniego wydechu.
	if (x > 0.064 && x < 0.627 && q.y > -0.115 && q.y < 0.29) {
		float dol = plama((q-vec2(0.342,0.165))/vec2(0.176,0.084));
		float krawedz = smoothstep(0.095,0.18,x)*(1.0-smoothstep(0.48,0.595,x))
			* (1.0-smoothstep(0.212,0.272,q.y));
		vec2 dolina = vec2(q.x*6.8-t*0.97, q.y*19.0 + t*0.57 + 0.61*sin(q.x*13.0-t*1.65));
		float zwoj = szum(dolina);
		float wstega = szum(dolina*2.11 + 0.45*t);
		float spadek = ot_pluca(t-4.1);
		blask += vec3(0.20,0.4,0.57) * dol*krawedz*(0.021+0.096*spadek)*(zwoj*0.68+wstega*0.32);
	}
	return blask;
}

// Łuk błądzi między włóknami korony. Czerń wewnątrz dysku jest zachowana.
// Iloczyny kierunków zamiast kąta eliminują szew przy pełnym obrocie.
vec3 ot_zacmienie(vec2 p, vec3 papier, float t, float wiatr) {
	vec2 q = (p-vec2(0.5048,0.2232))*vec2(OT_FORMAT,1.0);
	float r = length(q);
	float d = r - 0.206;
	if (d < -0.003 || d > 0.635) {
		return vec3(0.0);
	}
	vec2 n = q/r;
	float a = 0.79*t + 0.19*sin(t*1.14) - 0.33;
	vec2 kier = vec2(cos(a),sin(a));
	float kat = dot(kier,n);
	float skos = dot(vec2(-kier.y,kier.x),n);
	float srebro = smoothstep(0.52,0.98,kat);
	float miedz = smoothstep(0.73,1.0,-kat);
	float zacienienie = 0.5+0.5*sin(2.94*d-4.1*skos+0.27*sin(t*1.08));
	vec3 barwa = vec3(0.52,0.72,0.93);
	vec3 blask = vec3(0.0);

	if (d < 0.203) {
		float przebicie = smoothstep(-0.003,0.005,d);
		float sila_luku = puls_glebi;
		float iskra = smoothstep(0.94,1.0,kat);
		vec2 styczna = vec2(-n.y,n.x);
		float splatanie = szum(3.21*n + vec2(t*0.33,-t*0.34));
		// Dwa pokłady wygiętych smug rozdzielone smugą cienia.
		vec2 luki = n + styczna*(0.11*splatanie + d*(2.1*d-2.31) + 0.033*sin(t*1.41));
		float bruzda = szum(9.71*luki + vec2(t*0.33,-t*0.49) - n*13.41*d);
		float piora = szum(34.56*luki + vec2(d*36.0 - t*0.69,d*18.0+t*0.49));
		float fala = szum(16.0*q + 3.5*luki + vec2(0.19*t,-0.43*t));
		float splot = (0.23 + 0.77*bruzda)*(0.48 + 0.52*piora);
		float nierownosc = d-0.0015*(bruzda-0.5);
		float skraj = exp(-abs(nierownosc)*287.0);
		float promien = exp(-abs(nierownosc)*35.0);
		float welon = exp(-d*d*148.0);
		float przerwa = smoothstep(0.32,0.79,fala*0.57+piora*0.43);
		float lancuch = skraj*(0.122+0.39*srebro+0.41*iskra)*przerwa;
		float pyl = promien*(0.112 + 0.39*srebro + 0.093*miedz)*splot;
		float pioropusz = welon*(0.013 + 0.126*srebro + 0.038*miedz)*splot*bruzda;
		vec3 refleks = mix(barwa,vec3(0.87,0.57,0.33),0.49*miedz);
		blask += przebicie*(refleks*(pyl+pioropusz) + vec3(0.77,0.85,0.91)*lancuch)*sila_luku;
		// Biały klin zakotwiczony w świetle wyłaniającym się zza tarczy.
		blask += vec3(0.63,0.73,0.8)*plama((q-vec2(0.1498,0.1445))/vec2(0.033,0.036))
			* (0.049+0.112*sila_luku+0.093*iskra)*przebicie;
	}

	// Skręcona warstwa dymu. Zmienia kontrast rozpoznawalnych gałęzi,
	// odbicie przesuwa się po blaszkach igieł i po osadzie na ziemi.
	if (d > 0.015) {
		float brzeg = smoothstep(0.015,0.068,d)*(1.0-smoothstep(0.32,0.632,d));
		float obrot = 0.57*t;
		vec2 kier_wiatru = vec2(cos(obrot),sin(obrot));
		vec2 poglos = vec2(dot(n,kier_wiatru), dot(n,vec2(-kier_wiatru.y,kier_wiatru.x)));
		float sloje = szum(5.6*poglos + vec2(7.7*d,-4.21*d));
		float cien_lasu = (sloje-0.52)*0.42 - 0.153*zacienienie;
		float pigment = dot(papier,vec3(0.18,0.42,0.4));
		float mokry = smoothstep(0.003,0.17,pigment);
		float przygasa = 0.009 + 0.107*mokry;
		blask += brzeg*(papier*cien_lasu + barwa*przygasa*(0.84*srebro+0.27*miedz)*(0.37 + sloje));
		if (d < 0.156) {
			// Włókna pyłu podrywane na skraju cienia idą stycznie, coraz szybciej.
			// Obie składowe wirującej bazy obracają się bez prostego cięcia na szwie.
			float obr = 0.45*t + 1.64*d;
			vec2 wir = vec2(cos(obr),sin(obr));
			vec2 pyl = vec2(dot(q,wir),dot(q,vec2(-wir.y,wir.x)));
			float luska = ot_pyl(pyl*17.5, 0.76*t, 0.043);
			float brud = smoothstep(0.0,0.037,d)*(1.0-smoothstep(0.087,0.156,d));
			blask += brud * luska * (srebro*0.29 + miedz*0.14) * barwa;
		}
	}
	return blask;
}

vec3 otchlan(vec2 p, vec3 papier, float t, float wiatr, float sila, int nr) {
	vec3 v = vec3(0.0);
	if (nr == 8) {
		v = ot_kurhan(p,papier,t,wiatr);
	} else if (nr == 9) {
		v = ot_glaz(p,papier,t,wiatr);
	} else if (nr == 10) {
		v = ot_zacmienie(p,papier,t,wiatr);
	}
	return v*sila;
}
