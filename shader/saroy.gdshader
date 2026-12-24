shader_type spatial;
// Saroy sirtlari: 0 koshin devor, 1 gilam, 2 marmar pol, 3 o'yma yog'och, 4 oltin naqsh, 5 shift
render_mode cull_disabled;
uniform int tur = 0;
uniform vec2 olcham = vec2(4.0); // UV birligi necha metr
const vec3 OLTIN = vec3(0.40, 0.28, 0.12);
varying vec3 nw;

float h1(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float sh(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }
float chiziq(float d, float w) { float a = fwidth(d); return (1.0 - smoothstep(w, w + a, abs(d))) * clamp(w * 2.0 / max(a, 1e-4), 0.0, 1.0); } // uzoqda milt-milt qilmaydi

float yulduz(vec2 p, float n) { // n qirrali girih yulduzi chizig'igacha masofa
	float a = atan(p.y, p.x), r = length(p), s = TAU / n;
	a = abs(mod(a + s * 0.5, s) - s * 0.5);
	vec2 q = r * vec2(cos(a), sin(a));
	return dot(q - vec2(0.36, 0.0), normalize(vec2(0.55, 1.0)));
}
float islimi(vec2 p) { // novda va barglar
	float y = p.y + 0.13 * sin(p.x * 6.283);
	float b = 9.0;
	for (int i = 0; i < 2; i++) { vec2 c = vec2(fract(p.x) - 0.25 - 0.5 * float(i), p.y - (i == 0 ? 0.12 : -0.12)); c.x *= 0.7; b = min(b, abs(length(c * vec2(1.0, 1.5)) - 0.1)); }
	return min(abs(y), b);
}
float ravoq(vec2 p, float w, float h) { // nayzali ravoq ichida manfiy
	float t = clamp((p.y - h * 0.62) / (h * 0.38), 0.0, 1.0);
	return max(abs(p.x) - w * sqrt(max(0.0, 1.0 - pow(t, 1.7))), max(p.y - h, -p.y));
}
vec3 koshin(vec2 m, out float yalt) { // m metrda
	vec3 kok = vec3(0.012, 0.045, 0.19), moviy = vec3(0.02, 0.20, 0.30), oq = vec3(0.55, 0.52, 0.42);
	float X = mod(m.x, 3.2) - 1.6;
	vec3 c = kok * (0.75 + 0.5 * sh(m * 3.0));
	float d = ravoq(vec2(X, m.y - 1.5), 1.05, 6.6);
	vec2 g = fract(m * 3.2) - 0.5; // kichik girih
	float y = yulduz(g, 8.0);
	if (d < 0.0) { // ravoq ichi: islimiy naqsh
		float i = 9.0;
		for (int n = 0; n < 5; n++) i = min(i, islimi(vec2(m.y * 1.25 + 0.5 * float(n), (abs(X) - 0.24 * float(n)) * 2.1)) / 2.1);
		float yr = islimi(vec2(m.y * 0.5, X * 0.75));
		c = mix(kok * 1.1, moviy, smoothstep(0.0, -1.2, d) * 0.3) * (0.8 + 0.4 * sh(m * 5.0));
		c = mix(c, moviy * 1.7, chiziq(i, 0.02) * 0.8);
		c = mix(c, OLTIN * 0.9, chiziq(i, 0.007));
		c = mix(c, oq * 0.8, chiziq(yr, 0.02));
		float gul = length(vec2(X, mod(m.y, 1.8) - 0.9));
		c = mix(c, oq, chiziq(gul - 0.16 - 0.03 * cos(atan(X, mod(m.y, 1.8) - 0.9) * 8.0), 0.016));
	} else {
		c = mix(c, moviy * 1.5, smoothstep(0.05, -0.05, y) * 0.5);
		c = mix(c, OLTIN, chiziq(y, 0.018));
	}
	c = mix(c, OLTIN * 1.15, chiziq(d - 0.1, 0.045));
	c = mix(c, oq, chiziq(d - 0.2, 0.014));
	float ust = m.y - 8.6; // yozuvli hoshiya
	if (abs(ust) < 0.42) { float z = min(islimi(vec2(m.x * 1.7, ust * 2.0 - 0.35)), islimi(vec2(m.x * 1.3, ust * 2.0 + 0.35))); c = mix(kok * 0.6, oq, chiziq(z, 0.045)); }
	c = mix(c, OLTIN, chiziq(abs(ust) - 0.45, 0.04));
	if (m.y < 1.3) { vec2 q = fract(m * vec2(2.5, 2.3)) - 0.5; float s = yulduz(q, 6.0); c = mix(vec3(0.045, 0.085, 0.085), OLTIN * 0.8, chiziq(s, 0.022)); } // pastki izora
	c = mix(c, OLTIN, chiziq(m.y - 1.32, 0.035));
	c = mix(c, OLTIN * 0.7, chiziq(abs(X) - 1.52, 0.03));
	vec2 pl = fract(m * 4.0); c *= 0.88 + 0.12 * smoothstep(0.0, 0.05, min(min(pl.x, 1.0 - pl.x), min(pl.y, 1.0 - pl.y)));
	yalt = 0.28;
	return c;
}
vec3 gilam(vec2 u) { // u 0..1
	vec2 m = u * olcham; vec2 q = min(m, olcham - m); float ch = min(q.x, q.y);
	vec3 qiz = vec3(0.16, 0.028, 0.022), kok = vec3(0.022, 0.030, 0.07), och = vec3(0.30, 0.225, 0.14);
	vec2 g = fract(m * 2.2) - 0.5; float y = yulduz(g, 8.0);
	vec3 c = mix(qiz, kok, smoothstep(0.02, -0.02, y));
	c = mix(c, och, chiziq(y, 0.02));
	c = mix(c, och * 0.75, chiziq(islimi(vec2(m.x * 3.0, fract(m.y * 3.0) - 0.5)), 0.035) * 0.7);
	vec2 o = (u - 0.5) * olcham; float r = length(o * vec2(1.0, 0.72)) - 1.7 - 0.07 * cos(atan(o.y, o.x) * 24.0);
	c = mix(c, mix(kok, och, chiziq(islimi(vec2(atan(o.y, o.x) * 3.82, r * 2.2 + 0.6)), 0.05) * 0.8 + chiziq(islimi(vec2(atan(o.y, o.x) * 1.91, r * 2.2 + 1.8)), 0.05) * 0.8), smoothstep(0.03, -0.03, r)); c = mix(c, och, chiziq(r, 0.04) + chiziq(r + 0.1, 0.02) + chiziq(r + 0.95, 0.03));
	if (ch < 0.9) { float s = q.x < q.y ? m.y : m.x; c = mix(kok, och, chiziq(islimi(vec2(s * 2.2, (ch - 0.45) * 2.4)), 0.05)); c = mix(c, qiz * 1.6, chiziq(ch - 0.86, 0.05) + chiziq(ch - 0.08, 0.05)); }
	return c * (0.8 + 0.35 * sh(m * vec2(9.0, 60.0))); // tuk
}
void vertex() { nw = NORMAL; }
void fragment() {
	vec2 m = UV * olcham;
	float yal = 0.8; vec3 c;
	SPECULAR = 0.5;
	if (tur == 0) c = koshin(m, yal);
	else if (tur == 1) { c = gilam(UV); yal = 0.95; SPECULAR = 0.15; }
	else if (tur == 2) {
		vec2 q = m / 1.6; float qora = step(0.5, fract((floor(q.x) + floor(q.y)) * 0.5));
		float t = sh(m * 1.3 + 3.0 * sh(m * 0.7)); float tm = smoothstep(0.03, 0.0, abs(t - 0.5));
		c = mix(vec3(0.30, 0.285, 0.265), vec3(0.21, 0.205, 0.205), qora) * (0.85 + 0.3 * t) - tm * 0.05;
		vec2 f = fract(q); c *= 0.6 + 0.4 * smoothstep(0.0, 0.012, min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y))); yal = 0.16;
	} else if (tur == 3) {
		float i = islimi(vec2(m.y * 0.7, fract(m.x * 1.1) - 0.5)); float y = yulduz(fract(m * vec2(1.1, 0.7)) - 0.5, 8.0);
		float o = min(smoothstep(0.0, 0.07, i), smoothstep(0.0, 0.05, abs(y)));
		c = mix(vec3(0.21, 0.085, 0.035), vec3(0.07, 0.025, 0.012), o) * (0.8 + 0.4 * sh(m * vec2(30.0, 2.0))); yal = 0.5;
	} else if (tur == 4) { float i = islimi(m * 2.2); c = mix(OLTIN * 1.25, OLTIN * 0.35, smoothstep(0.02, 0.1, i)); yal = 0.32; METALLIC = 0.35; }
	else { vec2 q = fract(m / 1.6) - 0.5; float y = yulduz(q, 12.0); c = mix(vec3(0.02, 0.06, 0.2), vec3(0.16, 0.05, 0.03), smoothstep(0.02, -0.02, y)); c = mix(c, OLTIN, chiziq(y, 0.02) + chiziq(max(abs(q.x), abs(q.y)) - 0.48, 0.03)); }
	ALBEDO = c; ROUGHNESS = yal;
}
