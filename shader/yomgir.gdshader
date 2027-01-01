shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_mix, depth_draw_never;
uniform vec3 kam;
uniform float qor = 0.0; // 0 yomg'ir, 1 qor uchqunlari, 2 uchgan qum
uniform float kuch = 1.0;
varying float yaqin; // ko'z oldidagi tomchi yo'g'on chiziq bo'lib turmasin
void vertex() {
	vec3 c = INSTANCE_CUSTOM.xyz;
	vec3 y = qor > 1.5 ? vec3(TIME * (15.0 + c.y * 7.0), sin(TIME * 1.7 + c.x * 40.0) * 0.5, TIME * 4.0) : mix(vec3(TIME * 3.0, -TIME * 27.0, 0.0), vec3(TIME * 1.4 + sin(TIME * 0.9 + c.x * 40.0) * 0.5, -TIME * (1.3 + c.y), cos(TIME * 0.7 + c.z * 40.0) * 0.5), qor);
	vec3 p = mod(c * vec3(34.0, 18.0, 34.0) + y - kam + vec3(17.0, 9.0, 17.0), vec3(34.0, 18.0, 34.0)) - vec3(17.0, 9.0, 17.0) + kam;
	vec3 o = qor > 1.5 ? vec3(0.96, 0.02, 0.27) : vec3(-0.11, 1.0, 0.0);
	vec3 yon = normalize(cross(o, p - kam));
	vec2 v = VERTEX.xy * (qor > 1.5 ? vec2(0.03, 0.62) : qor > 0.5 ? vec2(0.045) : vec2(0.018, 0.75)) * step(c.z * 0.999, kuch); // kuchi kam bo'lsa, tomchisi ham kam
	if (qor > 0.5 && qor < 1.5) VERTEX = p + yon * v.x + vec3(0.0, v.y, 0.0);
	else VERTEX = p + yon * v.x + o * v.y;
	yaqin = smoothstep(1.2, 3.5, distance(p, kam));
}
void fragment() {
	if (qor > 1.5) { ALBEDO = vec3(0.86, 0.70, 0.47); ALPHA = 0.34 * (1.0 - abs(UV.x * 2.0 - 1.0)) * smoothstep(0.0, 0.4, UV.y) * smoothstep(1.0, 0.6, UV.y); }
	else { ALBEDO = vec3(0.74, 0.8, 0.88); ALPHA = mix(0.26 * (1.0 - abs(UV.x * 2.0 - 1.0)), 0.8 * smoothstep(0.5, 0.2, distance(UV, vec2(0.5))), qor); }
	ALPHA *= yaqin;
}
