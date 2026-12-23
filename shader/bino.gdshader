shader_type spatial;
// Shahar, qal'a va qamal qismlari: atlas + tosh donadorligi, yomg'ir izlari, tagidagi namlik va chang
#include "bulut.gdshaderinc"
uniform sampler2D rasm : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D nor : hint_normal, filter_linear_mipmap;
uniform vec4 fasl = vec4(0.0); // bahor, kuz, qish, tun
uniform vec3 rang = vec3(0.82, 0.8, 0.77);
varying vec3 w;
varying float ly;
varying float tik;
void vertex() {
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	ly = VERTEX.y;
	tik = 1.0 - abs(NORMAL.y);
}
void fragment() {
	vec2 y = vec2((w.x + w.z) * 0.7, w.y); // devor bo'ylab
	vec3 a = texture(bsh, y * vec2(0.021, 0.027)).rgb, b = texture(bsh, y * vec2(0.17, 0.011)).rgb, d = texture(bsh, (tik > 0.5 ? y.yx + 0.37 : w.xz) * 0.23).rgb;
	vec3 c = texture(rasm, UV).rgb * COLOR.rgb * rang;
	c *= mix(vec3(0.80, 0.77, 0.74), vec3(1.16, 1.12, 1.04), smoothstep(0.3, 0.7, a.r)); // yirik dog'lar
	c *= 1.0 - 0.38 * tik * smoothstep(0.52, 0.72, b.g) * smoothstep(0.35, 0.65, a.g); // yomg'ir oqqan izlar
	c *= 0.80 + 0.40 * d.b; // mayda don
	float yq = smoothstep(14.0, 3.0, -VERTEX.z); // yaqindan somonli loy va g'isht g'adiri
	if (yq > 0.0) c *= 1.0 + yq * 0.9 * (texture(bsh, (tik > 0.5 ? y : w.xz) * vec2(1.3, 1.9)).g - 0.5);
	float past = tik * smoothstep(2.6, 0.0, ly + (a.b - 0.5) * 3.0 + (d.g - 0.5) * 1.2);
	c = mix(c, c * vec3(0.52, 0.47, 0.40), past * 0.85);
	c = mix(c, vec3(0.70, 0.74, 0.80), fasl.z * smoothstep(3500.0, -300.0, w.z) * smoothstep(0.55, 0.2, tik + (d.r - 0.5) * 0.6) * 0.9); // tomda qor
	ALBEDO = c * bulut(w.xz);
	EMISSION = c * 0.15 * (1.0 - fasl.w); // yerdan qaytgan yorug': soyadagi devor qorayib ketmasin
	NORMAL_MAP = texture(nor, UV).rgb;
	NORMAL_MAP_DEPTH = 1.35;
	ROUGHNESS = 0.93;
	SPECULAR = 0.25;
}
