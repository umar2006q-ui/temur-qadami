shader_type spatial;
// Eroziya hisoblangan tog'lar (asbob/tog.py): rg qiyalik, b suv yo'llari
#include "yer_rang.gdshaderinc"
uniform sampler2D tog_n : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D qoya : source_color, repeat_enable, filter_linear_mipmap;
uniform float namlik = 0.0;
uniform float qor = 105.0;
varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 t = texture(tog_n, UV).rgb;
	vec3 n = vec3(t.r * 2.0 - 1.0, 0.0, t.g * 2.0 - 1.0);
	n.y = sqrt(max(0.02, 1.0 - dot(n.xz, n.xz)));
	n = normalize(mat3(MODEL_MATRIX) * n);
	vec3 a = texture(sh, w.xz * 0.008).rgb, b = texture(sh, w.xz * 0.043).rgb;
	vec3 o = mix(texture(maysa, w.zx * 0.071).rgb, texture(quruq, w.zx * 0.057).rgb, quruq_ulush(a.r, b.g)) * tus * (0.72 + 0.56 * b.r);
	vec2 yon = abs(n.x) > abs(n.z) ? w.zy : w.xy;
	vec3 r = mix(texture(qoya, yon * 0.035).rgb, texture(qoya, w.xz * 0.012).rgb, smoothstep(0.55, 0.85, n.y));
	r = mix(vec3(dot(r, vec3(0.33))), r, 0.55) * vec3(0.66, 0.62, 0.58) * (0.8 + 0.35 * a.b);
	r *= 0.86 + 0.28 * smoothstep(0.35, 0.65, texture(sh, vec2(w.x * 0.004, w.y * 0.05)).r); // tosh qatlamlari
	float s = n.y + (b.g - 0.5) * 0.25 - max(0.0, w.y - 45.0) * 0.0022;
	vec3 c = mix(r, o, smoothstep(0.70, 0.86, s));
	c = mix(c, c * 0.72 + vec3(0.03, 0.027, 0.02), smoothstep(0.35, 0.8, t.b) * 0.7);
	float q = smoothstep(-9.0, 9.0, w.y - qor + (b.r - 0.5) * 40.0) * smoothstep(0.52, 0.74, n.y + (r.g - 0.25) * 0.4);
	ALBEDO = mix(c * (1.0 - 0.25 * namlik), vec3(0.74, 0.77, 0.82), q);
	ROUGHNESS = mix(0.95, 0.75, namlik);
	SPECULAR = 0.2;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
