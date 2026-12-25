shader_type spatial;
// Eshik o'rni: devor kesilmaydi, ichkarisi (yoki uydan qaraganda hovli) va ikki tavaqa shu to'rtburchakda nur yo'li bilan chiziladi
render_mode unshaded, cull_back, shadows_disabled;
uniform sampler2D yogoch : source_color, repeat_enable, filter_linear_mipmap;
uniform vec2 olch = vec2(1.25, 2.15);
uniform float och : hint_range(0.0, 1.0) = 0.0; // tavaqalar ochilishi
uniform float kun = 1.0;
uniform bool tashqi = false; // true: uy ichidan hovliga qarash
varying vec3 p;
varying vec3 k;

void vertex() {
	p = VERTEX;
	k = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
}

vec3 xona(vec3 q, vec3 n, float uz) {
	vec3 r;
	if (tashqi) {
		vec3 osmon = mix(vec3(0.02, 0.03, 0.07), vec3(0.62, 0.74, 0.90), kun);
		r = n.y > 0.5 ? vec3(0.50, 0.40, 0.29) : vec3(0.58, 0.46, 0.33);
		r *= (0.86 + 0.14 * texture(yogoch, q.xz * 0.23 + q.y * 0.17).r) * mix(0.05, 0.95, kun);
		return n.y < 0.5 && q.y > 2.4 ? osmon : r;
	}
	vec3 chiroq = vec3(0.0, olch.y * 0.72, -3.2);
	r = n.y > 0.5 ? mix(vec3(0.34, 0.06, 0.05), vec3(0.42, 0.29, 0.14), step(0.82, abs(fract(q.z * 1.4) * 2.0 - 1.0))) : n.y < -0.5 ? vec3(0.22, 0.14, 0.08) : vec3(0.60, 0.46, 0.32);
	vec3 l = chiroq - q;
	return r * (0.07 + 0.22 * kun * smoothstep(-3.5, 0.0, q.z) + vec3(1.0, 0.74, 0.46) * 3.4 * max(0.22, dot(n, normalize(l))) / (1.0 + dot(l, l)));
}

void fragment() {
	vec3 d = normalize(p - k);
	vec3 a = tashqi ? vec3(-7.0, 0.0, -8.0) : vec3(-olch.x * 0.5 - 0.7, 0.0, -4.4);
	vec3 b = tashqi ? vec3(7.0, 30.0, 0.0) : vec3(olch.x * 0.5 + 0.7, olch.y + 0.5, 0.0);
	vec3 t3 = (mix(a, b, step(vec3(0.0), d)) - p) / d;
	float t = min(min(t3.x, t3.y), t3.z);
	vec3 n = t == t3.x ? vec3(-sign(d.x), 0.0, 0.0) : t == t3.y ? vec3(0.0, -sign(d.y), 0.0) : vec3(0.0, 0.0, 1.0);
	vec3 c = xona(p + d * t, n, t);
	float en = olch.x * 0.5;
	float yor = tashqi ? 0.42 : mix(0.035, 0.62, kun);
	for (float s = -1.0; s < 2.0; s += 2.0) { // tavaqa: s tomondagi oshiq-moshiqdan ichkariga buriladi
		float e = och * 1.62;
		vec2 y = vec2(-s * cos(e), -sin(e)); // tavaqa bo'ylab
		vec2 m = vec2(y.y, -y.x);
		vec2 o = p.xz - vec2(s * en, 0.0);
		float w = dot(d.xz, m);
		if (abs(w) < 0.0001) continue;
		float g = -dot(o, m) / w;
		if (g < -0.0001 || g > t) continue;
		vec3 q = p + d * g;
		float u = dot(q.xz - vec2(s * en, 0.0), y);
		if (u < 0.0 || u > en) continue;
		t = g;
		vec2 uv = vec2(u / en, q.y / olch.y);
		c = texture(yogoch, vec2(uv.x * 0.5 * s, uv.y * 2.0)).rgb * vec3(0.70, 0.60, 0.52);
		vec2 h = abs(fract(uv * vec2(1.0, 3.0)) - 0.5); // uch taxtali romi va zulfin
		c *= max(h.x, h.y) > 0.40 ? 1.0 : 0.72;
		c *= smoothstep(0.0, 0.03, u) * smoothstep(0.0, 0.03, en - u) * 0.6 + 0.4;
		if (distance(vec2(u, q.y), vec2(en - 0.09, olch.y * 0.48)) < 0.045) c = vec3(0.50, 0.36, 0.14);
		c *= yor * (tashqi ? 1.0 : mix(1.0, 0.45, och)) * (0.8 + 0.2 * uv.y);
	}
	ALBEDO = c;
}
