shader_type canvas_item;
render_mode unshaded;
uniform vec3 pigment : source_color = vec3(1.,.55,.18);
uniform vec3 otoczenie : source_color = vec3(.55,.65,.76);
uniform sampler2D dale : filter_linear,repeat_disable;
uniform sampler2D blizej : filter_linear,repeat_disable;
uniform vec2 reka;
uniform vec2 fala;
uniform vec2 cel;
uniform vec3 energia;
uniform float ekspozycja = 1.;
uniform bool postac=false;
uniform vec2 os;
uniform float cien=0.;
uniform vec2 przesun;
uniform float zoom;
uniform vec3 swiatlo_pokoju;
uniform float odbicie;
uniform float chwila;
const vec2 wymiar=vec2(1600.,900.);
const vec3 wagi=vec3(.29,.54,.17);
float waga(vec2 p,vec2 q,float promien) {
	vec2 dist=(p-q)/promien;
	return exp(-dot(dist,dist));
}
vec4 blisko(vec2 uv) {
	vec4 c=texture(blizej,uv);
	return c+(1.-c.a)*texture(dale,uv);
}
void fragment(){
	vec2 p=SCREEN_UV*wymiar;
	vec2 swiat=(p-przesun)/zoom;
	vec2 st=swiat/wymiar;
	vec4 col=COLOR;
	float k=waga(p,reka,155.)*energia.x;
	float lot=waga(p,fala,184.)*energia.y;
	float dotyk=waga(p,cel,181.)*energia.z;
	float masa=k+lot+dotyk;
	float jasnosc=dot(col.rgb,wagi);
	vec2 m=vec2(1./1600.,1./900.);
	vec4 lewo=blisko(st-m*vec2(34.,-16.));
	vec4 prawo=blisko(st+m*vec2(34.,-16.));
	vec4 dol=blisko(st+m*vec2(13.,44.));
	vec4 gora=blisko(st-m*vec2(13.,44.));
	vec4 pole=(lewo+prawo+dol+gora+blisko(st+m*vec2(82.,38.))*.65+blisko(st-m*vec2(82.,38.))*.65+blisko(st+m*vec2(-62.,77.))*.51+blisko(st-m*vec2(-62.,77.))*.51)*.1582;
	vec3 odbite=pole.rgb*.72+pigment*dot(pole.rgb,wagi)*.28;
	float posw=dot(odbite,wagi);
	// Kierunek oświetlenia z faktycznego rozkładu barw blisko powierzchni.
	vec2 kier=vec2(dot(prawo.rgb-lewo.rgb,wagi),dot(dol.rgb-gora.rgb,wagi));
	if(postac){
		vec2 swiatlo=normalize((reka-p)*k+(fala-p)*lot+(cel-p)*dotyk+234.*kier+vec2(.01,-.02));
		vec2 te=TEXTURE_PIXEL_SIZE;
		vec4 bok=texture(TEXTURE,UV+te*swiatlo*7.);
		vec4 tyl=texture(TEXTURE,UV-te*swiatlo*4.);
		vec4 b1=texture(TEXTURE,UV+te*swiatlo*19.);
		float krawedz=clamp(1.0-bok.a+2.25*(jasnosc-dot(bok.rgb,wagi)),0.,1.);
		float szeroka=clamp(1.0-b1.a+1.9*(dot(tyl.rgb,wagi)-dot(b1.rgb,wagi)),0.,1.);
		float nogi=smoothstep(os.y-215.,os.y+20.,p.y);
		vec3 tkanina=col.rgb*(vec3(.88)+otoczenie*.205-vec3(.20*nogi));
		tkanina*=ekspozycja*(vec3(1.)+swiatlo_pokoju*(.24+krawedz*.57+szeroka*.51));
		tkanina+=otoczenie*(.017+jasnosc*.053);
		float polysk=.092+.33*jasnosc+krawedz*.28+szeroka*.26;
		vec3 blask=pigment*masa*(.32+.37*pole.a);
		col.rgb=tkanina*(1.-cien*.21)+polysk*(blask+odbite*1.41)*(vec3(1.)-.54*col.rgb);
		col.rgb+=(.012+nogi*.08)*otoczenie*odbicie;
		col.rgb*=1.-.11*clamp(pole.a-posw*2.,0.,1.);
	}else{
		vec2 uv=SCREEN_UV;
		float brzeg=dot((uv-.5)*vec2(.91,1.44),(uv-.5)*vec2(.91,1.44));
		float kadzidlo=smoothstep(.15,.43,uv.y)*(1.-smoothstep(.59,.86,uv.y));
		col.rgb*=ekspozycja*(1.-.46*brzeg-.29*cien);
		col.rgb=mix(col.rgb,otoczenie,kadzidlo*.047);
		col.rgb+=odbite*(.21+jasnosc*.47);
		col.rgb+=pigment*masa*.073*(.44+jasnosc*1.6);
		float ziemia=exp(-pow(abs((swiat.y-735.)/67.),2.));
		vec3 ton=col.rgb;
		if(ziemia>.001){
			float pas=sin(swiat.y*.49+swiat.x*.028)+sin(swiat.x*.051+swiat.y*.2)+sin(swiat.y*.78-swiat.x*.012);
			vec2 ziem=vec2(swiat.x+pas*5.,735.)/wymiar;
			vec4 refleks=(blisko(ziem-m*vec2(13.,42.))+blisko(ziem-m*vec2(26.,156.))+blisko(ziem+m*vec2(12.,-295.))+blisko(ziem+m*vec2(4.,-395.)))*.25;
			vec3 kolor=refleks.rgb*.61+pigment*dot(refleks.rgb,wagi)*.39;
			col.rgb+=ziemia*(.82+pas*.085)*(kolor*.64+dotyk*.06*pigment+energia.x*waga(p,vec2(reka.x,735.),180.)*pigment*.07)*(.6+jasnosc*1.7);
			float woda=odbicie*smoothstep(688.,737.,swiat.y)*ziemia;
			col.rgb=mix(col.rgb,col.rgb*vec3(.64,.81,.97)+kolor*.32+vec3(.025,.051,.056),woda);
		}
	}
	COLOR=col;
}
