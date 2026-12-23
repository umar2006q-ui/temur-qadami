shader_type spatial;
render_mode cull_disabled;
// Tuplar kamera atrofidagi maydonda aylanib turadi: har doim zich, lekin soni o'zgarmaydi
uniform sampler2D rasm : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D bal : filter_linear, repeat_disable; // r balandlik, g botqoq
uniform sampler2D sh : repeat_enable, filter_linear_mipmap;
uniform vec3 kam;
uniform float maydon = 70.0;
uniform float yarim = 140.0;
uniform vec3 tus = vec3(1.0);
uniform float quruqlik = 0.5;
varying float och;
void vertex() {
	vec2 o = MODEL_MATRIX[3].xz;
	vec2 p = mod(o - kam.xz + maydon * 0.5, maydon) - maydon * 0.5 + kam.xz;
	vec4 y = textureLod(bal, (p + yarim) / (2.0 * yarim), 0.0);
	float n = textureLod(sh, p * 0.043, 0.0).g, u = distance(p, kam.xz) / (maydon * 0.5);
	float bor = smoothstep(0.45, 0.2, y.g) * smoothstep(1.0, 0.75, u) * smoothstep(0.25, 0.5, n) * step(max(abs(p.x), abs(p.y)), yarim - 4.0);
	float q = step(1.0 - quruqlik * 0.85, fract(o.x * 7.31 + o.y * 3.17)); // qurigan tuplar
	UV.x = (UV.x * 0.98 + 0.01 + (q > 0.5 ? 3.0 : floor(fract(o.x * 3.7) * 3.0))) / 4.0;
	float h = 1.0 - UV.y;
	VERTEX *= bor;
	VERTEX.xz += h * h * 0.16 * bor * vec2(sin(TIME * 2.0 + p.x * 0.35 + p.y * 0.2), cos(TIME * 1.6 + p.x * 0.2));
	VERTEX += transpose(mat3(MODEL_MATRIX)) * vec3(p.x - o.x, y.r - 0.03, p.y - o.y) / dot(MODEL_MATRIX[0].xyz, MODEL_MATRIX[0].xyz);
	och = mix(0.8, 1.9, h) * (0.8 + 0.4 * n);
	NORMAL = vec3(0.0, 1.0, 0.0);
}
void fragment() {
	vec4 c = texture(rasm, UV);
	c.rgb = mix(c.rgb, vec3(dot(c.rgb, vec3(0.4, 0.5, 0.1))) * vec3(1.15, 1.05, 0.62), 0.45); // yer rangiga yaqinroq
	ALBEDO = c.rgb * tus * och;
	ALPHA = c.a;
	ALPHA_SCISSOR_THRESHOLD = 0.35;
	ROUGHNESS = 0.8; SPECULAR = 0.15;
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.1, 0.0)).xyz);
	BACKLIGHT = c.rgb * tus * 0.25;
}
