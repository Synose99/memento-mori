shader_type canvas_item;
render_mode unshaded;

uniform vec2 swiatlo;
uniform vec2 zar;
uniform float sila = 1.0;
uniform float plan = 1.0;
varying vec2 pozycja;

void vertex() {
	pozycja = (MODEL_MATRIX * vec4(VERTEX, 0., 1.)).xy;
}

void fragment() {
	// Ciepły płomień latarni i chłodne światło z wody pozostają na
	// powierzchni farby, także podczas oddechu i ruchu dłoni.
	float d = distance(pozycja, swiatlo);
	float z = distance(pozycja, zar);
	float value = dot(COLOR.rgb, vec3(.29, .56, .15));
	float plomien = (.52*exp(-d*d/24000.) + 1.3*exp(-d*d/590.))*sila;
	float iskra = exp(-z*z/3700.)*.82;
	vec3 noc = vec3(.82, .91, .99) * (.71+.47*smoothstep(80., 800., pozycja.x));
	noc += vec3(.13, .26, .31) * (1.-smoothstep(215., 550., pozycja.y));
	COLOR.rgb = COLOR.rgb * noc * plan + (vec3(1., .49, .09)*plomien + vec3(1., .27, .035)*iskra)*(.055+value*1.38);
}
