shader_type canvas_item;
render_mode unshaded;
// Zostaw oryginalną teksturę, przestrzeń światła i wszystkie stawy.
// W ograniczonym trybie kierunek pochodzi wprost od dłoni, lotu i kontaktu.
uniform vec3 pigment : source_color;
uniform vec3 otoczenie : source_color;
uniform vec3 swiatlo_pokoju;
uniform vec2 reka;
uniform vec2 fala;
uniform vec2 cel;
uniform vec3 energia;
uniform float ekspozycja = 1.;
uniform vec2 os;
uniform float cien;
uniform float odbicie;
float waga(vec2 d, float r) {
    vec2 k = d/r;
    float f = max(0.,1.-.39*dot(k,k));
    return f*f;
}
void fragment(){
    vec2 p = SCREEN_UV*vec2(1600.,900.);
    float k = waga(p-reka,155.)*energia.x;
    float lot = waga(p-fala,184.)*energia.y;
    float dotyk = waga(p-cel,181.)*energia.z;
    vec2 swiatlo = normalize((reka-p)*k+(fala-p)*lot+(cel-p)*dotyk+vec2(.01,-.02));
    float jasnosc = dot(COLOR.rgb,vec3(.29,.54,.17));
    vec4 bok = texture(TEXTURE,UV+TEXTURE_PIXEL_SIZE*swiatlo*7.);
    float krawedz = clamp(1.0-bok.a+2.25*(jasnosc-dot(bok.rgb,vec3(.29,.54,.17))),0.,1.);
    float nogi = smoothstep(os.y-215.,os.y+20.,p.y);
    vec3 tkanina = COLOR.rgb*(vec3(.88)+otoczenie*.205-vec3(.20*nogi));
    tkanina *= ekspozycja*(vec3(1.)+swiatlo_pokoju*(.24+krawedz*.78));
    tkanina += otoczenie*(.017+jasnosc*.053+(.012+nogi*.08)*odbicie);
    float polysk = (.092+.33*jasnosc+krawedz*.42)*.48*(k+lot+dotyk);
    COLOR.rgb = tkanina*(1.-cien*.21)+polysk*pigment*(vec3(1.)-.54*COLOR.rgb);
}
