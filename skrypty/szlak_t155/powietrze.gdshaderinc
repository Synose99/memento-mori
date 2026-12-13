// Warstwy światła. Malowidło zawsze jest próbkowane w UV, ruchem objęte są
// osobno przesuwane cienie, odbicia wody i rozproszenie w wilgotnym powietrzu.
uniform float podmuch;
uniform float sila_ruchu = 1.0;
uniform float rozblysk;
uniform float rytm;
uniform float oddech_lampy;

float pasmo(float x, float r) {
	return 1.0 - smoothstep(0.0, r, abs(x));
}

float zakres(float x, float a, float b, float margines) {
	return smoothstep(a-margines, a, x) * (1.0 - smoothstep(b, b+margines, x));
}

// Różne długości pociągnięć wzdłuż pasm. Drobne włosie porusza się razem
// z obłokiem. Gęste zawirowania kształtujemy tylko przy jego krawędzi.
float wlokno(vec2 q) {
	float k = szum(q);
	q += vec2(0.63,-0.79)*k;
	return k*0.52 + szum(q*vec2(2.6,2.3))*0.32 + szum(q*vec2(5.3,8.0))*0.16;
}

vec3 przy_ziemi(vec2 p, float t, float s, float pigment) {
	float y = p.y-ziemia;
	if (y < -0.29 || y > 0.079) {return vec3(0.0);}
	float x = p.x;
	float t1 = t * (0.038 + mgla*0.27) * kierunek;
	float odchyl = szum(vec2(5.8*x - t1*1.1,t*0.11)) - 0.5;
	float v = y + 0.128 + 0.052*odchyl;
	float ruch = x - t1 * 0.67;
	float szerokosc = 0.080 + 0.018*cos(6.7*ruch);
	float pas = pasmo(v,szerokosc);
	float m = wlokno(vec2(ruch * 5.2, v*29.0 - 0.24*t));
	float mokro = smoothstep(0.28,0.8,m);
	float mgielka = pas*(mokro-0.21) * (0.036 + mgla*0.68);
	float drugi = pasmo(y+0.043-odchyl*0.024,0.057);
	float kurz = szum(vec2(x*8.3 - t1*12.3, y*57.0+t*0.19));
	float d = drugi*(kurz-0.41)*(0.018 + mgla*0.20);
	// Jasne smugi wygasają na bliższych, nieoświetlonych powierzchniach.
	float topografia = (miejsce == 6) ? zakres(x,.23,.73,.11) : 1.0;
	return vec3(0.66,0.86,1.0) * (mgielka*topografia + d) * s * (0.59+min(pigment,0.18)*2.8);
}

vec3 okno_chmur(vec2 p,vec2 centrum,vec2 rozmiar,float t,float s,vec3 farba) {
	vec2 g = (p-centrum) / rozmiar;
	float maska_chmur = pasmo(g.y+g.x*.24,1.0)*pasmo(g.x,1.0);
	if (maska_chmur<0.001) { return vec3(0.0); }
	vec2 q = vec2(p.x*7.7,p.y*19.0+p.x*9.3);
	q += vec2(-t*0.49,0.064*t);
	float m = wlokno(q);
	float drugi = szum(vec2(.6*q.x - .06*t,.4*q.y + .08*t));
	float krycie = smoothstep(0.25,0.71,m*0.65+drugi*0.35);
	return (vec3(.049,.074,.082)+farba*.36)*(0.54-krycie)*maska_chmur*s;
}

// Zaburzenia powierzchni wody, mierzone w niewielkiej perspektywie.
float krag(vec2 d, float wiek, float r) {
	float rozmiar = length(d*vec2(1.0,5.6));
	float a = rozmiar - r*sqrt(wiek);
	float wzor = pasmo(a,.0027) - 0.34*pasmo(a+.003,.0036) + .36*pasmo(a+.008,.003);
	return wzor*smoothstep(.0,.076,wiek)*(1.0-smoothstep(.21,1.0,wiek));
}

float lustro(vec2 p, float t, float rozstaw) {
	vec2 q = vec2(p.x*36.0, p.y*353.0);
	float grzbiet = szum(q*vec2(.65,.23)+vec2(-.33*t,.54*t));
	float z = szum(q + vec2(-.56*t,1.5*t) + grzbiet*vec2(2.0,1.5));
	float bruzda = sin(q.y*rozstaw+z*4.9-t*3.4);
	float odblask = smoothstep(.49,.73,z)*smoothstep(.15,.83,bruzda);
	return (odblask*1.08+z*.44+grzbiet*.45-.54);
}

vec3 starorzecze(vec2 p,vec3 pigment,float t,float s) {
	vec3 b = vec3(.71,.95,.93);
	vec3 m = okno_chmur(p,vec2(.411,.25),vec2(.37,.21),t,s,pigment);
	if(p.y>.29 && p.y<.62) {
		float y = p.y + .033*sin(14.1*p.x+1.6);
		float pas = pasmo(y-.44,.071)*.68+pasmo(y-.54,.061);
		float welon = wlokno(vec2(p.x*5.7-.41*t,p.y*34.7+.23*t));
		m += b*pas*pasmo(p.x-.49,.37)*(welon-.43)*.182*s;
	}
	if(p.y>.605 && p.y<.712) {
		float y = p.y-.672;
		float brzeg = zakres(p.x,.43,.65,.054)*pasmo(y,.039);
		float srodek = pasmo(p.x-.54+.011*sin(2.41*t+54.0*y),.092);
		float fala = lustro(p,t,1.53);
		float f = krag(p-vec2(.49,.676),fract(t*.43),.040) + krag(p-vec2(.584,.668),fract(.36*t+.4),.035);
		m += brzeg*b*((.082+.28*srodek)*fala+.19*f)*s;
	}
	m += b*plama((p-vec2(.50,.81))/vec2(.19,.084))*rytm*.026*s;
	return m;
}

vec3 brzezina(vec2 p,vec3 pigment,float t,float s) {
	float wilgoc = .5+.5*podmuch;
	float strumien = p.x-.16 - .44*(p.y-.17);
	// Otwarte niebo pomiędzy brzozami. Tło pod koronami zacienia
	// naprzemiennie przeciwległe strony pni i ostre pasy na ścieżce.
	float strzep = sin(t*.93+p.x*5.3)*.008 + .009*podmuch;
	float q = strumien+strzep*(.45+p.y);
	float luka = szum(vec2(q*22.0-t*.17,t*.23+3.12));
	float promienie = pasmo(q,.054) + .51*pasmo(q+.107,.044) + .79*pasmo(q-.091,.028);
	float zanik = zakres(p.y,.23,.64,.105)*pasmo(strumien,.29);
	vec3 m = vec3(.53,.81,.97) * s * zanik * (0.013 + 0.053*luka) * promienie;
	float k = smoothstep(.57,.715,p.y);
	float plamy = szum(vec2(12.5*(p.x-.97*p.y)-t*.54+wilgoc*0.17,4.0*p.y+.2*t));
	m += pigment*s*((luka-.48)*.53*pasmo(p.x-.3,.65)*(1.0-k) + (plamy-.48)*k*.92);
	m += vec3(.86,.34,.105)*plama((p-vec2(.629,.344))/vec2(.04,.107))*oddech_lampy*s*.093;
	return m;
}
