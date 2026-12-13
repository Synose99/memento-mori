// Kształt płomienia zwęża się nad knotem. Gorąca smuga wygina się
// i rozpada w kierunku, w którym wiatr niesie iskry.
vec3 ogien_lampy(vec2 p, vec2 knot, float r, float t, float s) {
	vec2 d = vec2((p.x-knot.x)*proporcje,knot.y-p.y)/r;
	if (abs(d.x)>.145 || d.y<-.024 || d.y>.245) { return vec3(0.0); }
	float h = max(0.0,d.y);
	float w = podmuch;
	float szczyt = .044+.009*oddech_lampy+.007*sin(t*7.61);
	float fala = .21*sin(4.5*t-h*90.0)+.07*sin(8.76*t-121.0*h);
	float os = d.x - h*(.42*w+fala);
	float energia = (1.0-smoothstep(.0,szczyt,h));
	float paliwo = szum(vec2(os*117.0,h*74.0-t*3.1));
	float jezyk = pasmo(os+.002*(paliwo-.5),.002+.008*energia) * zakres(d.y,.004,szczyt-.011,.009);
	float bok = pasmo(os-.006,.005) * zakres(d.y,.004,szczyt*.54,.008);
	float rdz = pasmo(os+.002,.005) * zakres(d.y,.001,szczyt*.42,.007);
	float cieplo = plama(vec2(os/.026,(h-.013)/.041))*smoothstep(-.02,.0,d.y);
	vec3 m = vec3(.99,.31,.053) * ((jezyk+0.54*bok)*(.83+.27*paliwo)+cieplo*(.22+.12*oddech_lampy)) + vec3(1.,.79,.23)*rdz;
	if(h>.018 && r>0.75) {
		float szer = .013+h*.25;
		float x = d.x - h*(.22*w+.17*sin(1.43*t-33.0*h)+.17);
		float skret = wlokno(vec2(x/szer*1.6,h*18.0-t*1.23));
		float dym = pasmo(x,szer*1.56)*smoothstep(.26,.7,skret)*zakres(h,.065,.150,.047);
		m += mix(vec3(.25,.135,.08),vec3(.11,.15,.18),smoothstep(.02,.127,h))*dym*.56;
	}
	return m*s;
}

vec3 brama(vec2 p,vec3 farba,float t,float s) {
	vec3 m = okno_chmur(p,vec2(.17,.198),vec2(.31,.17),t*.93,s,farba);
	m += ogien_lampy(p,vec2(.571,.465),1.22,t,s);
	float y = p.y;
	vec2 d = p-vec2(.569,.444);
	float zasieg = plama(d/vec2(.127,.241));
	float plytki = smoothstep(.015,.19,farba.r)*.88+.12;
	float w = sin(t*2.7+17.0*d.y);
	float mig = oddech_lampy*.7+.29*w;
	m += vec3(.94,.44,.17)*zasieg*mig*(.092+.101*plytki)*s;
	if(y>.6) {
		float x=p.x-.562 + (y-.64)*.162 + podmuch*.013;
		float k = szum(vec2(p.x*39.0,y*106.0));
		float odbicie = pasmo(x+.022*(k-.5),.033+.17*(y-.56))*pasmo(y-.738,.216);
		m += vec3(.96,.54,.27)*odbicie*s*(.49+k)*(.032+.125*mig);
	}
	// Pod dwiema przerwami w murze przesuwa się ta sama ławica mgły.
	if(y>.31 && y<.566 && p.x>.618) {
		float okno = zakres(p.x,.636,.772,.012) + smoothstep(.898,.95,p.x);
		float b = wlokno(vec2(p.x*9.1-t*.54,y*42.0+t*.17));
		m += vec3(.38,.57,.72)*okno*s*pasmo(y-.414-.15*(p.x-.71),.079)*smoothstep(.3,.72,b)*.069;
	}
	return m;
}

vec3 mielerz(vec2 p,vec3 farba,float t,float s) {
	float y = p.y;
	float h = .548-y;
	float x = p.x;
	float dech = rytm*.5+.5;
	vec3 m = vec3(0.0);
	if(h>-.012 && x<.75) {
		// Dwa strumienie wydobywają się spod darni i rozdzielają w górze.
		float r = max(0.0,h);
		float szer = .008+r*.19;
		float os = .1585+.60*r-.013*sin(30.0*r)+.34*r*podmuch;
		os += (.007+.023*r)*sin(r*40.0-t*1.8)*smoothstep(0.,.131,r);
		float d = (x-os)/szer;
		float f = wlokno(vec2(d*.74+3.1,h*14.-t*1.74));
		float g = szum(vec2(d*4.1+f*3.1,r*34.7-t*3.8));
		float z = f*.73 + .27*g;
		float dym = pasmo(d+.65*(z-.5),1.68)*smoothstep(.19,.67,z);
		float pyl = pasmo(d-.54+.35*sin(t-h*27.0),.78)*smoothstep(.35,.68,g);
		float wylot = smoothstep(-.01,.018,h)*(1.0-smoothstep(.247,.553,r));
		float barwnik = (dym+.29*pyl)*wylot;
		m += mix(vec3(.34,.103,.057),vec3(.19,.215,.237),smoothstep(.0,.103,r))*barwnik*s*(.72+.3*dech);
		m -= .61*farba*pasmo(d,1.43)*(1.0-z)*wylot*s;
	}
	if(x<.456 && y>.589) {
		float b = szum(vec2(x*56.-t*.62,73.*y+1.6*t));
		float zar = pasmo(x-.189,.134)*pasmo(y-.701,.037);
		float szczelina = pasmo(y-.705+.009*b,.009)*smoothstep(.021,.071,farba.r-farba.b);
		float iskra = pasmo(fract(x*4.4-t*.15)-.5,.18);
		float wicher = (.37+dech*.69)*(.38+1.08*b);
		m += vec3(1.,.18,.024)*s*zar*((b-.23)*.39 + 1.31*szczelina*wicher +.18*iskra);
		m += vec3(.83,.19,.09)*s*(wicher-.46)*plama((p-vec2(.202,.753))/vec2(.146,.073))*.165;
		m += ogien_lampy(p,vec2(.174,.706),.71,t*1.15,s)*(.46+.49*dech);
		m += ogien_lampy(p,vec2(.206,.706),.52,t*.86+2.6,s)*(.58+.27*b);
	}
	if(y>.18 && y<.77) {
		float pas = pasmo(y-.463+.085*sin(x*5.2+t*.38),.157);
		float lot = wlokno(vec2(x*5.3-.67*t,y*14.7+1.5*x+.2*t));
		m += vec3(.98,.68,.55)*pas*(lot-.46)*.066*s;
	}
	return m;
}

vec3 strzecha(vec2 p,vec3 farba,float t,float s) {
	vec3 m = ogien_lampy(p,vec2(.2746,.521),.84,t,s);
	float k = .74*rytm+.46*oddech_lampy;
	float u = p.x, v = p.y;
	float oprawa = plama((p-vec2(.28,.537))/vec2(.105,.157));
	float drewno = smoothstep(.01,.092,farba.r);
	float drzwi = zakres(u,.277,.341,.008)*zakres(v,.353,.654,.011);
	float mrok = smoothstep(.37,.6,szum(vec2(u*16.7+t*.96, .4+t*.16)));
	float przeswit = (.33+.44*mrok+.28*rytm);
	m += vec3(1.,.433,.148)*s*(oprawa*drewno*k*.172 + drzwi*przeswit*.057);
	float odleglosc = v-.664;
	if(odleglosc>-.05) {
		float szarosc = szum(vec2(u*63.,v*175.));
		float x = u-.282 - odleglosc*1.11 + .019*podmuch;
		float smuga = pasmo(x,.039+max(odleglosc,0.)*.506)*pasmo(odleglosc,.265)*smoothstep(-.05,.011,odleglosc);
		m += vec3(1.,.51,.18)*s*smuga*(k+.28)*(.134+.068*szarosc);
	}
	m += farba*s*pasmo(v-.38,.37)*(szum(vec2(u*6.5-t*.37,v*4.0+.29*t))-.5)*.51;
	return m;
}
