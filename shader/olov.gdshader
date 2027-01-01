shader_type spatial;
// Olov: Blenderda chizilgan 64 kadr (asbob/olov_bl.py), bitta kvadrat. Tik o'q atrofida kameraga buriladi
render_mode unshaded, blend_premul_alpha, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D rasm : source_color, filter_linear_mipmap, repeat_disable;
uniform float kuch = 1.25;
varying flat float kadr;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	vec2 k = normalize(CAMERA_POSITION_WORLD.xz - o.xz + vec2(0.001));
	vec3 m = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), 1.0) * VERTEX;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(o + vec3(k.y, 0.0, -k.x) * m.x + vec3(0.0, m.y, 0.0), 1.0);
	kadr = mod(TIME * 24.0 + fract(dot(o.xz, vec2(0.731, 0.377))) * 64.0, 64.0);
}
vec4 ol(float k, vec2 u) { return texture(rasm, (vec2(mod(k, 8.0), floor(k / 8.0)) + clamp(u, 0.03, 0.97)) / 8.0); }
void fragment() {
	vec4 c = mix(ol(floor(kadr), UV), ol(mod(floor(kadr) + 1.0, 64.0), UV), fract(kadr));
	ALBEDO = c.rgb * kuch;
	ALPHA = min(c.a * 1.5, 1.0); // kunduzi ham ko'rinsin
}
