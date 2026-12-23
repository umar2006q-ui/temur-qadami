shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_mix, depth_draw_never;
uniform vec3 kam;
uniform float qor = 0.0; // 1: qor uchqunlari
void vertex() {
	vec3 p = INSTANCE_CUSTOM.xyz * vec3(34.0, 18.0, 34.0) + mix(vec3(TIME * 3.0, -TIME * 27.0, 0.0), vec3(TIME * 1.4 + sin(TIME * 0.9 + INSTANCE_CUSTOM.x * 40.0) * 0.5, -TIME * (1.3 + INSTANCE_CUSTOM.y), cos(TIME * 0.7 + INSTANCE_CUSTOM.z * 40.0) * 0.5), qor);
	p = mod(p - kam + vec3(17.0, 9.0, 17.0), vec3(34.0, 18.0, 34.0)) - vec3(17.0, 9.0, 17.0) + kam;
	vec3 yon = normalize(cross(vec3(-0.11, 1.0, 0.0), p - kam));
	if (qor > 0.5) VERTEX = p + yon * VERTEX.x + vec3(0.0, VERTEX.y, 0.0);
	else VERTEX = p + yon * VERTEX.x + vec3(-0.11, 1.0, 0.0) * VERTEX.y;
}
void fragment() { ALBEDO = vec3(0.74, 0.8, 0.88); ALPHA = mix(0.26 * (1.0 - abs(UV.x * 2.0 - 1.0)), 0.8 * smoothstep(0.5, 0.2, distance(UV, vec2(0.5))), qor); }
