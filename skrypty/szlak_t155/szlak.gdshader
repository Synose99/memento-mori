// Płaszczyzna Sprite2D pola i zbliżenia F01. Tekstura pozostaje w zasoby/tla.
shader_type canvas_item;
render_mode unshaded;

uniform float ziemia = 0.84;
uniform float proporcje = 1.777778;
uniform float czas;
uniform float ekspozycja = 1.0;
uniform vec4 zrodla[2]; // u, v, promień, energia
uniform vec3 barwy[2];
uniform float mgla;
uniform float kierunek;
uniform int miejsce;

float hash(vec2 p) {
	vec3 v = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	v += dot(v, v.yzx + 33.33);
	return fract((v.x + v.y) * v.z);
}

float szum(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x),
		mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

float plama(vec2 d) {
	return exp(-dot(d,d));
}

#include "res://skrypty/szlak_t155/powietrze.gdshaderinc"
#include "res://skrypty/szlak_t155/paleniska.gdshaderinc"
#include "res://skrypty/szlak_t155/rozlewisko.gdshaderinc"
#include "res://skrypty/szlak_t155/otchlan.gdshaderinc"

// Każdy pokój oblicza wyłącznie swój ruch. Nie zmieniamy UV malowidła.
vec3 lokalne(vec2 p, vec3 papier) {
	float t = czas;
	float s = sila_ruchu;
	if (miejsce == 1) return starorzecze(p,papier,t,s);
	if (miejsce == 2) return brzezina(p,papier,t,s) + ogien_lampy(p,vec2(.636,.383),.58,t,s);
	if (miejsce == 3) return brama(p,papier,t,s);
	if (miejsce == 4) return mielerz(p,papier,t,s);
	if (miejsce == 5) return wawoz(p,papier,t,s);
	if (miejsce == 6) return ogniki(p,t,s);
	if (miejsce == 7) return strzecha(p,papier,t,s);
	return otchlan(p,papier,t,podmuch,s,miejsce);
}

void fragment() {
	vec2 skala = vec2(proporcje, 1.0);
	vec2 uv = UV * skala;
	vec3 papier = texture(TEXTURE, UV).rgb;
	if(miejsce == 6) papier = ton_stawu(UV,papier);
	vec3 obraz = papier * ekspozycja;
	float pigment = dot(papier,vec3(0.27,0.58,0.15));
	vec3 swiatlo = lokalne(UV, papier);
	float podloze = smoothstep(ziemia - 0.13, ziemia - 0.024, uv.y)
		* (1.0 - smoothstep(ziemia + 0.035, ziemia + 0.205, uv.y));
	float kora = 0.48 + 2.15 * pigment + 0.22 * szum(uv * vec2(32.0,145.0));
	for (int i = 0; i < 2; i++) {
		vec4 z = zrodla[i];
		vec2 d = uv - z.xy * skala;
		float r = max(0.008, z.z);
		float poswiata = plama(d / (r * 1.45)) * (0.068 + pigment * 0.14);
		poswiata += plama(d / (r * 3.8)) * (0.010 + pigment * 0.07);
		vec2 odblask = vec2(d.x, uv.y - ziemia);
		poswiata += podloze * kora * (0.088 * plama(odblask / vec2(0.29 + r, 0.095))
			+ 0.047 * plama(odblask / vec2(0.59,0.15)));
		swiatlo += barwy[i] * z.w * poswiata;
	}

	swiatlo += przy_ziemi(UV, czas, sila_ruchu, pigment);

	// Cienie sylwetek i rozbłyski czarów rysuje F01 ponad malowidłem.
	obraz += max(swiatlo,vec3(0.0)) * (1.0 - clamp(obraz, vec3(0.0), vec3(1.0)));
	obraz += max(-0.74*obraz, min(swiatlo,vec3(0.0)));
	COLOR = vec4(obraz, COLOR.a);
}
