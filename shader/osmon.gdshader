shader_type sky;
// Kun bo'yi o'zgaradigan osmon: bulutlar suratdan, quyosh, oy va yulduzlar vaqtga qarab
uniform sampler2D kunduz : filter_linear, source_color, repeat_enable;
uniform sampler2D shomi : filter_linear, source_color, repeat_enable;
uniform vec3 q = vec3(0.0, 1.0, 0.0); // quyosh tomoni
uniform vec3 oy = vec3(0.0, -1.0, 0.0);
uniform float bur = 0.0; // kunduzgi surat burilishi
uniform float shom_bur = 0.0; // shafaq quyosh tomonda tursin
uniform float shom_k = 0.0;
uniform float siq = 0.0;
uniform float kun_k = 1.0;
uniform vec4 parda = vec4(0.0); // yomg'ir buluti yoki qum: rangi, kuchi
vec3 ol(sampler2D t, vec3 d, float a) { return texture(t, vec2(atan(d.x, -d.z) / TAU + 0.5 + a, acos(clamp(d.y, -1.0, 1.0)) / PI)).rgb; }
float tas(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
void sky() {
	vec3 d = EYEDIR;
	float s = max(dot(d, q), 0.0);
	vec3 a = ol(kunduz, d, bur) * 1.5; // suratdagi quyosh o'rniga o'zimizniki
	vec3 b = ol(shomi, d, shom_bur) * 3.74;
	vec3 c = mix(a, b, shom_k) * kun_k;
	if (shom_k > 0.0) { // shafaq: quyosh tomonda alanga, qarshisida binafsha-ko'k; oqarib ketmasin
		float l = dot(c, vec3(0.3, 0.55, 0.15)), t = 0.5 + 0.5 * dot(normalize(d.xz + 1e-4), normalize(q.xz + 1e-4)), y = clamp(d.y, 0.0, 1.0);
		vec3 f = mix(mix(vec3(0.62, 0.40, 0.42), vec3(1.25, 0.56, 0.22), t * t), mix(vec3(0.16, 0.24, 0.42), vec3(0.40, 0.36, 0.44), t), smoothstep(0.02, 0.45, y));
		c = mix(c, f * (0.45 + 0.75 * min(l, 1.6)), shom_k * 0.75);
	}
	c += (vec3(1.0, 0.78, 0.5) * pow(s, 260.0) * 1.2 + vec3(1.0, 0.7, 0.4) * pow(s, 14.0) * 0.16) * smoothstep(-0.10, 0.05, q.y);
	c += vec3(16.0, 13.0, 9.0) * smoothstep(0.99955, 0.99975, s) * smoothstep(-0.02, 0.01, q.y);
	float tun = 1.0 - smoothstep(-0.24, -0.02, q.y);
	if (tun > 0.0) {
		float bl = smoothstep(0.35, 0.85, dot(a, vec3(0.33))); // bulut yulduzni to'sadi
		vec3 t = mix(vec3(0.045, 0.066, 0.115), vec3(0.018, 0.031, 0.072), smoothstep(0.0, 0.5, d.y)) + bl * vec3(0.016, 0.019, 0.026);
		if (!AT_CUBEMAP_PASS && d.y > 0.0) {
			vec3 g = d * 160.0, i = floor(g);
			float h = tas(i), y = step(0.9885, h) * smoothstep(0.42, 0.05, length(fract(g) - 0.5));
			float yl = exp(-pow(dot(d, normalize(vec3(0.5, 0.35, -0.8))) * 4.5, 2.0)); // Somon yo'li
			y += step(0.94, tas(i + 71.0)) * yl * smoothstep(0.35, 0.0, length(fract(g) - 0.5)) * 0.35;
			t += (y * mix(vec3(0.8, 0.9, 1.3), vec3(1.3, 1.0, 0.75), fract(h * 971.0)) * 1.5 + yl * vec3(0.016, 0.017, 0.026)) * (1.0 - bl) * smoothstep(0.0, 0.25, d.y);
		}
		float o = max(dot(d, oy), 0.0);
		t += vec3(0.55, 0.62, 0.78) * (pow(o, 40.0) * 0.07 + pow(o, 900.0) * 0.25) + vec3(2.3, 2.3, 2.1) * smoothstep(0.99930, 0.99950, o) * (0.75 + 0.25 * sin(d.x * 300.0) * sin(d.y * 260.0));
		c = c + t * tun;
	}
	c = mix(c, parda.rgb * (0.85 + 0.35 * dot(a, vec3(0.33))), parda.a * (1.0 - 0.3 * smoothstep(0.1, 0.9, d.y)));
	COLOR = AT_CUBEMAP_PASS ? c : mix(c, min(c, 0.45) + 0.55 * (1.0 - 1.0 / (1.0 + max(c - 0.45, 0.0) * 1.1)), siq); // O'rtada kadr 1 dan yorug'ini saqlamaydi: bulut tafsiloti yo'qolmasin
}
