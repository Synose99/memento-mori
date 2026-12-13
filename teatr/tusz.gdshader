shader_type canvas_item;
render_mode unshaded,blend_premul_alpha;
uniform vec3 powietrze : source_color;
uniform float moc;
uniform vec3 pigment : source_color;
uniform float z_tylu;
void fragment() {
    float s=dot(COLOR.rgb,vec3(.28,.55,.17));
    vec3 c=mix(vec3(s),COLOR.rgb,.93-z_tylu*.15)*(.925-z_tylu*.092);
    COLOR.rgb=(c+powietrze*(COLOR.a*.035+s*.062)+pigment*s*.038)*(.93+moc*.12);
}
