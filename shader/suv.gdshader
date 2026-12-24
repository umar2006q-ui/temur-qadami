shader_type spatial;
// Hovuz suvi: ikki to'lqin, osmon aksi, tubi ko'rinib turadi
uniform sampler2D sh : filter_linear_mipmap, repeat_enable;
varying vec2 w;
float b(vec2 p) { return texture(sh, p * 0.11 + TIME * vec2(0.011, 0.007)).r + texture(sh, p * 0.23 - TIME * vec2(0.009, 0.016)).r; }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz; }
void fragment() {
	float h = b(w);
	vec3 n = normalize(vec3(h - b(w + vec2(0.12, 0.0)), 0.9, h - b(w + vec2(0.0, 0.12))));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	float f = pow(1.0 - max(dot(NORMAL, VIEW), 0.0), 4.0);
	vec2 q = fract(w * 1.25 + n.xz * 1.5) - 0.5;
	float tub = smoothstep(0.03, 0.0, abs(max(abs(q.x), abs(q.y)) - 0.46));
	ALBEDO = mix(mix(vec3(0.012, 0.11, 0.13), vec3(0.05, 0.22, 0.24), tub * 0.5), vec3(0.01, 0.03, 0.04), f);
	ROUGHNESS = 0.06;
	SPECULAR = 0.75;
}
