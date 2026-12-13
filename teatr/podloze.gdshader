shader_type canvas_item;
render_mode unshaded,blend_premul_alpha;
// Wąski pas odbić F01. W DOM pod spodem jest gotowe tło i światło tła,
// stąd wyłącznie smugi dwóch widoków czaru przy powierzchni gruntu.
uniform sampler2D dale : filter_linear,repeat_disable;
uniform sampler2D blizej : filter_linear,repeat_disable;
uniform vec3 pigment : source_color;
uniform float ekspozycja = 1.;
uniform float sila = 1.;
vec3 farba(vec2 st) {
    vec4 przod = texture(blizej,st);
    return przod.rgb+(1.-przod.a)*texture(dale,st).rgb;
}
void fragment() {
    vec2 rozmiar=vec2(1600.,900.);
    vec2 p=SCREEN_UV*rozmiar;
    float pas=sin(p.y*.49+p.x*.028)+sin(p.x*.051+p.y*.2)+sin(p.y*.78-p.x*.012);
    vec2 ziem=vec2(p.x+pas*5.,735.);
    vec3 refleks=(farba((ziem-vec2(13.,42.))/rozmiar)+
        farba((ziem-vec2(26.,156.))/rozmiar)+
        farba((ziem+vec2(12.,-295.))/rozmiar)+
        farba((ziem+vec2(4.,-395.))/rozmiar))*.25;
    float y=(p.y-735.)/67.;
    vec3 kolor=refleks*.61+pigment*dot(refleks,vec3(.29,.54,.17))*.39;
    kolor*=exp(-y*y)*(.82+pas*.085)*.64*ekspozycja*sila;
    // Kolor premultiplikowany jest addytywny w rozbłysku i zachowuje
    // możliwość odczytania kamieni pod ciemnym pigmentem.
    COLOR=vec4(kolor,clamp(max(max(kolor.r,kolor.g),kolor.b)*.90,0.,.86));
}
