// Nad kładką i za nią pada z mniejszej odległości kątowej.
// Poniżej jej krawędzi zbierają się duże, ciężkie krople.
float ulewa(vec2 p,float t,float odleglosc,float predkosc,float pochylenie) {
	vec2 q = vec2(p.x+pochylenie*p.y, p.y) * vec2(101.,4.67)*odleglosc;
	// Niezależny początek i prędkość każdej strugi zapobiegają poziomym pasom.
	float warstwa = hash(vec2(floor(q.x),15.39));
	q.y += warstwa - t*predkosc*(.86+.25*warstwa);
	vec2 komorka = floor(q);
	vec2 uv = fract(q);
	float s = hash(komorka+vec2(4.4,22.0));
	float x = .19+.62*hash(komorka);
	float dl = .043+.068*fract(s*82.1);
	float deszcz = pasmo(uv.x-x,.072*odleglosc)*pasmo(uv.y-.18-.64*fract(17.43*s),dl);
	return deszcz * smoothstep(.49,.94,s);
}

vec3 wawoz(vec2 p,vec3 farba,float t,float s) {
	float y = p.y;
	float kier = .067-.021*podmuch;
	float ziemia_wawozu = smoothstep(.613,.745,y);
	float glebia = zakres(p.x,.27,.68,.229);
	float korona = pasmo(p.x-.604+.329*(y-.264),.273);
	float promien = korona*zakres(y,.335,.646,.103);
	float chmura = wlokno(vec2(p.x*7.3+t*.72,y*15.0+p.x*9.7-.41*t));
	float smuga = promien*(.5+chmura);
	vec3 m = vec3(.51,.68,.93)*smuga*(rozblysk*.113 + .071*(chmura-.48));
	// Długie, chłodne przejaśnienie dociera do mokrego łupku.
	float mokre = smoothstep(.029,.31,farba.b);
	m += vec3(.57,.74,.96)*rozblysk*(.021+.147*mokre);
	float wichura = .68+.32*rytm;
	float krople = ulewa(p,t,1.19,3.8,kier)*.115*glebia*zakres(y,.243,.64,.029);
	krople += ulewa(p+vec2(.197,.0),t,.78,3.4,kier+.027)*.265*(1.0-smoothstep(.72,.93,y));
	m += vec3(.62,.85,1.0)*krople*wichura*(.9+.66*rozblysk+.44*korona);
	if (y>.194 && y<.894) {
		// Jedna kropla ma wspólny zegar spadania, rozbryzgu i pierścienia.
		float x = p.x;
		float pas = floor(x*10.);
		float los = hash(vec2(pas,10.38));
		float d = x-(pas+.44+los*.19)*.1;
		float struga = 0.0;
		if(pas>=2.0 && pas<8.0) {
			float okres = 1.36+1.6*los;
			float a = fract((t+pas*4.76)/okres)*okres;
			float upadek = .67+.14*fract(7.46*los);
			float start = .213+.012*sin(4.5*los);
			float koniec = .714+.104*los;
			float v = clamp(a/upadek,.0,1.0);
			float v2 = v*v;
			float zakret = d+.004*v2;
			float odchyl = y-mix(start,koniec,v2);
			if (a<upadek) {
				struga = pasmo(zakret,.00157)*pasmo(odchyl,.004+v2*.022);
			} else {
				float f = (a-upadek);
				float r = min(1.0,f*2.7);
				float lopata = abs(zakret)-.015*r;
				float py = y-koniec+.020*4.0*r*(1.0-r);
				struga = .64*pasmo(lopata,.0018)*pasmo(py,.004)*(1.0-r);
				struga += .38*krag(vec2(zakret,y-koniec),min(1.0,1.58*f),.036);
				struga += .73*plama(vec2(zakret/.010,(y-koniec)/.003))*exp(-f*22.0);
			}
			m += vec3(.59,.80,.97)*.66*struga;
		}
	}
	float lustra = pasmo(p.y-.771,.124)*pasmo(p.x-.656,.357);
	if (lustra>.0) {
		float refleks = lustro(p,t,2.1);
		m += vec3(.62,.83,.94)*lustra*(.065*refleks+.069*rozblysk);
	}
	return m*s;
}

// Odsłonięcie toni pod trzema oryginalnymi knotami. Dookoła zostaje
// namalowana łuna. Wędrujące ogniki i ich blask liczymy już osobno.
vec3 ton_stawu(vec2 p,vec3 papier) {
	if (p.x<.539 || p.x>.683 || p.y<.348 || p.y>.50) return papier;
	float srodek = zakres(p.x,.61,.628,.012)*zakres(p.y,.391,.486,.015);
	float lewy = zakres(p.x,.568,.58,.008)*zakres(p.y,.438,.484,.012);
	float prawy = zakres(p.x,.653,.66,.009)*zakres(p.y,.433,.485,.013);
	float knot = max(srodek,max(lewy,prawy));
	vec3 woda = min(papier,vec3(.009,.027,.028));
	return mix(papier,woda,knot);
}

vec3 ogniki(vec2 p, float t, float s) {
	vec3 m = vec3(0.);
	vec3 zielen = vec3(.36,.86,.72);
	float y = p.y;
	float x = p.x;
	if(y<.302 || y>.677 || x<.19 || x>.91) {return m;}
	float tafla = zakres(x,.34,.78,.103)*zakres(y,.487,.604,.019);
	float fala = lustro(p,t*.81,1.4);
	if (tafla>.0) {
		float grzbiet = krag(p-vec2(.532,.559),fract(t*.226+.67),.081);
		grzbiet += .74*krag(p-vec2(.691,.537),fract(t*.28+.21),.074);
		grzbiet += .65*krag(p-vec2(.462,.511),fract(t*.36),.063);
		m += zielen * tafla * (.029*fala+.092*grzbiet);
	}
	float l = pasmo(y-.450+.013*sin(9.*x+t*.93),.052);
	float ruch = wlokno(vec2(x*7.4-.33*t,y*32.0+.1*t));
	m += vec3(.39,.64,.58)*l*pasmo(p.x-.556,.31)*smoothstep(.31,.78,ruch)*.082;
	m *= s;
	if (x>.535 && x<.7) {
		for(int j=0;j<3;j++) {
			float i = float(j);
			float w = (j==0)?1.0:.68;
			float u = t*(1.06+.23*i)+i*2.04;
			float jasnosc = .55+.23*sin(2.51*u)+.19*cos(3.43*u);
			float x0 = (j==0)?.617:((j==1)?.5715:.6565);
			float y0 = (j==0)?.471:.475;
			float dx = .013*sin(u*1.52)+.004*sin(3.17*u);
			float dy = .013*sin(2.21*u)+.006*cos(4.13*u)-.015;
			vec2 serce = (j==0) ? zrodla[0].xy : vec2(x0+dx*w,y0+dy*w);
			vec2 d = (p-serce)*vec2(proporcje,1.0)/w;
			// Płomyk ma jasny ogon i dwa cieńsze, skręcające się włókna.
			// Górna część reaguje z opóźnieniem na ruch jego podstawy.
			float h = (serce.y-y)/(.058*w);
			float wstega = smoothstep(-.17,.08,h)*(1.-smoothstep(.26,1.0,h));
			float z = clamp(h,0.,1.0);
			float zakret = 7.3*z-u*2.7+.42*sin(u*3.1+z*13.4);
			float strumien = x-serce.x - w*(.0075*sin(zakret)*sin(z*2.27)+.013*z*z*podmuch);
			float palec = strumien-.0031*w*sin(11.*z+u*3.1)*z;
			float nic = pasmo(strumien,(.0044-.0029*z)*w);
			nic += .56*pasmo(palec+.0038*w*sin(z*5.2),(.0023-.0013*z)*w);
			nic += .34*pasmo(strumien+.003*w*cos(zakret),.0076*w);
			float rdzen = plama(d/vec2(.0046,.0065));
			float gaz = plama(d/vec2(.03,.032))*.23 + plama(d/vec2(.008,.012))*.27;
			m += (zielen*(gaz+nic*wstega*.41)+vec3(.74,1.,.69)*rdzen)*(.29+jasnosc*.57)*(.4+.60*s)*w;
			if(tafla>0.) {
				vec2 odb = p-vec2(serce.x,.978-serce.y);
				odb.x += .006*fala;
				float odblask = plama(odb/vec2(.011*w,.043*w));
				float fio = krag(p-vec2(x0,.496),fract(u*.51),.045);
				m += zielen*(odblask*(.22+.55*fala)*jasnosc+.088*fio)*tafla*s;
			}
		}
	}
	return m;
}
