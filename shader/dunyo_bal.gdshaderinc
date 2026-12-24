// Butun dunyo balandligi: 16 bit (r past, g yuqori bayt), 5 m katak, silliq B-splayn. kod/olam.gd bal() bilan bir xil
uniform highp sampler2DArray bal_x : filter_nearest, repeat_disable; // ikki qatlam: har biri 3200 katak
uniform float h0 = 0.0;
const vec2 OLCHAM = vec2(6400.0, 2732.0), ORTA = vec2(2496.0, 1878.0); // ORTA: (0,0) nuqta turgan katak
vec3 qatlam(vec2 px) { float q = step(3200.0, px.x); return vec3((px.x - q * 3200.0 + 8.0) / 3216.0, px.y / 2732.0, q); } // piksel -> ikki qatlamli rasm (asbob/dunyo.py ikki)
float qor_y(vec2 w) { return 104.0 + 46.0 * smoothstep(3800.0, 6500.0, w.x) * smoothstep(-900.0, 300.0, w.y); } // qor chizig'i: Tibetda ancha baland. kod/olam.gd qor_y
float dh(ivec2 p) { p = clamp(p, ivec2(0), ivec2(OLCHAM) - 1); int q = p.x / 3200; vec4 t = texelFetch(bal_x, ivec3(p.x - q * 3200, p.y, q), 0); return t.r * 10.2 + t.g * 2611.2; }
vec3 dbal(vec2 w) { // balandlik, x va z bo'yicha qiyalik
	vec2 p = clamp(w * 0.2 + ORTA - 0.5, vec2(1.0), OLCHAM - 2.51), i = floor(p + 0.5), f = p - i;
	ivec2 c = ivec2(i);
	vec2 a = 0.5 * (0.5 - f) * (0.5 - f), q = 0.5 * (0.5 + f) * (0.5 + f), b = 1.0 - a - q, da = f - 0.5, dq = f + 0.5, db = -2.0 * f;
	vec3 X = vec3(a.x, b.x, q.x), D = vec3(da.x, db.x, dq.x);
	vec3 s0 = vec3(dh(c + ivec2(-1, -1)), dh(c + ivec2(0, -1)), dh(c + ivec2(1, -1)));
	vec3 s1 = vec3(dh(c + ivec2(-1, 0)), dh(c), dh(c + ivec2(1, 0)));
	vec3 s2 = vec3(dh(c + ivec2(-1, 1)), dh(c + ivec2(0, 1)), dh(c + ivec2(1, 1)));
	vec3 r = vec3(dot(X, s0), dot(X, s1), dot(X, s2));
	return vec3(dot(vec3(a.y, b.y, q.y), r) + h0, dot(vec3(a.y, b.y, q.y), vec3(dot(D, s0), dot(D, s1), dot(D, s2))) * 0.2, dot(vec3(da.y, db.y, dq.y), r) * 0.2);
}
