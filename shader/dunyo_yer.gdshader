shader_type spatial;
// Ochiq dunyo yeri (CDLOD): har bo'lak 16x16 katak, INSTANCE_CUSTOM.x shu daraja tugaydigan masofa
#define QATLAM
#include "yer_rang.gdshaderinc"
#include "dunyo_bal.gdshaderinc"
#include "bulut.gdshaderinc"
#include "dala.gdshaderinc"
// Ko'p telefon bitta shaderda 16 tadan ortiq teksturani ko'tarmaydi, dvijok 4 tasini o'zi oladi: shuning uchun qatlamlarga yig'ilgan (kod/siqiq.gd qavat)
#ifdef YENGIL
uniform sampler2DArray olam_d : filter_linear_mipmap, repeat_disable;
uniform sampler2DArray yer_r : source_color, repeat_enable, filter_linear_mipmap;
varying float blt; // bulut soyasi yirik: nuqtada hisoblansa ham farqi ko'rinmaydi
#else
uniform sampler2DArray olam_d : filter_linear_mipmap_anisotropic, repeat_disable; // 0,1: rg qiyalik, b suv yo'li; 2,3: r suv, g yo'l, b ko'kat
uniform sampler2DArray yer_r : source_color, repeat_enable, filter_linear_mipmap_anisotropic; // maysa, quruq, shag'al, qoya
#endif
uniform sampler2D rang_d : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2DArray yer_n : repeat_enable, filter_linear_mipmap; // maysa, shag'al
uniform vec3 kam;
uniform vec4 fasl = vec4(0.0); // bahor, kuz, qish, tun (kod/yer.gd fasl_qoy)
varying vec3 w;
varying vec2 qiya; // balandlikning aniq qiyaligi
void vertex() {
	float s = MODEL_MATRIX[0].x;
	vec2 g = VERTEX.xz, p = MODEL_MATRIX[3].xz + g * s;
	float k = clamp((distance(p, kam.xz) / INSTANCE_CUSTOM.x - 0.66) * 3.4, 0.0, 1.0);
	g -= fract(g * 0.5) * 2.0 * k; // chetida yirik katakka silliq o'tadi: yoriq bo'lmaydi
	p = MODEL_MATRIX[3].xz + g * s;
	vec3 by = dbal(p);
	float y = by.x;
	qiya = by.yz;
	VERTEX = vec3(g.x, y / MODEL_MATRIX[1].y, g.y);
	w = vec3(p.x, y, p.y);
	NORMAL = vec3(0.0, 1.0, 0.0);
#ifdef YENGIL
	blt = bulut(p);
#endif
}
#ifdef YENGIL
// Tejamkor va O'rta: to'liq nusxasi har nuqtada 30-40 marta rasm o'qiydi, bunisi 10 tacha. Ranglari bir xil, mayda qatlamlari kam
void fragment() {
	vec2 px = w.xz * 0.2 + ORTA, ux = dFdx(px) / vec2(3216.0, 2732.0), uy = dFdy(px) / vec2(3216.0, 2732.0), X1 = dFdx(w.xz), X2 = dFdy(w.xz);
	vec3 uq = qatlam(px);
	float d = length(w - CAMERA_POSITION_WORLD), uz = smoothstep(12.0, 70.0, d), olis = smoothstep(60.0, 420.0, d), yq0 = 1.0 - smoothstep(9.0, 34.0, d);
	vec3 t = textureGrad(olam_d, uq, ux, uy).rgb, m = textureGrad(olam_d, uq + vec3(0.0, 0.0, 2.0), ux, uy).rgb, C = texture(rang_d, px / OLCHAM).rgb;
	vec3 a = texture(sh, w.xz * 0.008).rgb, b = texture(sh, w.xz * 0.043).rgb, e = texture(sh, w.zx * 0.13).rgb, kt = a.brg;
	vec4 dq = vec4(0.0);
	float ya = 0.0;
	vec3 dl = olis < 1.0 ? dala_ol(w.xz, 3, -1.0, X1, X2, dq, ya) : vec3(0.0);
	int et = int(dl.b * 0.5);
	float quruqmi = 1.0 - smoothstep(0.05, 0.3, m.r);
	ya *= quruqmi;
	m.b = max(mix(m.b, max(m.b, smoothstep(0.68, 0.53, C.r) * 0.84), fasl.x), ya * 0.85);
	C = mix(C, vec3(0.20, 0.215, 0.105), max(ya * 0.7, smoothstep(0.30, 0.85, m.b) * 0.6));
	vec3 n = vec3(t.r * 2.0 - 1.0, 0.0, t.g * 2.0 - 1.0);
	n.y = sqrt(max(0.02, 1.0 - dot(n.xz, n.xz)));
	n = normalize(mix(normalize(vec3(-qiya.x, 1.0, -qiya.y)), n, smoothstep(50.0, 160.0, d)));
	vec2 u1 = w.xz * 0.34;
	vec3 g1 = texture(yer_r, vec3(u1, 0.0)).rgb, g2 = max(vec3(0.02), mix(vec3(0.42, 0.30, 0.20), texture(yer_r, vec3(w.zx * 0.27, 1.0)).rgb, 1.3));
	float qt = clamp(1.0 - m.b * 1.15 + (a.r - 0.5) * 0.9 + (b.g - 0.5) * 0.5 - (g1.g - 0.35) * 0.4, 0.0, 1.0);
	vec3 o = mix(g1, g2, qt) * tus * (0.72 + 0.56 * b.r);
	float l = dot(o, vec3(0.3, 0.55, 0.15));
	o = mix(o, C * (0.24 + l * 2.5) * mix(vec3(0.98, 0.97, 0.9), vec3(0.70, 0.78, 0.52), m.b), 0.62);
	o *= 0.86 + 0.28 * kt.g;
	o = mix(o, o * vec3(0.94, 1.05, 0.86), fasl.x * smoothstep(0.1, 0.5, m.b));
	o = mix(o, o * vec3(1.12, 0.95, 0.72), fasl.y * smoothstep(0.1, 0.5, m.b));
	o = mix(o, o * mix(vec3(0.52, 0.60, 0.50), vec3(1.30, 1.18, 1.02), smoothstep(0.34, 0.66, e.g * 0.55 + b.b * 0.45)), 0.35 + 0.45 * uz);
	o = tabiiy(o);
	o /= 1.0 + 1.9 * max(0.0, dot(o, vec3(0.33)) - 0.19);
	o *= mix(vec3(1.0), vec3(1.30, 1.55, 0.95), fasl.x * smoothstep(0.35, 0.8, m.b) * uz);
	o = mix(o, vec3(0.30, 0.035, 0.02), 0.42 * fasl.x * smoothstep(0.35, 0.7, m.b) * smoothstep(0.54, 0.66, a.b) * smoothstep(0.50, 0.64, e.b * 0.5 + b.g * 0.5) * smoothstep(10.0, 40.0, d));
	float tekis = smoothstep(0.88, 0.95, n.y), ek = dl.g * tekis * quruqmi * (1.0 - smoothstep(0.15, 0.4, m.g)), ariq = 0.0;
	vec2 eyo = vec2(0.0);
	if (ek > 0.02) { // dala egatlari
		bool yo = fract(dl.b * 0.5) > 0.25;
		float rr = (yo ? dq.x : dq.y) * TAU / (et == 2 ? 0.95 : et == 3 ? 1.25 : et == 6 ? 0.5 : 0.6) + (b.r - 0.5) * 1.6, yq = 1.0 - smoothstep(18.0, 60.0, d), eg = cos(rr);
		eyo = (yo ? vec2(dq.z, -dq.w) : vec2(dq.w, dq.z)) * sin(rr) * yq * (et == 2 ? 0.75 : et == 3 ? 0.55 : et == 5 || et == 7 ? 0.0 : 0.22);
		vec3 e1 = ekin(et, fasl), tp2 = g2 * tus * vec3(0.54, 0.47, 0.41);
		e1 = mix(e1, tp2 * 0.9, 0.42 * (1.0 - uz));
		if (et == 3) e1 = mix(e1, tp2, (0.5 - 0.5 * eg) * yq + 0.35 * (1.0 - yq));
		e1 *= (0.55 + 1.5 * mix(dot(g1, vec3(0.4)), 0.3, uz)) * (0.8 + 0.4 * b.r) * (1.0 + 0.32 * eg * yq * (et == 5 ? 0.0 : 1.0)) * (0.82 + 0.36 * b.b);
		ariq = (et == 7 ? 1.0 : et == 6 ? 0.55 * smoothstep(0.3, 0.6, 0.5 - 0.5 * eg * yq) : 0.0) * (1.0 - fasl.z) * smoothstep(0.35, 0.7, ek);
		o = mix(o, e1, ek * 0.92);
	}
	float tap = ya * (1.0 - ek) * smoothstep(0.42, 0.58, b.g * 0.4 + e.g * 0.35 + kt.r * 0.25) * tekis;
	o = mix(o, mix(g2, mix(vec3(0.30, 0.215, 0.14), vec3(0.23, 0.19, 0.155), smoothstep(0.4, 0.62, a.g)), 0.5) * tus, tap * 0.8);
	o *= mix(1.0, smoothstep(0.02, 0.30, dot(g1, vec3(0.4))) * 0.55 + 0.62, 1.0 - olis);
	float yl = max(smoothstep(0.30, 0.62, m.g + (b.r - 0.5) * 0.6) * quruqmi, smoothstep(0.18, 0.60, dl.r + (b.r - 0.5) * 0.45) * 0.92);
	o = mix(o, mix(g2 * tus, C, 0.35) * vec3(0.98, 0.84, 0.70) * (0.76 + 0.46 * b.b) * (1.0 - 0.22 * smoothstep(0.75, 0.95, m.g) * a.b), yl * 0.88);
	float yoq = max(yl, tap), don = 1.0;
	if (yq0 > 0.0) { // oyoq ostida: barg, kesak va tosh donalari bitta o'qishda
		bool tosh = qt > 0.5 || yoq > 0.4;
		float dn = dot(textureGrad(yer_r, vec3(w.zx * (tosh ? 0.62 : 1.31), tosh ? 2.0 : 0.0), X1.yx * (tosh ? 0.62 : 1.31), X2.yx * (tosh ? 0.62 : 1.31)).rgb, vec3(1.0));
		don = mix(1.0, tosh ? clamp(dn * 1.45 - 0.1, 0.45, 1.55) : clamp(dn * 2.3 - 0.42, 0.36, 1.7), yq0);
	}
	o *= don * mix(0.84, 0.50, max(max(qt, smoothstep(0.09, 0.21, dot(o, vec3(0.3, 0.55, 0.15)))), max(yl * 0.85, ek * 0.7)));
	if (d < 160.0) for (int i = 0; i < 2; i++) { // qal'a ichidagi yotqizilgan tosh
		vec2 f = w.xz - jo[i].xy;
		float r1 = length(f);
		if (jr[i].z < 1.0 || r1 > jr[i].z + 10.0) continue;
		vec2 k = vec2(f.x * jo[i].z - f.y * jo[i].w, f.x * jo[i].w + f.y * jo[i].z), u = k / vec2(1.05, 0.68);
		float ch = (b.g - 0.5) * 2.2, tk_y = max(smoothstep(4.6, 3.9, abs(k.x) + ch) * step(0.0, k.y), smoothstep(12.6, 11.4, r1 + ch)) * smoothstep(jr[i].z + 9.0, jr[i].z + 2.0, r1 + ch * 3.0);
		u.x += fract(sin(floor(u.y) * 12.9898) * 43758.5);
		vec2 ch2 = min(fract(u), 1.0 - fract(u)) * vec2(1.05, 0.68);
		float h = fract(sin(dot(floor(u), vec2(12.9898, 78.233))) * 43758.5), px1 = max(fwidth(k.x), fwidth(k.y));
		vec3 ts1 = mix(vec3(0.215, 0.183, 0.142), vec3(0.275, 0.242, 0.195), h) * mix(mix(0.62, 0.92, smoothstep(0.03, 0.3, px1)), 1.0, smoothstep(0.012, 0.045 + px1, min(ch2.x, ch2.y) + (e.g - 0.5) * 0.03));
		o = mix(o, mix(ts1, o, smoothstep(0.36, 0.74, a.g * 0.35 + e.r * 0.30 + b.r * 0.35) * 0.75), tk_y * 0.94);
		yoq = max(yoq, tk_y);
	}
	float ny = n.y + (b.g - 0.5) * 0.2 - max(0.0, w.y - 55.0) * 0.0016;
	vec3 c = o;
	if (ny < 0.90) { // qoya: tik yuzaga yondan, nishabga tepadan bir marta
		vec2 yon = n.y > 0.72 ? w.xz : abs(n.x) > abs(n.z) ? w.zy : w.xy, y1 = n.y > 0.72 ? X1 : abs(n.x) > abs(n.z) ? dFdx(w.zy) : dFdx(w.xy), y2 = n.y > 0.72 ? X2 : abs(n.x) > abs(n.z) ? dFdy(w.zy) : dFdy(w.xy);
		float os = d < 160.0 ? 0.11 : 0.03;
		vec3 r = textureGrad(yer_r, vec3(yon * os, 3.0), y1 * os, y2 * os).rgb;
		r = mix(vec3(dot(r, vec3(0.33))), r, 0.55) * vec3(0.66, 0.62, 0.58) * (0.8 + 0.35 * a.b);
		c = mix(mix(r, C * dot(r, vec3(1.3)), 0.35), o, smoothstep(0.74, 0.90, ny));
	}
	float qiyal = smoothstep(0.985, 0.90, n.y) * (1.0 - ek) * (1.0 - smoothstep(500.0, 1400.0, d));
	c *= mix(1.0, 0.72 + 0.5 * a.g, qiyal);
	c = mix(c, vec3(0.062, 0.070, 0.036) * (0.7 + 0.6 * b.r), qiyal * smoothstep(0.54, 0.62, b.b * 0.55 + e.r * 0.45 + (m.b - 0.4) * 0.12) * smoothstep(14.0, 45.0, d) * 0.72 * (1.0 - fasl.z));
	c = mix(vec3(dot(c, vec3(0.3, 0.55, 0.15))), c, 0.86 - 0.24 * yoq);
	c *= 1.0 - smoothstep(0.35, 0.85, t.b) * 0.32;
	float ey = (px.y - 1024.0) / 1708.0;
	float qor = smoothstep(-5.0, 5.0, w.y - qor_y(w.xz) + fasl.z * mix(135.0, 20.0, smoothstep(0.50, 0.92, ey)) + clamp(ey, 0.0, 1.0) * 22.0 - 11.0 + (b.r - 0.5) * 22.0 + (e.r - 0.5) * 16.0) * smoothstep(0.55, 0.76, n.y) * (1.0 - 0.75 * yl * fasl.z);
	c = mix(c, mix(vec3(0.60, 0.66, 0.76), vec3(0.76, 0.78, 0.81), smoothstep(0.35, 0.6, b.g * 0.6 + e.g * 0.4)), qor);
	float sv = smoothstep(0.44, 0.54, m.r + (b.r - 0.5) * 0.05), namq = smoothstep(0.16, 0.30, m.r + (b.b - 0.5) * 0.16) * (1.0 - qor);
	c = mix(c, vec3(0.150, 0.132, 0.108) * (0.45 + 0.9 * e.g), namq * 0.68) * (1.0 - 0.48 * smoothstep(0.30, 0.44, m.r));
	vec2 tq = vec2(0.0);
	if (sv > 0.0) {
		tq = (textureGrad(sh, w.xz * 0.09 + TIME * vec2(0.021, 0.013), X1 * 0.09, X2 * 0.09).gb - textureGrad(sh, w.xz * 0.07 - TIME * vec2(0.017, 0.02), X1 * 0.07, X2 * 0.07).gb) * (1.0 - 0.75 * olis);
		c = mix(c, mix(mix(c * vec3(0.55, 0.62, 0.50), vec3(0.060, 0.088, 0.062), 0.55 + 0.45 * smoothstep(0.48, 0.62, m.r)), vec3(0.012, 0.055, 0.080), smoothstep(0.62, 1.0, m.r)), sv);
	}
	c = mix(c, vec3(0.03, 0.05, 0.045), ariq * 0.75);
	ALBEDO = c * mix(blt, 1.0, sv * 0.6);
	ROUGHNESS = mix(mix(0.95, 0.75, qor), 0.07, max(sv, ariq * 0.9));
	SPECULAR = mix(0.2, mix(0.22, 0.55, smoothstep(0.50, 0.66, m.r)), sv);
	vec2 mk = vec2(0.0);
	if (d < 200.0) { float no = d < 40.0 ? 0.38 : 0.06, qk = (1.0 - smoothstep(25.0, 40.0, d)) * 0.9 + smoothstep(40.0, 60.0, d) * (1.0 - smoothstep(120.0, 200.0, d)) * 0.5; mk = (textureGrad(yer_n, vec3(w.xz * no, qt > 0.5 ? 1.0 : 0.0), X1 * no, X2 * no).rg * 2.0 - 1.0) * vec2(1.0, -1.0) * qk; }
	mk = mk * (1.0 - ariq) + eyo * ek;
	n = normalize(mix(n + vec3(mk.x, 0.0, mk.y), vec3(tq.x * 0.24, 1.0, tq.y * 0.24), sv));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
#else
void fragment() {
	vec2 px = w.xz * 0.2 + ORTA, uv = px / OLCHAM, ux = dFdx(px) / vec2(3216.0, 2732.0), uy = dFdy(px) / vec2(3216.0, 2732.0);
	vec3 uq = qatlam(px);
	float d = length(w - CAMERA_POSITION_WORLD), uz = smoothstep(12.0, 70.0, d), olis = smoothstep(60.0, 420.0, d);
	vec3 t = textureGrad(olam_d, uq, ux, uy).rgb, m = textureGrad(olam_d, uq + vec3(0.0, 0.0, 2.0), ux, uy).rgb, C = texture(rang_d, uv).rgb;
	vec4 dq;
	float ya;
	vec3 dl = dala_ol(w.xz, 6, -1.0, dFdx(w.xz), dFdy(w.xz), dq, ya);
	int et = int(dl.b * 0.5);
	ya *= 1.0 - smoothstep(0.05, 0.3, m.r);
	m.b = max(bahor_kk(m.b, C, fasl.x, w.xz), ya * 0.85);
	C = mix(C, vec3(0.20, 0.215, 0.105), max(ya * 0.7, smoothstep(0.30, 0.85, m.b) * 0.6)); // voha yam-yashil
	vec3 n = vec3(t.r * 2.0 - 1.0, 0.0, t.g * 2.0 - 1.0);
	n.y = sqrt(max(0.02, 1.0 - dot(n.xz, n.xz)));
	n = normalize(mix(normalize(vec3(-qiya.x, 1.0, -qiya.y)), n, smoothstep(50.0, 160.0, d))); // yaqinda rasm kataklari yo'l-yo'l ko'rinmaydi
	vec3 a = texture(sh, w.xz * 0.008).rgb, b = texture(sh, w.xz * 0.043).rgb, kt = texture(sh, w.xz * 0.0011).rgb;
	vec3 g1 = mix(texture(yer_r, vec3(w.xz * 0.38, 0.0)).rgb, texture(yer_r, vec3(w.zx * 0.071, 0.0)).rgb, 0.12 + 0.73 * uz);
	vec3 g2 = mix(texture(yer_r, vec3(w.xz * 0.31, 1.0)).rgb, texture(yer_r, vec3(w.zx * 0.057, 1.0)).rgb, 0.12 + 0.73 * uz);
	g2 = max(vec3(0.02), mix(vec3(0.42, 0.30, 0.20), g2, 1.0 + 0.55 * (1.0 - uz))); // yaqinda kesaklar aniqroq
	float qt = clamp(1.0 - m.b * 1.15 + (a.r - 0.5) * 0.9 + (b.g - 0.5) * 0.5 - (g1.g - 0.35) * 0.4, 0.0, 1.0);
	vec3 e = texture(sh, w.zx * 0.13).rgb; // butazor va siyrak joylar: yalang tekis ko'rinmaydi
	vec2 X1 = dFdx(w.xz), X2 = dFdy(w.xz);
	float tk = smoothstep(0.35, 0.85, qt) * smoothstep(0.38, 0.52, b.g * 0.5 + kt.b * 0.35 + e.r * 0.15); // cho'lda yorilgan yer va shag'al dog'lari
	float shk = 0.0;
	if (tk > 0.01) {
		vec3 g3 = mix(textureGrad(yer_r, vec3(w.xz * 0.30, 2.0), X1 * 0.30, X2 * 0.30).rgb, textureGrad(yer_r, vec3(w.zx * 0.053, 2.0), X1.yx * 0.053, X2.yx * 0.053).rgb, 0.1 + 0.8 * uz);
		shk = dot(g3, vec3(1.0));
		g2 = mix(g2, g3 * 1.35, tk);
	}
	vec3 o = mix(g1, g2, qt) * tus * (0.72 + 0.56 * b.r);
	// sun'iy yo'ldosh rangi: cho'l sariq, voha yashil, tog' kulrang
	float l = dot(o, vec3(0.3, 0.55, 0.15));
	o = mix(o, C * (0.24 + l * 2.5) * mix(vec3(0.98, 0.97, 0.9), vec3(0.70, 0.78, 0.52), m.b), 0.62);
	o *= 0.86 + 0.28 * kt.g;
	float yq0 = 1.0 - smoothstep(9.0, 34.0, d); // oyoq ostida: mayda barg, kesak va tosh donalari
	vec3 dn = yq0 > 0.0 ? textureGrad(yer_r, vec3(w.xz * 1.17, 1.0), dFdx(w.xz) * 1.17, dFdy(w.xz) * 1.17).rgb : vec3(0.0), dm = yq0 > 0.0 ? textureGrad(yer_r, vec3(w.zx * 1.31, 0.0), dFdx(w.zx) * 1.31, dFdy(w.zx) * 1.31).rgb : vec3(0.0);
	float don = mix(1.0, clamp(mix(dot(dm, vec3(1.0)) * 1.55, dot(dn, vec3(1.0)) * 0.82, qt) * mix(1.5, 1.1, qt) - mix(0.42, 0.04, qt), 0.36, 1.7), yq0); // ko'kalamzorda barglar orasi to'q
	o = mix(o, o * vec3(0.94, 1.05, 0.86), fasl.x * smoothstep(0.1, 0.5, m.b + (a.g - 0.5) * 0.5)); // bahorda ko'karadi, kuzda sarg'ayadi
	o = mix(o, o * vec3(1.12, 0.95, 0.72), fasl.y * smoothstep(0.1, 0.5, m.b));
	o = mix(o, o * mix(vec3(0.52, 0.60, 0.50), vec3(1.30, 1.18, 1.02), smoothstep(0.34, 0.66, e.g * 0.55 + b.b * 0.45)), 0.35 + 0.45 * uz);
	o = tabiiy(o);
	o /= 1.0 + 1.9 * max(0.0, dot(o, vec3(0.33)) - 0.19); // cho'l qumi oqarib ketmasin
	o *= mix(vec3(1.0), vec3(1.30, 1.55, 0.95), fasl.x * smoothstep(0.35, 0.8, m.b) * uz); // o't tugagan joyda yer ham o'tdek yashil
	float lola = fasl.x * smoothstep(0.35, 0.7, m.b) * smoothstep(0.54, 0.66, texture(sh, w.zx * 0.0052 + 0.31).b) * smoothstep(0.50, 0.64, e.b * 0.5 + b.g * 0.5) * smoothstep(10.0, 40.0, d); // lolazor uzoqdan qizarib ko'rinadi (yaqinda gullarning o'zi: ot.gdshaderinc)
	o = mix(o, vec3(0.30, 0.035, 0.02), lola * 0.42);
	// dalalar: egatlar, ekin rangi, ariq suvi
	float ek = dl.g * smoothstep(0.88, 0.95, n.y) * (1.0 - smoothstep(0.05, 0.3, m.r)) * (1.0 - smoothstep(0.15, 0.4, m.g)), eg = 0.0, ariq = 0.0;
	vec2 eyo = vec2(0.0);
	if (ek > 0.02) {
		bool yo = fract(dl.b * 0.5) > 0.25;
		float qad = et == 2 ? 0.95 : et == 3 ? 1.25 : et == 6 ? 0.5 : 0.6, rr = (yo ? dq.x : dq.y) * TAU / qad + (b.r - 0.5) * 1.6, yq = 1.0 - smoothstep(18.0, 60.0, d);
		eg = cos(rr);
		eyo = (yo ? vec2(dq.z, -dq.w) : vec2(dq.w, dq.z)) * sin(rr) * yq * (et == 2 ? 0.75 : et == 3 ? 0.55 : et == 5 || et == 7 ? 0.0 : 0.22);
		vec3 e1 = ekin(et, fasl), tp2 = mix(vec3(dot(g2, vec3(0.33))), g2, 0.55) * tus * vec3(0.56, 0.48, 0.40);
		e1 = mix(e1, tp2 * 0.9, 0.42 * (1.0 - uz)); // yaqinda ekin tagidagi tuproq ko'rinadi, rang-barang yo'l-yo'l emas
		if (et == 3) e1 = mix(e1, tp2, (0.5 - 0.5 * eg) * yq + 0.35 * (1.0 - yq));
		e1 *= (0.55 + 1.5 * mix(dot(g1, vec3(0.4)), 0.3, uz)) * (0.8 + 0.4 * b.r) * (1.0 + 0.32 * eg * yq * (et == 5 ? 0.0 : 1.0)) * (0.82 + 0.36 * b.b);
		if (et == 7 || et == 6) ariq = (et == 7 ? 1.0 : 0.55 * smoothstep(0.3, 0.6, 0.5 - 0.5 * eg * yq)) * (1.0 - fasl.z);
		o = mix(o, e1, ek * 0.92);
		ariq *= smoothstep(0.35, 0.7, ek);
	}
	float tap = ya * (1.0 - ek) * smoothstep(0.42, 0.58, b.g * 0.4 + e.g * 0.35 + kt.r * 0.25) * smoothstep(0.88, 0.95, n.y); // aholi toptagan yalang tuproq
	o = mix(o, mix(g2, mix(vec3(0.30, 0.215, 0.14), vec3(0.23, 0.19, 0.155), smoothstep(0.4, 0.62, a.g)), 0.5) * tus, tap * 0.8);
	// yo'l: tuyoqlar yalang'ochlagan tuproq, ikki iz
	o *= mix(1.0, smoothstep(0.02, 0.30, dot(g1, vec3(0.4))) * 0.55 + 0.62, 1.0 - olis); // o't orasidagi soya
	float yl = smoothstep(0.30, 0.62, m.g + (b.r - 0.5) * 0.6 + (g1.g - 0.3) * 0.5 * (1.0 - uz)) * (1.0 - smoothstep(0.05, 0.3, m.r));
	yl = max(yl, smoothstep(0.18, 0.60, dl.r + (b.r - 0.5) * 0.45) * 0.92);
	o = mix(o, mix(g2 * tus, C, 0.35) * vec3(0.98, 0.84, 0.70) * (0.76 + 0.46 * b.b) * (1.0 - 0.22 * smoothstep(0.75, 0.95, m.g) * a.b), yl * 0.88);
	float ty = max(yl, tap * 0.8) * (1.0 - smoothstep(12.0, 48.0, d)); // yo'l va ko'cha yaqinda: mayda tosh, kesak va izlar aniq ko'rinadi
	if (ty > 0.01) {
		float ts = dot(textureGrad(yer_r, vec3(w.zx * 0.46, 2.0), X1.yx * 0.46, X2.yx * 0.46).rgb, vec3(1.0));
		o *= mix(vec3(1.0), clamp(pow(ts * 1.05, 1.9), 0.22, 1.45) * vec3(0.70, 0.67, 0.64), ty * 0.9);
	}
	if (tk > 0.01) don = mix(don, clamp(pow(shk * 1.75, 1.5), 0.25, 2.0), tk * (1.0 - 0.75 * yl) * (1.0 - 0.6 * olis)); // yoriq va toshlar soyasi bilan
	o *= don * mix(0.84, 0.50, max(max(qt, smoothstep(0.09, 0.21, dot(o, vec3(0.3, 0.55, 0.15)))), max(yl * 0.85, ek * 0.7)));
	o *= 1.0 + max(yl, tap) * yq0 * (clamp(dot(dn, vec3(1.15)), 0.5, 1.6) - 1.0) * 0.8; // ko'chada kesak va tosh
	// qal'a ichi: darvoza ko'chasi va maydon yassi tosh yotqizilgan, qolgani bosilgan tuproq
	float tk_y = 0.0;
	if (d < 260.0) for (int i = 0; i < 2; i++) {
		vec2 f = w.xz - jo[i].xy;
		float r1 = length(f);
		if (jr[i].z < 1.0 || r1 > jr[i].z + 10.0) continue;
		vec2 l = vec2(f.x * jo[i].z - f.y * jo[i].w, f.x * jo[i].w + f.y * jo[i].z);
		float ch = (b.g - 0.5) * 2.2;
		tk_y = max(smoothstep(4.6, 3.9, abs(l.x) + ch) * step(0.0, l.y), smoothstep(12.6, 11.4, r1 + ch)) * smoothstep(jr[i].z + 9.0, jr[i].z + 2.0, r1 + ch * 3.0);
		vec2 u = l / vec2(1.05, 0.68);
		float qr = floor(u.y);
		u.x += fract(sin(qr * 12.9898) * 43758.5);
		vec2 fr = fract(u);
		float h = fract(sin(dot(floor(u), vec2(12.9898, 78.233))) * 43758.5), dn1 = dot(textureGrad(yer_r, vec3(w.zx * 0.35, 3.0), X1.yx * 0.35, X2.yx * 0.35).rgb, vec3(1.15));
		vec2 ch2 = min(fr, 1.0 - fr) * vec2(1.05, 0.68);
		float px1 = max(fwidth(l.x), fwidth(l.y)), jo1 = smoothstep(0.012, 0.045 + px1, min(ch2.x, ch2.y) + (e.g - 0.5) * 0.03);
		vec3 ts1 = mix(vec3(0.215, 0.183, 0.142), vec3(0.275, 0.242, 0.195), h) * clamp(dn1, 0.55, 1.45) * mix(mix(0.62, 0.92, smoothstep(0.03, 0.3, px1)), 1.0, jo1);
		ts1 = mix(ts1, o, smoothstep(0.36, 0.74, a.g * 0.35 + e.r * 0.30 + b.r * 0.35) * 0.75); // ustiga tuproq bosgan joylari
		o = mix(o, ts1, tk_y * 0.94);
		tap = max(tap, tk_y);
	}
	// qoya (faqat tik joyda o'qiladi)
	vec2 yon = abs(n.x) > abs(n.z) ? w.zy : w.xy, y1 = dFdx(yon), y2 = dFdy(yon), x1 = dFdx(w.xz), x2 = dFdy(w.xz);
	float ny = n.y + (b.g - 0.5) * 0.2 - max(0.0, w.y - 55.0) * 0.0016;
	vec3 c = o, r = vec3(0.25);
	vec2 qoya_n = vec2(0.0);
	if (ny < 0.90 || w.y > 85.0) {
		float bk = smoothstep(-0.16, 0.16, abs(n.x) - abs(n.z) + (b.b - 0.5) * 0.2);
		vec2 yb = abs(n.x) > abs(n.z) ? w.xy : w.zy, z1 = dFdx(yb), z2 = dFdy(yb); // ikkinchi yon: chokda ikkalasi qo'shiladi
		float ko = abs(n.x) > abs(n.z) ? 1.0 - bk : bk;
		r = textureGrad(yer_r, vec3(yon * 0.055, 3.0), y1 * 0.055, y2 * 0.055).rgb;
		if (ko > 0.02) r = mix(r, textureGrad(yer_r, vec3(yb * 0.055, 3.0), z1 * 0.055, z2 * 0.055).rgb, ko);
		r = mix(r, textureGrad(yer_r, vec3(w.xz * 0.05, 3.0), x1 * 0.05, x2 * 0.05).rgb, smoothstep(0.60, 0.80, n.y));
		if (uz < 0.99) qoya_n = (textureGrad(yer_n, vec3(yon * 0.21, 1.0), y1 * 0.21, y2 * 0.21).rg * 2.0 - 1.0) * (1.0 - uz);
		if (uz < 0.99) r *= mix(1.0, clamp(dot(textureGrad(yer_r, vec3(w.zx * 0.23, 3.0), x1.yx * 0.23, x2.yx * 0.23).rgb, vec3(1.15)), 0.45, 1.6), (1.0 - uz) * 0.75); // yaqinda qoya cho'zilib ketmaydi
		r = mix(r, textureGrad(yer_r, vec3(yon * 0.009, 3.0), y1 * 0.009, y2 * 0.009).rgb, 0.3 + 0.4 * olis);
		r = mix(vec3(dot(r, vec3(0.33))), r, 0.55) * vec3(0.66, 0.62, 0.58) * (0.8 + 0.35 * a.b);
		r = mix(r, C * dot(r, vec3(1.3)), 0.35);
		r *= 0.86 + 0.28 * smoothstep(0.35, 0.65, textureLod(sh, vec2(w.x * 0.004, w.y * 0.05), 1.0).r);
		c = mix(r, o, smoothstep(0.74, 0.90, ny));
	}
	float qiyal = smoothstep(0.985, 0.90, n.y) * (1.0 - ek); // adirlar: buta va o't to'plari, suv yuvgan yo'llar
	if (qiyal > 0.01 && d < 1400.0) {
		float bt = texture(sh, w.xz * 0.061).b * 0.55 + e.r * 0.45, yu = texture(sh, vec2(w.x + w.z, w.y * 0.35) * 0.021).g;
		float yaq = 1.0 - smoothstep(500.0, 1400.0, d);
		c *= mix(1.0, 0.72 + 0.5 * yu, qiyal * yaq);
		c = mix(c, vec3(0.062, 0.070, 0.036) * (0.7 + 0.6 * b.r), qiyal * yaq * smoothstep(0.54, 0.62, bt + (kt.b - 0.5) * 0.25 + (m.b - 0.4) * 0.12) * smoothstep(14.0, 45.0, d) * 0.72 * (1.0 - fasl.z));
	}
	c = mix(vec3(dot(c, vec3(0.3, 0.55, 0.15))), c, 0.86 - 0.24 * max(yl, tap)); // bosilgan tuproq bo'zroq, qumdek sariq emas
	c *= 1.0 - smoothstep(0.35, 0.85, t.b) * 0.32; // jarlik va soylar to'qroq
	float ey = (px.y - 1024.0) / 1708.0; // iqlim: shimoldan janubga
	float qd = (e.r - 0.5) * 16.0 + (dot(g1, vec3(0.33)) - 0.3) * -34.0 * (1.0 - 0.6 * olis);
	float qor = smoothstep(-5.0, 5.0, w.y - qor_y(w.xz) + fasl.z * mix(135.0, 20.0, smoothstep(0.50, 0.92, ey)) + clamp(ey, 0.0, 1.0) * 22.0 - 11.0 + (b.r - 0.5) * 22.0 + qd) * smoothstep(0.55, 0.76, n.y + (r.g - 0.25) * 0.4);
	qor *= 1.0 - 0.75 * yl * fasl.z;
	c = mix(c, mix(vec3(0.60, 0.66, 0.76), vec3(0.76, 0.78, 0.81), smoothstep(0.35, 0.6, b.g * 0.6 + e.g * 0.4)) * (0.94 + 0.12 * e.b), qor);
	// suv
	float sv = smoothstep(0.44, 0.54, m.r + (b.r - 0.5) * 0.05), qirg = smoothstep(0.12, 0.45, m.r) * (1.0 - qor);
	if (qirg > 0.01) { // qirg'oq: mayda tosh va nam loy, suvga yaqini to'q
		float mt = dot(textureGrad(yer_r, vec3(w.zx * 0.52, 2.0), X1.yx * 0.52, X2.yx * 0.52).rgb, vec3(1.0));
		vec3 sh1 = vec3(0.150, 0.132, 0.108) * clamp(pow(mt * 1.35, 1.7), 0.30, 1.9);
		c = mix(c, mix(sh1, c, 0.25), smoothstep(0.16, 0.30, m.r + (b.b - 0.5) * 0.16) * 0.9);
		c *= 1.0 - 0.48 * smoothstep(0.30, 0.44, m.r + (b.r - 0.5) * 0.08);
	}
	vec2 tq = vec2(0.0);
	if (sv > 0.0) tq = (textureGrad(sh, w.xz * 0.31 + TIME * vec2(-0.05, 0.043), x1 * 0.31, x2 * 0.31).gb - 0.5) * 0.35 * (1.0 - uz) + (textureGrad(sh, w.xz * 0.09 + TIME * vec2(0.021, 0.013), x1 * 0.09, x2 * 0.09).gb - textureGrad(sh, w.xz * 0.07 - TIME * vec2(0.017, 0.02), x1 * 0.07, x2 * 0.07).gb) * (1.0 - 0.75 * olis);
	float chuq = smoothstep(0.62, 1.0, m.r); // qirg'oqda och, ichkarida to'q
	c = mix(c, mix(mix(c * vec3(0.55, 0.62, 0.50), vec3(0.060, 0.088, 0.062), 0.55 + 0.45 * smoothstep(0.48, 0.62, m.r)), vec3(0.012, 0.055, 0.080), chuq), sv); // sayozida tubi ko'rinadi
	float chet = m.r + (b.r - 0.5) * 0.05 + 0.008 * sin(TIME * 0.8 + a.r * 24.0); // suv cheti: ingichka ko'pik chizig'i
	float kopik = smoothstep(0.455, 0.470, chet) * smoothstep(0.490, 0.475, chet) * smoothstep(0.35, 0.65, e.b + tq.x) * (1.0 - olis);
	c = mix(c, vec3(0.42, 0.44, 0.41), kopik * 0.30);
	c = mix(c, vec3(0.03, 0.05, 0.045), ariq * 0.75);
	ALBEDO = c * mix(bulut(w.xz), 1.0, sv * 0.6);
	ROUGHNESS = mix(mix(0.95, 0.6, qor * 0.5), 0.07, max(sv, ariq * 0.9));
	SPECULAR = mix(0.2, mix(0.22, 0.55, smoothstep(0.50, 0.66, m.r)), sv); // sayozda osmon emas, tubi ko'rinadi
	vec2 mk = uz > 0.99 ? vec2(0.0) : (textureGrad(yer_n, vec3(w.xz * 0.38, 0.0), x1 * 0.38, x2 * 0.38).rg * 2.0 - 1.0) * vec2(1.0, -1.0) * (1.0 - uz) * 0.8;
	if (tk > 0.01 && uz < 0.99) mk = mix(mk, (textureGrad(yer_n, vec3(w.xz * 0.30, 1.0), x1 * 0.30, x2 * 0.30).rg * 2.0 - 1.0) * vec2(1.0, -1.0) * (1.0 - uz) * 1.1, tk * (1.0 - yl) * (1.0 - sv));
	if (ty > 0.01) mk = mix(mk, (textureGrad(yer_n, vec3(w.zx * 0.46, 1.0), x1.yx * 0.46, x2.yx * 0.46).gr * 2.0 - 1.0) * vec2(-1.0, 1.0) * 1.2, ty * (1.0 - sv));
	vec2 mo = (textureGrad(yer_n, vec3(w.zx * 0.045, 0.0), x1.yx * 0.045, x2.yx * 0.045).rg * 2.0 - 1.0) * vec2(-1.0, 1.0) * uz * (1.0 - olis * 0.7) * 0.55; // o'rta masofada ham yer g'adir-budur
	if (yq0 > 0.0) mk += (textureGrad(yer_n, vec3(w.zx * 1.17, 0.0), x1.yx * 1.17, x2.yx * 1.17).rg * 2.0 - 1.0) * vec2(-1.0, 1.0) * yq0 * 0.7;
	mk += mo.yx;
	mk = mk * (1.0 - ariq) + eyo * ek;
	float qy = smoothstep(0.90, 0.74, ny) * (1.0 - qor);
	mk = mix(mk, abs(n.x) > abs(n.z) ? vec2(0.0, qoya_n.x) : vec2(qoya_n.x, 0.0), qy);
	n = normalize(mix(n + vec3(mk.x, qoya_n.y * qy * 0.8, mk.y), vec3(tq.x * 0.24, 1.0, tq.y * 0.24), sv));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
#endif
