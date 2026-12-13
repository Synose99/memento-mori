shader_type canvas_item;
render_mode unshaded,blend_premul_alpha;
uniform vec3 powietrze : source_color;
uniform float moc;
uniform vec3 pigment : source_color;
uniform vec2 reka;
uniform vec2 cel;
uniform vec2 fala;
uniform vec3 ruch;
uniform float z_tylu;
void fragment() {
	vec4 c=COLOR;
	vec2 p=UV*vec2(1600.,900.);
	float s=dot(c.rgb,vec3(.28,.55,.17));
	vec3 chroma=mix(vec3(s),c.rgb,.958-z_tylu*.126);
	float ksztalt=(.937-z_tylu*.10);
	float uchwyt=1.-smoothstep(3.,123.,distance(p,reka));
	float atak=1.-smoothstep(3.,148.,distance(p,fala));
	float kres=1.-smoothstep(3.,201.,distance(p,cel));
	float iskra=dot(ruch,vec3(uchwyt,atak,kres));
	vec3 refleks=(pigment*.77+vec3(.23,.18,.17))*s*.24*iskra;
	c.rgb=(chroma*ksztalt+powietrze*(c.a*.035+s*.062)+refleks)*(.93+moc*.12);
	// Miękkie ramię świateł działa na odbarwionych szczytach impastu.
	vec3 surowy=c.rgb/max(.004,c.a);
	vec3 szczyt=max(surowy-.83,vec3(0.));
	c.rgb-=szczyt*szczyt/(szczyt+.22)*c.a*.72;
	COLOR=c;
}
