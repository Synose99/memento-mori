shader_type canvas_item;
render_mode unshaded, blend_mix;

// Osobny rysunek pod powierzchnią aktora. Jednostki wejściowe w przestrzeni obrazu.
uniform float grubosc_px = 17.0;
uniform vec3 twarz = vec3(500.0, 160.0, 206.0);
uniform vec3 gest = vec3(860.0, 270.0, 188.0);
uniform vec3 detal = vec3(0.0, 0.0, 1.0);
uniform float nacisk_detalu = 0.74;
uniform vec3 atrament : source_color = vec3(0.006, 0.005, 0.004);
varying float krycie;

float wplyw(vec2 p, vec3 strefa) {
    return 1.0 - smoothstep(strefa.z * 0.34, strefa.z, length(p - strefa.xy));
}
void vertex() {
    vec2 p = UV * vec2(1024.0, 1536.0);
    // Zmienny nacisk przywiązany do malatury. W świetle lżej, u dołu ciężej.
    float w = 0.97 + 0.109 * sin(dot(p, vec2(0.042, 0.020)))
                   + 0.069 * sin(dot(p, vec2(-0.027, 0.068)))
                   + 0.038 * sin(dot(p, vec2(0.111, 0.071)));
    float sila = min(1.0 - 0.33 * wplyw(p, twarz), 1.0 - 0.50 * wplyw(p, gest));
    sila = min(sila, 1.0 - (1.0 - nacisk_detalu) * wplyw(p, detal));
    vec2 d = INSTANCE_CUSTOM.xy * 2.0 - 1.0;
    float cien = 1.0 + dot(d, vec2(0.13, 0.225));
    VERTEX += d * (grubosc_px * w * sila * cien);
    krycie = COLOR.a;
}
void fragment() {
    float a = texture(TEXTURE, UV).a;
    // Miękki styk na skraju śladu. Podczas zaniku ograniczamy kumulację warstw.
    float e = smoothstep(0.22, 0.78, a);
    float s = clamp(krycie, 0.0, 1.0);
    COLOR = vec4(atrament, e * (1.0 - pow(1.0 - s, 0.32)));
}
