// Wiatr porusza wierzchołkami łodyg i tkaniny. Obraz za nimi się nie przesuwa.
shader_type canvas_item;
render_mode unshaded, blend_mix;

uniform sampler2D zakotwiczenia : filter_nearest, repeat_disable;

uniform float czas;
uniform float podmuch;
uniform float sila;

varying vec2 miejsce;
varying vec2 rodzaj;
varying vec3 ton;
varying float krycie;

// UV wzdłuż pasma i w poprzek grzbietu.
// Tablica wierzchołków zawiera nasadę, długość i podatność oraz UV, materiał i fazę.
vec2 obroc(vec2 p, float kat) {
	float c = cos(kat);
	float s = sin(kat);
	return vec2(c*p.x-s*p.y, s*p.x+c*p.y);
}

float szum_wlokna(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*vec3(.1231,.1701,.1377));
	v += dot(v,v.yzx+31.71);
	return fract((v.x+v.y)*v.z);
}

float slad(vec2 p) {
	vec2 a = floor(p);
	vec2 b = fract(p);
	b = b*b*(3.0-2.0*b);
	return mix(
		mix(szum_wlokna(a), szum_wlokna(a+vec2(1,0)), b.x),
		mix(szum_wlokna(a+vec2(0,1)), szum_wlokna(a+vec2(1)), b.x), b.y);
}

// Sprężyste podparcie pnia i późna odpowiedź końcówek gałęzi.
vec2 zegnij(vec2 p, vec4 korzen, float faza, float t) {
	vec2 promien = p - korzen.xy;
	float u = min(length(promien) / korzen.z, 1.3);
	float wiatr = .58 * podmuch + .48 * sin(t*1.93+faza-1.6*u)
		+ .23 * cos(t*3.67-faza-2.76*u) + .13 * sin(t*4.83+faza*.77-u*3.9);
	return korzen.xy + obroc(promien, wiatr*korzen.w*u*sila);
}

vec2 profil_wstegi(float droga, float faza, float t, float pasmo, float odchylenie) {
	// Całkujemy jednostkową styczną po długości. Wstęga zachowuje długość
	// w czasie podmuchu, a jej równoległe włókna biegną wspólnie od supła.
	float kat = 0.0;
	vec2 przesuniecie = vec2(0.0);
	for (int k=0;k<11;k++) {
		float u = droga * ((float(k)+.5)/11.);
		float fala = .44*sin(7.21*u-3.33*t+faza)+.19*cos(11.62*u-5.3*t+faza*1.9)
			+ .115*sin(19.2*u-t*6.66+faza*.9);
		kat = .23+.51*pasmo-.27*pasmo*u+.18*sin(u*8.6+faza)+.11*u
			+ sila*(.115*podmuch+(.39+u*.44)*fala+odchylenie*u*u);
		przesuniecie += vec2(-cos(kat), sin(kat));
	}
	return przesuniecie * (droga/11.);
}

// To samo migotanie co w Szlaku. Świeca we wnęce brzozy jest drugą
// lampą, kaganek na murze pierwszą.
float drgnienie(float t, float faza) {
	return sila*(.52*sin(t*2.7+faza)+.31*sin(t*5.13+.9)+.17*sin(t*10.6+1.6));
}

void vertex() {
	float t = czas;
	ivec2 adres = ivec2(UV);
	vec4 z = texelFetch(zakotwiczenia, adres, 0);
	vec4 parametry = texelFetch(zakotwiczenia, adres + ivec2(1,0), 0);
	UV = parametry.xy;
	rodzaj = parametry.zw;
	float typ = rodzaj.x;
	float faza = rodzaj.y;
	bool blaszka = z.z < 0.;
	z.z = abs(z.z);
	vec2 p = VERTEX.xy;
	float u = UV.x;
	float v = UV.y;
	vec3 barwa = COLOR.rgb;
	krycie = COLOR.a;
	if (abs(typ) > .5 && abs(typ) < 4.5) {
		// 1 źdźbła i liście, 2 bluszcz, 3 wierzba, 4 okap strzechy.
		p = zegnij(p,z,faza,t);
		if (blaszka) {
			float szelest = sin(5.83*t+faza+z.x*.013+.061*p.y-.043*p.x-u);
			p += vec2(1.63,-.64)*szelest*u*u*sila;
		}
		float refleks = sin(2.71*t+faza+u*.72-z.x*.017)*.22 + .09*cos(4.31*t-faza-u);
		barwa *= 1.0+sila*refleks;
		if (abs(typ)>1.5 && abs(typ)<2.5) {
			float w = drgnienie(t*2.4,0.);
			vec2 d = p-vec2(955.+podmuch*6.,422.-w*6.);
			float lampa = exp(-.000042*dot(d,d));
			if (typ < 0.) {
				// Na luźno zwisających końcach cień odsuwa się od blaszki.
				p += normalize(d)*(.76+10.*clamp(length(p-z.xy)/z.z,0.,1.));
				barwa = vec3(.008,.015,.029);
				krycie *= .42*lampa*(1.+.21*w);
			} else {
				barwa += vec3(.39,.17,.025)*lampa*(.64+.36*v)*(.74+.26*w);
			}
		}
		if (abs(typ)>2.5 && abs(typ)<3.5) {
			// Wspólny ruch z ognikiem na stawie. Seledynowy brzeg liści
			// trafia do wody razem z gałązką.
			float sek = t*1.06;
			vec2 ognik = vec2(1031.6+21.74*sin(1.52*sek)+6.69*sin(3.17*sek),
				429.1+12.23*sin(2.21*sek)+5.65*cos(4.13*sek));
			float plama = exp(-.000046*dot(p-ognik,p-ognik));
			float puls = .55+.23*sin(2.51*sek)+.19*cos(3.43*sek);
			barwa += vec3(.068,.17,.15)*plama*puls*(.64-.36*v)*sila;
		}
		if (typ < -2.5) {
			float glebia = max(0.,374.-p.y);
			p.y = 378. + .85*glebia;
			p.x += (1.7*sin(p.y*.51+t*2.)+2.55*cos(p.y*.17-t*1.6))*(.5+.003*glebia);
			barwa *= vec3(.48,.72,.69);
			krycie *= .54*(1.-smoothstep(20.,167.,glebia));
		}
	} else if (typ>4.5 && typ<5.5) {
		// Dwa pasma wełny oraz rozprute nitki na ich końcach. Zmiana
		// skrętu odsłania chłodny wierzch i rdzawą stronę od świecy.
		float pasmo = 1.-step(300.,z.z);
		vec2 krzywa = profil_wstegi(u, faza,t,pasmo,z.w);
		float skret = .9*sin(7.8*u-3.7*t+faza)+.24*cos(17.*u-t*6.+faza);
		float szerokosc = .56+.44*abs(cos(1.58*skret*sila));
		p = z.xy+z.z*krzywa + vec2(p.x,p.y*szerokosc);
		float grzbiet = .5+.5*sin(u*10.4-3.33*t+faza-v*.86);
		barwa *= .73+.54*(grzbiet-.5)*sila;
		float kontra = smoothstep(.1,.98, -v)*grzbiet;
		float blask = exp(-.000061*dot(p-vec2(1064,353),p-vec2(1064,353)));
		blask *= .89+.18*drgnienie(t*1.65,2.13);
		barwa += vec3(.22,.18,.21)*kontra*.57+vec3(.56,.14,.006)*blask*smoothstep(-.1,1.,v);
	} else if (typ>5.5 && typ<6.5) {
		// Krótkie mokre frędzle. Górna krawędź siedzi na płocie.
		float nacisk = podmuch*.57+.45*sin(2.53*t-1.81*u+faza)+.19*sin(t*5.13-4.1*u+.41*faza);
		float kat = -z.w*sila*u*nacisk;
		p = z.xy + obroc(p-z.xy,kat);
		barwa *= .91+.19*sila*sin(3.12*t-3.*u+faza+v*.63);
		krycie *= .87*smoothstep(0.,.29,u);
		// Dwa skrawki całunu leżą w zasięgu zielonego światła hub.
		if (z.x>830. && z.x<1050.) {
			float puls = .5+.5*sin(.92*t+.12*sin(2.07*t)+.48);
			float plama = exp(-.000043*dot(p-vec2(1118,459),p-vec2(1118,459)));
			barwa += vec3(.079,.135,.041)*plama*puls*puls*sila*(.7+.3*v);
		}
	} else if (typ>6.5) {
		// Dwie strony liścia w upadku. Ciężar przeważa nad podmuchem
		// przy końcu lotu. Każdy obrót odsłania inny skrawek pigmentu.
		float wiek = fract(t*z.w+faza);
		float a = wiek*29.31+faza*2.;
		float sklon = cos(a*1.39+.34*sin(a));
		p.y *= sklon;
		p = obroc(p, .85*sin(a*.6)-.4);
		p += z.xy + vec2(-wiek*253.+32.*sila*sin(a*.78)+sila*27.*podmuch,
			z.z*(.63*wiek+.37*wiek*wiek)-6.*sin(a*1.45));
		barwa *= .44+.75*max(0.,sklon);
		krycie *= (.46+.54*sila)*smoothstep(0.,.08,wiek)*(1.-smoothstep(.85,1.,wiek));
	}
	miejsce = p;
	ton = barwa;
	VERTEX = p;
}

void fragment() {
	vec3 barwa = ton;
	float a = krycie;
	if (rodzaj.x < .5 && rodzaj.x > -.5) {
		// Podmalówka ocienionych pni za swobodnymi końcami. Węzeł
		// pozostaje na brzozie. Ziarno tej warstwy nie porusza się.
		vec2 q = miejsce;
		float kora = slad(vec2(q.x*.033 - q.y*.004, q.y*.0057));
		float farba = slad(vec2(q.x*.213 + q.y*.095, q.y*.079));
		// Dwie brzozy w głębi mają własne pochylenie i pas światła.
		float x = q.x+q.y*.093+2.7*farba;
		float prawa = 1.-smoothstep(4.,14.,abs(x-957.));
		float lewa = 1.-smoothstep(5.,21.,abs(x-732.));
		float ryty = slad(vec2(q.x*.38+q.y*.21,q.y*.16));
		float brzeg = smoothstep(.49,.72,ryty)-smoothstep(.72,.93,ryty);
		float pnie = (prawa*.63+lewa)*(.34+farba*.8+.36*brzeg);
		float skraj = 1.-smoothstep(.0,85.,length(q-vec2(760.,350.)));
		barwa = vec3(.014,.025,.038)+vec3(.012,.018,.026)*kora+vec3(.009,.014,.017)*farba;
		barwa += vec3(.101,.123,.128)*pnie+vec3(.01,.048,.057)*skraj;
		barwa += vec3(.006,.011,.014)*(brzeg-.25);
		a *= (1.-smoothstep(.64,1.,abs(UV.y)))*smoothstep(0.,.095,UV.x)*(1.-smoothstep(.91,1.,UV.x));
	} else {
		// Kierunkowe włosie pozostaje na powierzchni. Przy ostrym skrócie
		// ograniczamy kontrast cieńszych kresek do rozdzielczości piksela.
		bool welna = rodzaj.x>4.5 && rodzaj.x<6.5;
		vec2 w = UV * (welna ? vec2(rodzaj.x<5.5 ? 24. : 9., 3.9) : vec2(2.4,2.1));
		w.x += .79*UV.y;
		w.y += .27*sin(UV.x*17.+rodzaj.y);
		float powloka = slad(w + rodzaj.y);
		float ryty = slad(w*vec2(1.3,1.8) - rodzaj.y);
		float wygaszenie = clamp(fwidth(UV.y),.16,1.);
		float ruch = 1.-smoothstep(.58,2.,fwidth(w.y));
		barwa *= 1.+(.57*(powloka-.5)+.31*(ryty-.5))*ruch;
		if (welna) {
			float spod = smoothstep(.47,.66,powloka);
			float grzbiet = smoothstep(.49,.65,powloka)-smoothstep(.65,.78,powloka);
			barwa *= 1.+ruch*((spod-.5)*.24+.18*grzbiet);
			barwa += vec3(.077,.059,.074)*grzbiet*ruch*smoothstep(.35,.91,ryty);
		}
		float krawedz = smoothstep(1.-wygaszenie,1.,abs(UV.y));
		a *= 1.-krawedz*.71;
		if (rodzaj.x < -2.5) {
			float tafla = slad(vec2(miejsce.x*.029, miejsce.y*.52-czas*.62));
			a *= .34+.69*smoothstep(.22,.74,tafla);
			barwa += vec3(.02,.07,.07)*smoothstep(.72,.93,tafla);
		}
	}
	COLOR = vec4(barwa,clamp(a,0.,1.));
}
