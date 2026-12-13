shader_type canvas_item;
render_mode unshaded;
uniform float klatka;
uniform float sila;
varying vec2 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,0.,1.)).xy;}
void fragment(){
	float v=world.y;
	float q=sin(v*.66+world.x*.014-klatka*.126)+.73*sin(klatka*.151+v*1.36-world.x*.028)+sin(v*.183+.07*klatka);
	vec2 st=UV+vec2(.017*q,.013*sin(.22*v+klatka*.31));
	vec4 kol=texture(TEXTURE,st);
	kol.rgb=kol.rgb*vec3(.54,.72,.84)+vec3(.082,.15,.18)+max(0.,q-1.6)*vec3(.13,.14,.12);
	kol.a*=sila*clamp(.65+.16*q,0.,.9);
	COLOR=kol;
}
