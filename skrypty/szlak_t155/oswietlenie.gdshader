shader_type canvas_item;
render_mode unshaded;

// Malatura F01 na polu 4 × 4. Zachowujemy osobno kolor wyboru celu,
// znikanie bohatera oraz kanał alfa oryginalnego rysunku.
uniform vec3 otoczenie : source_color;
uniform float ekspozycja = 1.;
uniform vec2 stopy_uv;
uniform vec2 kierunek[2];
uniform vec3 odbite[2];
varying vec4 wybor;

void vertex() {
	wybor = COLOR;
}

void fragment() {
	vec4 tusz = texture(TEXTURE, UV);
	vec3 wagi = vec3(.29, .54, .17);
	float jasnosc = dot(tusz.rgb, wagi);
	vec2 sylweta = (UV-stopy_uv)*vec2(.667, 1.);
	float nogi = smoothstep(-.4,.001,sylweta.y);
	vec3 plama = tusz.rgb*(vec3(.655)+otoczenie*.304-.19*nogi)*ekspozycja;
	plama += otoczenie*(.012+jasnosc*.043);
	for (int i=0; i<2; i++) {
		// Nachylenie krawędzi i światło na grzbietach fałd.
		vec2 d = kierunek[i];
		vec4 bok = texture(TEXTURE,UV+d*TEXTURE_PIXEL_SIZE*9.);
		vec4 tyl = texture(TEXTURE,UV-d*TEXTURE_PIXEL_SIZE*7.);
		float szew = clamp(1.-bok.a+1.6*dot(tyl.rgb-bok.rgb,wagi),0.,1.);
		float strona = smoothstep(-.23,.26,dot(sylweta+vec2(.0,.48),d));
		vec3 tkanina = tusz.rgb*(.22+1.12*strona);
		vec3 brzeg = vec3(.24+jasnosc*.52)*szew*(.36+.64*strona);
		plama += odbite[i]*(tkanina+brzeg);
	}
	COLOR = vec4(plama*wybor.rgb, tusz.a*wybor.a);
}
