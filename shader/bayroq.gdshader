shader_type spatial;
render_mode cull_disabled;
uniform vec3 rang : source_color = vec3(0.1, 0.2, 0.6);
void vertex() { float t = UV.x; VERTEX.z += sin(TIME * 5.0 - t * 5.0) * 0.16 * t; VERTEX.y -= t * t * 0.18; }
void fragment() {
	float h = step(0.12, UV.y) * step(UV.y, 0.88);
	float d = length((UV - vec2(0.38, 0.5)) * vec2(1.6, 1.0));
	float x = min(min(length((UV - vec2(0.38, 0.33)) * vec2(1.6, 1.0)), length((UV - vec2(0.31, 0.62)) * vec2(1.6, 1.0))), length((UV - vec2(0.45, 0.62)) * vec2(1.6, 1.0)));
	float q = step(x, 0.11) * step(0.055, x); // uch halqa tamg'asi
	ALBEDO = mix(vec3(0.6, 0.44, 0.13), mix(rang, vec3(0.75, 0.58, 0.2), q), h); ROUGHNESS = 0.8;
}
