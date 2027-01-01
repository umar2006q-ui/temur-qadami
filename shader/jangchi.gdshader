shader_type spatial;
render_mode cull_disabled;
// INSTANCE_CUSTOM: x qadam fazasi, y tezlik 0..1, z zarba 0..1, w yiqilish 0..1 (manfiy: egasiz ot). COLOR.a: har askarga xos son
uniform sampler2D rasm : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D qiya : hint_normal, filter_linear_mipmap;
uniform sampler2D orm : filter_linear_mipmap; // r jamoa rangi niqobi, g g'adir-budir, b metall
uniform vec3 jamoa : source_color = vec3(0.1, 0.2, 0.6);
uniform sampler2D yurish : filter_linear, repeat_enable; // ot yurishi: 32 faza x (3 yurish x (4 oyoq + tana)), kod/jangchilar.gd
uniform float namlik = 0.0;
uniform float kamonchi = 0.0;
uniform float temur = 0.0;
uniform float piyoda = 0.0;
uniform float fuqaro = 0.0; // qurolsiz odam: chopon, salla yoki do'ppi
uniform float kim = 0.0; // qurolsiz odam: 0 erkak, 1 ayol, 2 bola, 3 ketmonli dehqon, 4 qizcha
uniform float olka = 0.0; // qurolsiz odamlar o'lkasi: 0 Turon, 1 dasht, 1.2 o'rmonli shimol, 2 janub, 3 Xitoy
uniform float sovutli = 0.6; // askarlarning qanchasi sovut kiygan
uniform vec3 hayvon = vec3(0.0); // tuya, qo'y, echki: son balandligi, oyoqlar yarim oralig'i, rang farqi
uniform vec4 dum = vec4(0.0); // hayvon dumi va bo'yni: kod/jangchilar.gd DUM
uniform vec2 engash = vec2(0.0); // Temurning oti: x burilishda ichkariga yotishi, y to'xtaganda orqasiga o'tirishi, tezlanganda old tomoni ko'tarilishi; tuyoqlar joyida qoladi
uniform vec2 sakra = vec2(0.0); // Temurning oti yoki o'zi sakraganda: x havodaligi 0..1, y ko'tarilish 1 .. tushish -1
uniform float yeydi = 0.0; // ot boshini egib o't yeydi
uniform float tinch = 0.0; // 1: Temur tinch yuribdi, qilich va qalqoni qo'lida emas
uniform float mato_bor = 0.0; // 1: plash shakli kod/mato.gd hisobidan
uniform vec3 plash[56];
varying vec3 joy;
varying float xos;
varying flat vec3 tus; // yung, soch, chopon yoki teri tusi
varying flat vec3 tus2; // ot oyog'i va tumshug'i, choponning yo'li
varying flat float tur; // 0 oddiy, 1 ot terisi, 2 soch va yol, 3 chopon, 4 salla, 5 yuz terisi, 6 jun, 7 ro'mol, 8 qo'l terisi
float ts(float k) { return fract(xos * k); }
vec3 mato(float k) { // o'simlik bo'yoqlari: nil, ro'yan, oxra, zaytun, jigar, oq, kul, feruza
	int i = int(k * 8.0);
	return i == 0 ? vec3(0.05, 0.09, 0.24) : i == 1 ? vec3(0.34, 0.06, 0.045) : i == 2 ? vec3(0.42, 0.24, 0.07) : i == 3 ? vec3(0.13, 0.17, 0.07) : i == 4 ? vec3(0.17, 0.09, 0.05) : i == 5 ? vec3(0.55, 0.5, 0.4) : i == 6 ? vec3(0.12, 0.12, 0.13) : vec3(0.05, 0.22, 0.24);
}
vec3 soch(float k) { return k < 0.62 ? vec3(0.022, 0.017, 0.014) : k < 0.8 ? vec3(0.075, 0.04, 0.022) : k < 0.9 ? vec3(0.17, 0.06, 0.022) : vec3(0.36, 0.34, 0.32); }
void ayl(inout vec3 v, inout vec3 n, inout vec3 t, float y, float z, float a) {
	float c = cos(a), s = sin(a);
	v.yz = vec2((v.y - y) * c - (v.z - z) * s + y, (v.y - y) * s + (v.z - z) * c + z);
	n.yz = vec2(n.y * c - n.z * s, n.y * s + n.z * c);
	t.yz = vec2(t.y * c - t.z * s, t.y * s + t.z * c);
}
float yel_p() { return 0.5 + 0.35 * sin(TIME * 0.9) + 0.15 * sin(TIME * 2.3 + 1.0); } // shabada kuchi
vec4 qadam_ol(float f, int q, vec3 yv) {
	vec4 r = vec4(0.0);
	for (int i = 0; i < 3; i++) if (yv[i] > 0.0) r += yv[i] * texture(yurish, vec2(f + 0.015625, (float(i * 5 + q) + 0.5) / 15.0));
	return r;
}
vec4 egri(float u) { // Catmull-Rom vaznlari
	float a = u * u, b = a * u;
	return vec4(-0.5 * b + a - 0.5 * u, 1.5 * b - 2.5 * a + 1.0, -1.5 * b + 2.0 * a + 0.5 * u, 0.5 * b - 0.5 * a);
}
vec3 plash_ol(vec2 p) { // 7 x 8 nuqta orasidagi silliq mato
	p = clamp(p, vec2(0.0), vec2(6.0, 7.0));
	ivec2 i = min(ivec2(p), ivec2(5, 6));
	vec4 a = egri(p.x - float(i.x)), b = egri(p.y - float(i.y));
	vec3 r = vec3(0.0);
	for (int y = 0; y < 4; y++) for (int x = 0; x < 4; x++) r += a[x] * b[y] * plash[clamp(i.y + y - 1, 0, 7) * 7 + clamp(i.x + x - 1, 0, 6)];
	return r;
}
vec2 odam_oyoq(float p, float yug, float a) { // son va tizza burchagi: tovon yerga tegishidan tovon tegishigacha, yurish va yugurishning haqiqiy egri chiziqlari
	p = fract(p);
	vec2 y = vec2((p < 0.6 ? mix(0.5, -0.3, p / 0.6) : mix(-0.3, 0.5, smoothstep(0.6, 0.92, p))) * a, 0.06 + (0.2 * exp(-pow((p - 0.14) / 0.08, 2.0)) + 1.05 * exp(-pow((p - 0.73) / 0.10, 2.0))) * a);
	vec2 g = vec2(p < 0.33 ? mix(0.65, -0.5, p / 0.33) : -0.5 + 1.5 * smoothstep(0.33, 0.76, p) - 0.35 * smoothstep(0.8, 1.0, p), 0.3 + 0.35 * exp(-pow((p - 0.16) / 0.1, 2.0)) + 1.55 * exp(-pow((p - 0.60) / 0.14, 2.0)));
	return mix(y, g, yug);
}
void vertex() {
	int q = int(UV2.x + 0.5), g = q / 32;
	q -= g * 32;
	float ot = q >= 16 ? 1.0 : 0.0;
	if (q >= 16) q -= 16;
	joy = VERTEX;
	xos = COLOR.a;
	vec3 w = COLOR.rgb;
	vec4 k = INSTANCE_CUSTOM;
	float f = k.x * TAU, t = min(k.y, 1.0), kuch = pow(t, 0.75);
	// ot yurishi: qadam (to'rt zarb) -> yo'rtish (oyoqlar juft-juft) -> chopish; k.y 1 dan oshsa chopadi
	float cho = smoothstep(0.98, 1.22, k.y), yort = smoothstep(0.42, 0.62, k.y) * (1.0 - cho);
	vec3 yv = vec3((1.0 - cho - yort) * smoothstep(0.0, 0.05, k.y) * min(0.71 + 1.86 * k.y, 1.15), yort, cho); // qadam uzunligi tezlikka mos: tuyoq sirpanmaydi
	vec4 tn = piyoda > 0.5 || hayvon.x > 0.0 ? vec4(0.0) : qadam_ol(k.x, 4, yv);
	// to'plam: yuz, soqol, bosh kiyim, kiyim, qurol, jabduq har askarga o'zinikicha
	bool tashlagan = k.w > 1.5; // o'lganda quroli va qalqoni yerga tushib ketgan (kod/jism.gd)
	if (tashlagan) k.w -= 2.0;
	bool keksa = false;
	if (g > 0) {
		int yz = int(ts(53.3) * 4.0);
		bool bola = kim == 2.0 || kim == 4.0;
		keksa = yz == (kim == 1.0 ? 3 : 2);
		float b = ts(71.9), sv = step(ts(29.3), sovutli) * (1.0 - fuqaro), zr = ts(43.7);
		int bk = fuqaro > 0.5 ? (olka > 2.5 ? (b < 0.12 ? 11 : 27) : olka > 1.5 ? (b < 0.85 ? 10 : 12) : olka > 0.5 ? (b < 0.12 ? 10 : b < 0.85 ? 11 : 12) : b < 0.45 ? 10 : b < 0.62 ? 11 : 12) : b < 0.2 ? 7 : b < 0.5 ? 8 : b < 0.68 ? 9 : b < 0.84 ? 10 : 11;
		bool kor = temur > 0.5;
		if (kim > 1.5 && kim < 2.5 && olka < 2.5) bk = b < 0.75 ? 12 : 11;
		if (g <= 3 || g == 28) kor = kor || (!bola && (g == 28 ? 3 : g - 1) == yz);
		else if (g == 30) kor = bola;
		else if (g <= 6 || g == 29) kor = kor || ((g == 29 ? 3 : g - 4) == yz && ts(17.9) > 0.2 && !bola);
		else if (g <= 12) kor = kor || g == bk;
		else if (g == 13) kor = kor || sv > 0.5;
		else if (g == 14) kor = sv < 0.5;
		else if (g == 15) kor = kor || fuqaro < 0.5;
		else if (g == 16) kor = kor || (fuqaro < 0.5 && ts(83.1) < 0.76);
		else if (g == 17) kor = fuqaro < 0.5 && ts(83.1) >= 0.76;
		else if (g == 18) kor = kim < 0.5 && fuqaro > 0.5 && ts(83.1) < 0.45;
		else if (g == 19) kor = kor || (fuqaro < 0.5 || zr < 0.5);
		else if (g == 20) kor = fuqaro > 0.5 || zr > 0.55;
		else if (g == 21) kor = fuqaro < 0.5 && zr < 0.2;
		else if (g == 22) kor = kor || (fuqaro < 0.5 && zr < 0.42);
		else if (g == 26) kor = kim > 2.5 && kim < 3.5;
		else if (g == 27) kor = bk == 27;
		else kor = fuqaro > 0.5;
		if (tinch > 0.5 && (g == 15 || g == 16)) kor = false;
		if (!kor || (tashlagan && g >= 15 && g <= 18)) VERTEX = vec3(0.0, 1.0, 0.0);
	}
	COLOR.r = q == 0 ? 1.0 - 0.28 * smoothstep(1.485, 1.56, joy.y - 0.7165 * (1.0 - piyoda)) : 1.0; // bo'yin iyak soyasida
	if (q == 10 && UV2.y > 0.0 && VERTEX == joy) { // ko'z: pirpiraydi, u yoq-bu yoqqa qaraydi, o'lganda yumiladi; markazi w da (asbob/jangchi.py qovoq)
		vec3 o = vec3(sign(joy.x) * w.z * 0.1, 1.6435 + 0.7165 * (1.0 - piyoda) + w.x * 0.1, 0.22 * (1.0 - piyoda) - w.y * 0.1);
		if (UV2.y < 1.5) ayl(VERTEX, NORMAL, TANGENT, o.y, o.z, -UV2.y * 0.72 * max(step(0.01, k.w), smoothstep(0.022, 0.006, abs(fract(TIME * 0.21 + xos * 17.0) - 0.5))));
		else {
			float a = 0.28 * sin(floor(TIME * 0.55 + xos * 40.0) * 2.4 + xos * 60.0) * step(0.3, fract(xos * 77.0 + floor(TIME * 0.55 + xos * 40.0) * 0.37)), c = cos(a), s = sin(a);
			VERTEX.xz = o.xz + mat2(vec2(c, s), vec2(-s, c)) * (VERTEX.xz - o.xz);
			NORMAL.xz = mat2(vec2(c, s), vec2(-s, c)) * NORMAL.xz;
		}
	}
	if ((kim == 2.0 || kim == 4.0) && (q == 10 || q == 11 || (g >= 10 && g <= 12) || g == 24 || g == 27)) VERTEX = vec3(0.0, 1.43, 0.0) + (VERTEX - vec3(0.0, 1.43, 0.0)) * 1.22 - vec3(0.0, 0.072, 0.0); // bolaning boshi tanasiga nisbatan katta
	tur = 0.0;
	tus = vec3(1.0);
	tus2 = vec3(0.0);
	float oz = 0.8 + 0.4 * ts(61.3); // ochroq yoki to'qroq
	if (hayvon.x > 0.0) {
		tur = 6.0;
		float h = ts(37.7);
		tus = h < hayvon.z ? vec3(0.13, 0.1, 0.085) : h < hayvon.z * 2.0 ? vec3(0.55, 0.42, 0.32) : vec3(oz) * (hayvon.x < 0.45 ? vec3(0.92, 0.85, 0.74) : vec3(1.0));
		if ((hayvon.x > 0.5 && hayvon.x < 1.0) || abs(hayvon.x - 0.33) < 0.02) tus = vec3(oz); // sigir va it tusi pastda
	} else if (UV.x < 0.3333 && UV.y < 0.3333) { // ot tusi: to'riq, jiyron, qora, bo'z, saman, to'q to'riq, qula, ko'k
		tur = 1.0;
	} else if (UV.x > 0.8333 && UV.y > 0.3333 && UV.y < 0.5) tur = 2.0;
	else if (UV.x > 0.8333 && UV.y > 0.6666 && UV.y < 0.8334) tur = 3.0;
	else if (UV.x > 0.5 && UV.x < 0.5834 && UV.y > 0.5833 && UV.y < 0.6667) tur = 4.0;
	else if (UV.y > 0.6666 && UV.x < 0.3334) tur = 5.0;
	vec3 sc = temur > 0.5 ? vec3(0.13, 0.05, 0.022) : soch(keksa && ts(67.3) > 0.25 ? 0.95 : ts(67.3) * 0.93); // soch va soqol
	if (tur == 1.0 || (tur == 2.0 && ot > 0.5)) {
		float h = temur > 0.5 ? 0.99 : ts(37.7);
		vec3 a = h < 0.24 ? vec3(0.15, 0.058, 0.024) : h < 0.42 ? vec3(0.23, 0.085, 0.03) : h < 0.53 ? vec3(0.022, 0.018, 0.017) : h < 0.66 ? vec3(0.42, 0.4, 0.37) : h < 0.76 ? vec3(0.36, 0.22, 0.095) : h < 0.88 ? vec3(0.065, 0.028, 0.016) : h < 0.95 ? vec3(0.4, 0.23, 0.08) : vec3(0.11, 0.045, 0.022);
		bool toza = (h >= 0.24 && h < 0.42) || (h >= 0.88 && h < 0.95); // oyog'i ham tanasi tusida
		tus2 = toza ? a * 0.8 : h >= 0.53 && h < 0.66 ? vec3(0.1, 0.095, 0.09) : vec3(0.016, 0.013, 0.012);
		if (tur == 2.0) a = h >= 0.88 && h < 0.95 ? vec3(0.62, 0.5, 0.33) : h >= 0.53 && h < 0.66 ? vec3(0.3, 0.29, 0.27) : toza ? a * 0.7 : vec3(0.022, 0.018, 0.016);
		tus = a * oz;
	} else if (tur == 2.0) tus = sc;
	else if (tur == 3.0) {
		tus = mix(mato(ts(19.7)), jamoa * 0.55 + 0.02, (1.0 - fuqaro) * step(0.4, ts(47.1))) * oz;
		if (fuqaro > 0.5 && olka > 0.5 && ts(47.1) < 0.7) { // o'lkaning o'z matosi
			float o3 = ts(19.7);
			tus = (olka > 2.5 ? (o3 < 0.5 ? vec3(0.045, 0.075, 0.16) : o3 < 0.8 ? vec3(0.15, 0.16, 0.17) : vec3(0.3, 0.25, 0.17)) : olka > 1.5 ? (o3 < 0.6 ? vec3(0.6, 0.55, 0.45) : vec3(0.42, 0.33, 0.2)) : olka > 1.1 ? (o3 < 0.45 ? vec3(0.52, 0.47, 0.38) : o3 < 0.8 ? vec3(0.19, 0.155, 0.12) : vec3(0.3, 0.075, 0.05)) : (o3 < 0.5 ? vec3(0.3, 0.19, 0.1) : o3 < 0.8 ? vec3(0.13, 0.07, 0.04) : vec3(0.4, 0.1, 0.05))) * oz;
		}
		if (g == 24) tus = tus2 = (ts(61.7) < 0.4 ? vec3(0.62, 0.58, 0.5) : mato(ts(97.3)) * 1.15) * oz; // ro'mol
		else tus2 = kim == 1.0 || kim == 4.0 ? mix(tus, mato(ts(31.1)) * 1.2, 0.55) : ts(11.9) < 0.5 || (olka > 1.5 && fuqaro > 0.5) ? tus : mato(ts(31.1)) * 1.1;
	} else if (tur == 4.0) tus = ts(59.3) < 0.5 || fuqaro > 0.5 && ts(59.3) < 0.7 ? vec3(0.62, 0.59, 0.52) : mix(mato(ts(23.3)), jamoa * 0.8, 1.0 - fuqaro);
	if (tur == 3.0 || (tur == 4.0 && fuqaro > 0.5)) { tus = mix(vec3(dot(tus, vec3(0.35, 0.5, 0.15))), tus, 0.72); tus2 = mix(vec3(dot(tus2, vec3(0.35, 0.5, 0.15))), tus2, 0.72); }
	if (tur == 5.0) tus = temur > 0.5 ? vec3(0.94, 0.85, 0.77) : mix(vec3(0.66, 0.56, 0.48), vec3(1.12, 1.03, 0.94), ts(23.1)) * (fuqaro > 0.5 && olka > 1.5 && olka < 2.5 ? vec3(0.68, 0.6, 0.55) : vec3(1.0));
	if (tur == 5.0) tus2 = sc;
	if (tur == 5.0 && g == 14) { tur = 8.0; tus *= vec3(0.80, 1.08, 1.22); } // qo'l: soch niqobi yo'q, tusi yuznikiga yaqin
	if (g == 24) tur = 7.0;
	float qol_t = piyoda > 0.5 ? (fuqaro > 0.5 || tinch > 0.5 ? mix(0.36, 0.7, smoothstep(0.5, 0.75, k.y)) : 0.12) * smoothstep(0.0, 0.1, k.y) : (0.09 + 0.3 * fuqaro) * t; // qo'l silkinishi
	vec2 el = vec2(0.7165, 0.22) * piyoda; // piyodaning yelkasi egardagidan past
	float qoli = temur > 0.5 ? 1.0 : kim == 3.0 || (kim < 0.5 && ts(83.1) < 0.45) ? 0.0 : 1.0; // qo'lida buyum yo'q: qo'li yonida osilib turadi
	if ((fuqaro > 0.5 || tinch > 0.5) && piyoda > 0.5 && (q == 8 || (q == 7 && qoli > 0.5))) {
		ayl(VERTEX, NORMAL, TANGENT, fuqaro > 0.5 ? 1.145 : 1.155, fuqaro > 0.5 ? -0.03 : 0.01, -w.y * (kim == 2.0 && t > 0.8 ? 0.35 : 1.18));
		if (fuqaro > 0.5 && kim != 1.0 && kim != 4.0) VERTEX.x -= sign(joy.x) * 0.10 * max(0.0, 1.43 - VERTEX.y) * w.x; // qo'l gavdaga yaqin, erkin osiladi
	}
	if (fuqaro > 0.5 && piyoda > 0.5 && (q == 7 || q == 8) && (kim == 1.0 || kim == 4.0)) VERTEX.x += (q == 7 ? 0.03 : -0.03) * w.y; // qo'li etakka kirmaydi
	float yug = smoothstep(0.5, 0.75, k.y), qd = smoothstep(0.0, 0.06, k.y), kun = 0.0; // yugurish, yurayaptimi, tos balandligi
	if (piyoda > 0.5) {
		float a = clamp(0.5 + k.y * 1.56, 0.5, 1.0);
		vec2 b1 = odam_oyoq(k.x * 2.0, yug, a) * qd, b2 = odam_oyoq(k.x * 2.0 + 0.5, yug, a) * qd;
		vec2 sk = vec2(0.75 - 0.35 * sakra.y, 1.35 + 0.4 * sakra.y);
		b1 = mix(b1, sk, sakra.x);
		b2 = mix(b2, sk * vec2(-0.25, 0.8), sakra.x);
		kun = (max(0.39 * cos(b1.x) + 0.495 * cos(b1.x - b1.y), 0.39 * cos(b2.x) + 0.495 * cos(b2.x - b2.y)) - 0.885) * (1.0 - sakra.x) // tayanch oyoq yerdan uzilmaydi va botmaydi
			+ yug * qd * 0.07 * max(0.0, sin((k.x * 4.0 - 0.33) * TAU));
		if (fuqaro > 0.5 && (g == 14 || g == 25) && q == 0) { // etakni ichidagi oyoq itaradi: old barini oldinga, orqasini orqaga
			float d = max(0.0, 0.885 - joy.y), s = smoothstep(-0.12, 0.12, joy.x), old = smoothstep(0.10, -0.10, joy.z);
			vec2 zl = vec2(min(d, 0.39) * sin(b1.x) + max(d - 0.39, 0.0) * sin(b1.x - b1.y), min(d, 0.39) * sin(b2.x) + max(d - 0.39, 0.0) * sin(b2.x - b2.y));
			vec2 e = mix(min(zl, vec2(0.0)) * 0.55, max(zl, vec2(0.0)) * 0.95, old);
			VERTEX.z -= mix(e.x, e.y, s);
			VERTEX.y += 0.12 * abs(mix(e.x, e.y, s)) * smoothstep(0.2, 0.6, d);
		}
		if (q == 1 || q == 2) {
			vec2 bb = q == 1 ? b1 : b2;
			ayl(VERTEX, NORMAL, TANGENT, 0.495, 0.02, -w.y * bb.y);
			ayl(VERTEX, NORMAL, TANGENT, 0.885, 0.02, w.x * bb.x);
		}
	}
	if (piyoda > 0.5 && (q == 1 || q == 2)) {
	} else if (hayvon.x > 0.0) { // to'rt oyoqli hayvon qadami
		if (dum.y > 0.0 && joy.z > dum.x && (q == 0 || (q <= 4 && joy.y > hayvon.x * 0.8 && joy.z > dum.x + 0.05))) { // dum: osilib turadi, pashsha haydaydi, itniki likillaydi
			float d = smoothstep(0.0, 0.16, joy.z - dum.x), it = step(hayvon.x, 0.35);
			q = 0;
			ayl(VERTEX, NORMAL, TANGENT, dum.y, dum.x, d * (dum.z * (1.0 - 0.6 * t) - 0.25 * t * (1.0 - it)));
			VERTEX.x += d * length(joy.yz - dum.yx) * mix(0.35 * sin(TIME * 2.6 + xos * 50.0) * smoothstep(-0.1, 0.6, sin(TIME * 0.5 + xos * 80.0)) + 0.12 * sin(f) * t, 0.4 * sin(TIME * 13.0 + xos * 50.0) * (0.35 + 0.65 * smoothstep(-0.3, 0.4, sin(TIME * 0.4 + xos * 30.0))), it);
		} else if (q >= 1 && q <= 4) { // yurganda oyoqlar birin-ketin, yo'rtganda qiyalama juft, chopganda orqa ikkisi keyin old ikkisi; tuya yonboshlab yuradi
			float yo = smoothstep(0.3, 0.45, k.y), ch = smoothstep(0.65, 0.85, k.y), tz = smoothstep(0.3, 0.9, k.y);
			float ofs = q == 3 ? 0.0 : q == 4 ? mix(0.5, 0.12, ch) : q == 1 ? mix(mix(0.25, 0.5, yo), 0.38, ch) : mix(mix(0.75, 1.0, yo), 0.5, ch);
			if (hayvon.x > 1.0) ofs = (q == 2 || q == 4 ? 0.5 : 0.0) + (q <= 2 ? 0.1 : 0.0);
			if (hayvon.x < 0.2) ofs = q == 1 ? 0.0 : 0.5;
			float p = fract(k.x - ofs), du = mix(0.64, 0.36, tz), A = mix(0.36, 0.62, tz) * smoothstep(0.0, 0.05, k.y), s = max(0.0, (p - du) / (1.0 - du)), zz = q <= 2 ? -hayvon.y : hayvon.y;
			w *= 1.0 - smoothstep(0.3, 0.5, abs(joy.z - zz) / hayvon.x) * step(0.2, hayvon.x); // qorin va yelin oyoq bilan tortilmaydi
			ayl(VERTEX, NORMAL, TANGENT, hayvon.x * 0.5, zz, w.y * sin(PI * s) * mix(0.6, 1.45, tz) * smoothstep(0.0, 0.05, k.y) * (q <= 2 ? -1.0 : 1.0));
			float T = tan(A), a = atan(p < du ? mix(T, -T, p / du) : mix(-T, T, smoothstep(0.0, 1.0, s)));
			if (p < du) VERTEX.y = hayvon.x + (VERTEX.y - hayvon.x) * mix(1.0, 1.0 / cos(a), w.x); // tayangan tuyoq yerdan uzilmaydi va sirpanmaydi
			ayl(VERTEX, NORMAL, TANGENT, hayvon.x, zz, w.x * a);
		} else if (q == 5) ayl(VERTEX, NORMAL, TANGENT, hayvon.x * 1.2, -hayvon.y, w.x * (sin(f * 2.0) * 0.06 * t + (hayvon.x < 0.2 ? -0.68 * smoothstep(0.55, 0.9, sin(TIME * 5.0 + xos * 40.0) * step(0.0, sin(TIME * 0.7 + xos * 90.0))) : sin(TIME * 0.6 + xos * 40.0) * 0.08 * (1.0 - abs(k.z))) * (1.0 - t) - (hayvon.x < 0.2 ? 0.0 : k.z * (k.z > 0.0 ? dum.w + 0.05 * sin(TIME * 4.5 + xos * 60.0) : 0.35)))); // o'tlaydi, cho'qilaydi
	} else if (q >= 1 && q <= 4) {
		vec4 b = qadam_ol(k.x, q - 1, yv); // bo'g'im burchaklari: tuyoqdan yuqoriga qarab
		if (sakra.x > 0.0) { // sakrash: ko'tarilganda old oyoqlar yig'iladi, orqasi itaradi; tushishda old oyoqlar cho'ziladi
			float yu = smoothstep(-0.5, 0.35, sakra.y), chp = q == 1 || q == 3 ? 0.12 : -0.05;
			b = mix(b, q <= 2 ? mix(vec4(0.75, -0.25, 0.0, 0.0), vec4(1.05, -1.75, -0.6, 0.0), yu) + vec4(chp, chp, 0.0, 0.0) : mix(vec4(0.35, -0.75, 0.95, -0.4), vec4(-0.75, 0.25, 0.1, -0.5), yu) + vec4(chp, 0.0, 0.0, 0.0), sakra.x);
		}
		if (q <= 2) {
			ayl(VERTEX, NORMAL, TANGENT, 0.155, -0.24, w.z * b.z);
			ayl(VERTEX, NORMAL, TANGENT, 0.475, -0.245, w.y * b.y);
			ayl(VERTEX, NORMAL, TANGENT, 1.0, -0.24, w.x * b.x);
		} else {
			ayl(VERTEX, NORMAL, TANGENT, 0.16, 1.08, UV2.y * b.w);
			ayl(VERTEX, NORMAL, TANGENT, 0.57, 1.07, w.z * b.z);
			ayl(VERTEX, NORMAL, TANGENT, 0.88, 0.80, w.y * b.y);
			ayl(VERTEX, NORMAL, TANGENT, 1.2, 0.83, w.x * b.x);
		}
	} else if (q == 5) {
		ayl(VERTEX, NORMAL, TANGENT, 1.2, -0.42, w.x * (0.2 * cho - 0.3 * sakra.x * sakra.y - yeydi * (1.32 + 0.05 * sin(TIME * 5.0)) + tn.z + sin(TIME * 0.7 + xos * 40.0) * 0.06 * (1.0 - t)));
	} else if (q == 6) {
		ayl(VERTEX, NORMAL, TANGENT, 1.38, 1.04, -w.x * (0.75 * t + 0.12 * sin(f * 2.0) * t));
		VERTEX.x += sin(TIME * 2.5 + VERTEX.y * 3.0 + xos * 30.0) * 0.06 * w.x;
	} else if (q == 10 || q == 11) { // yuz suyagi: jag', burun, iyak, qosh, yonoq har kimda boshqacha
		vec3 m = vec3(0.0, 2.36 - el.x, 0.215 - el.y), d = VERTEX - m;
		float a = ts(13.7) - 0.5, b = ts(41.3) - 0.5, c = ts(89.9) - 0.4, e = ts(77.7) - 0.5, old = smoothstep(0.02, -0.07, d.z), p = 1.0 - temur;
		if (q == 10 && temur < 0.5) { // bosh suyagi dubulg'a ichida qoladi
			vec3 bm = vec3(0.0, 0.05, 0.07);
			d = bm + (d - bm) * (1.0 - (kamonchi > 0.5 ? 0.33 : 0.19) * smoothstep(-0.03, 0.05, max(d.z, d.y - 0.03)) * smoothstep(-0.1, -0.03, d.y));
		}
		if (q == 11) d.y -= UV2.y * UV2.y * (temur > 0.5 ? 0.05 : ts(17.9) * ts(17.9) * 0.085 - 0.012); // soqol uzunligi
		d.x *= 1.0 + p * (a * 0.09 + b * 0.2 * smoothstep(-0.01, -0.08, d.y));
		d.x += sign(d.x) * p * c * 0.009 * exp(-pow((d.y + 0.02) / 0.022, 2.0)) * old;
		d.z -= p * old * (c * 0.018 * exp(-pow(d.x / 0.017, 2.0) - pow((d.y + 0.006) / 0.024, 2.0)) + e * 0.018 * exp(-pow((d.y + 0.088) / 0.026, 2.0)) + a * 0.012 * exp(-pow((d.y - 0.046) / 0.013, 2.0)));
		if (kim == 1.0 || kim == 2.0 || kim == 4.0) { // ayol va bola: ingichka jag', kichik burun, silliq qosh suyagi
			d.x *= 1.0 - 0.17 * smoothstep(-0.015, -0.085, d.y);
			d.z += old * (0.013 * exp(-pow(d.x / 0.016, 2.0) - pow((d.y + 0.008) / 0.026, 2.0)) + 0.008 * exp(-pow((d.y - 0.040) / 0.014, 2.0)) + 0.010 * exp(-pow((d.y + 0.090) / 0.024, 2.0)));
		}
		d.y += p * e * 0.022 * smoothstep(0.0, -0.09, d.y);
		if (q == 10) COLOR.r = (1.0 - 0.45 * smoothstep(0.045, 0.078, d.y)) * (1.0 - 0.4 * smoothstep(-0.085, -0.115, d.y)); // bosh kiyim va iyak ostidagi soya
		VERTEX = m + d;
	} else if (q == 7 && kamonchi < 0.5) {
		if (piyoda > 0.5 && (tinch > 0.5 || (fuqaro > 0.5 && qoli > 0.5))) ayl(VERTEX, NORMAL, TANGENT, 1.88 - el.x, 0.23 - el.y, w.y * 1.1 * yug * qd);
		float a = k.z < 0.4 ? smoothstep(0.0, 0.4, k.z) * 1.5 : mix(1.5, -0.95, smoothstep(0.4, 0.62, k.z)) * (1.0 - smoothstep(0.7, 1.0, k.z));
		ayl(VERTEX, NORMAL, TANGENT, 1.88 - el.x, 0.23 - el.y, w.y * (a > 0.0 ? 0.3 : 0.9) * a);
		if (fuqaro > 0.5) a = -0.75 * piyoda * qoli * -0.1; // tayoqsiz qo'l pastga tushadi
		ayl(VERTEX, NORMAL, TANGENT, 2.13 - el.x, 0.25 - el.y, w.x * (a + qol_t * (piyoda > 0.5 ? cos(f * 2.0) : sin(f))));
	} else if (q == 8 && (fuqaro > 0.5 || tinch > 0.5) && piyoda > 0.5) {
		ayl(VERTEX, NORMAL, TANGENT, 1.88 - el.x, 0.23 - el.y, w.y * 1.1 * yug * qd);
		ayl(VERTEX, NORMAL, TANGENT, 2.13 - el.x, 0.25 - el.y, w.x * -qol_t * cos(f * 2.0));
	}
	else if (q == 7 || (q == 8 && kamonchi > 0.5)) {
		float a = smoothstep(0.0, 0.25, k.z) * (1.0 - smoothstep(0.75, 1.0, k.z));
		if (q == 7) ayl(VERTEX, NORMAL, TANGENT, 1.88 - el.x, 0.23 - el.y, w.y * a * -0.7 * step(k.z, 0.6));
		ayl(VERTEX, NORMAL, TANGENT, 2.13 - el.x, 0.25 - el.y, w.x * a * 1.1);
	} else if (q == 9 && mato_bor > 0.5) {
		vec2 m = (UV * 6.0 - vec2(2.0, 3.0)) * vec2(6.0, 7.0); // atlasdagi o'rni -> mato nuqtalari
		VERTEX = plash_ol(m);
		vec3 ds = plash_ol(m + vec2(0.3, 0.0)) - plash_ol(m - vec2(0.3, 0.0)), dt = plash_ol(m + vec2(0.0, 0.3)) - plash_ol(m - vec2(0.0, 0.3));
		NORMAL = normalize(cross(dt, ds) + vec3(0.0, 0.0, 1e-5));
		TANGENT = normalize(ds);
	} else if (q == 9) {
		// yelkadan osilgan mato: tezlikda ko'tariladi, to'lqin pastga yugurib kuchayadi
		float p = clamp((2.12 - el.x - VERTEX.y) / 0.8, 0.0, 1.0), kc = smoothstep(0.0, 0.25, p), tz = min(k.y, 1.4);
		float ko = (0.1 + 0.52 * tz - 0.12 * tz * tz) * mix(0.75, 1.0, yel_p()), u = TIME * (3.2 + 6.0 * tz) - p * 6.5;
		vec3 to = vec3(sin(u * 0.8 + 1.3) * 0.07, 0.0, sin(u + VERTEX.x * 5.0) * 0.075 + sin(u * 1.9 - VERTEX.x * 11.0) * 0.03) * p * (0.45 + tz) * (0.6 + 0.7 * yel_p());
		ayl(VERTEX, NORMAL, TANGENT, 2.12 - el.x, 0.2 - el.y, ko * -kc * p);
		VERTEX += to;
		VERTEX.x *= 1.0 + 0.25 * p * tz;
		NORMAL = normalize(NORMAL + vec3(cos(u * 0.8 + 1.3) * 0.25, 0.0, cos(u + joy.x * 5.0) * 0.5) * p * (0.4 + tz));
	}
	if (ot < 0.5 && temur < 0.5 && hayvon.x == 0.0 && q < 10) VERTEX.x *= 0.95 + 0.11 * ts(7.3); // ozg'in yoki to'la
	// mato: to'n etagi, ot yopig'i va kigiz shamolda hilpiraydi
	float yel = (0.35 + 0.65 * smoothstep(-0.6, 0.9, sin(TIME * 0.7 + xos * 9.0) + 0.5 * sin(TIME * 1.9))) * (0.45 + min(k.y, 1.4));
	if (hayvon.x == 0.0 && (g == 14 || g == 25 || g == 19 || g == 20 || (g == 13 && temur > 0.5))) {
		float e = clamp(((g == 14 || g == 25 || g == 13 ? 1.62 - el.x : 1.3) - joy.y) / 0.6, 0.0, 1.0);
		float u = TIME * (4.0 + 5.0 * t) - joy.z * 7.0 + joy.y * 5.0 + xos * 40.0;
		VERTEX += e * e * yel * (NORMAL * (0.035 + 0.04 * sin(u)) + vec3(0.0, 0.0, 0.07 + 0.045 * sin(u * 0.7 + joy.x * 9.0)));
	}
	if (hayvon.x == 0.0 && ot < 0.5 && temur < 0.5 && k.w == 0.0 && (q == 10 || q == 11 || (g >= 7 && g <= 12) || g == 22 || g == 24 || g == 27)) { // turganda atrofga qaraydi
		float a = (0.34 * sin(TIME * 0.37 + xos * 70.0) + 0.2 * sin(TIME * 0.83 + xos * 31.0)) * (1.0 - t) * smoothstep(2.24, 2.36, joy.y + el.x), c = cos(a), s = sin(a), z = 0.21 - el.y;
		VERTEX.xz = vec2(VERTEX.x * c + (VERTEX.z - z) * s, (VERTEX.z - z) * c - VERTEX.x * s + z);
		NORMAL.xz = vec2(NORMAL.x * c + NORMAL.z * s, NORMAL.z * c - NORMAL.x * s);
		TANGENT.xz = vec2(TANGENT.x * c + TANGENT.z * s, TANGENT.z * c - TANGENT.x * s);
	}
	if (piyoda > 0.5) {
		if (k.w == 0.0) VERTEX.x += 0.035 * sin(TIME * 0.45 + xos * 50.0) * smoothstep(0.05, 0.9, joy.y) * (1.0 - qd) * (1.0 - sakra.x); // og'irligini oyoqdan oyoqqa oladi
		if (q == 0 || q >= 7) { // gavda qadamga qarab buriladi, yugurganda oldinga engashadi
			float yu = smoothstep(0.95, 1.4, VERTEX.y), a = 0.07 * cos(f * 2.0) * qd * yu;
			VERTEX.xz += vec2(VERTEX.z, -VERTEX.x) * a;
			ayl(VERTEX, NORMAL, TANGENT, 0.92, 0.02, -(0.02 + 0.13 * yug) * qd * smoothstep(0.85, 1.1, VERTEX.y));
		}
		VERTEX.y += kun;
	} else if (hayvon.x > 0.0) {
		float ch = smoothstep(0.65, 0.85, k.y);
		float gv = q >= 1 && q <= 4 ? 1.0 - w.x : 1.0; // gavda silkinadi, tuyoq yerda qoladi
		VERTEX.y += gv * hayvon.x * (ch * 0.10 * sin(f + 0.8) - 0.03 * t * (1.0 - ch) * cos(f * 2.0));
		VERTEX.x *= 1.0 + 0.018 * gv * sin(TIME * (1.5 + xos) + xos * 60.0) * (1.0 + t); // nafas
		VERTEX.x += gv * hayvon.x * 0.03 * sin(f) * t * (1.0 - ch);
		ayl(VERTEX, NORMAL, TANGENT, hayvon.x, 0.0, gv * ch * 0.10 * sin(f - 0.6));
	} else { // tana qadamga qarab ko'tariladi va engashadi; chavandoz beli bilan yumshatadi
		float ch = ot < 0.5 ? smoothstep(1.35, 1.75, joy.y) : 0.0;
		VERTEX.y += tn.x * (1.0 - 0.35 * ch);
		vec2 qy = vec2(MODEL_MATRIX[0].y, MODEL_MATRIX[2].y) / MODEL_MATRIX[1].y; // qiyalik: gavda yerga qaraganda tikroq turadi, chavandoz deyarli tik
		float ct = ot > 0.5 ? 0.0 : smoothstep(1.35, 1.9, VERTEX.y), yb = smoothstep(0.3, 1.2, VERTEX.y);
		VERTEX.y -= qy.x * VERTEX.x * mix(0.55 * yb, 0.9, ct) + qy.y * (VERTEX.z - 0.2) * mix(0.3 * yb, 0.9, ct);
		ayl(VERTEX, NORMAL, TANGENT, 1.0, 0.2, tn.y * (1.0 - 0.6 * ch) + ch * 0.13 * cho + sakra.x * sakra.y * (0.3 - 0.45 * ch));
	}
	if (temur > 0.5 && piyoda < 0.5) {
		float yu = smoothstep(0.25, 1.1, joy.y);
		VERTEX.x -= engash.x * joy.y;
		VERTEX.y -= engash.y * (VERTEX.z + 0.2) * yu;
	}
	// egasiz ot: chavandoz yig'ib qo'yiladi
	if (k.w < 0.0 && ot < 0.5) VERTEX = vec3(0.0, 1.0, 0.0);
	if (k.w > 0.0) {
		float a = k.w * k.w * 1.5, c = cos(a), s = sin(a);
		mat2 m = mat2(vec2(c, s), vec2(-s, c));
		VERTEX.xy = m * VERTEX.xy; NORMAL.xy = m * NORMAL.xy; TANGENT.xy = m * TANGENT.xy;
		VERTEX.y += k.w * 0.22;
	}
}
void fragment() {
	vec3 c = texture(rasm, UV).rgb, o = texture(orm, UV).rgb;
	if (tur == 1.0) {
		float l = dot(c, vec3(0.35, 0.5, 0.15)) / 0.13, oq = smoothstep(0.16, 0.42, min(c.r, min(c.g, c.b))); // manbadagi oq paypoq va qashqa
		float uch = smoothstep(0.75, 0.42, joy.y + sin(joy.z * 9.0) * 0.03) + smoothstep(-1.08, -1.3, joy.z) * step(1.2, joy.y) * 0.7;
		vec3 a = mix(tus, tus2, min(uch, 1.0)) * clamp(0.35 + 0.65 * l, 0.3, 1.9);
		float qashqa = step(0.55, ts(joy.y > 1.0 ? 27.1 : 73.9)) * (1.0 - temur);
		vec3 oqi = vec3(0.6, 0.57, 0.52);
		if (ts(33.3) > 0.9) oq = max(oq, smoothstep(0.15, 0.4, sin(joy.z * 4.1 + xos * 90.0) + sin(joy.y * 5.3 + joy.x * 3.0 + 1.0) * 0.7 + sin(joy.z * 9.0 + joy.y * 7.0) * 0.3)); // ola
		c = mix(a, oqi * clamp(0.5 + 0.5 * l, 0.6, 1.1), oq * qashqa);
		o = vec3(0.0, o.g - 0.12, 0.0);
	} else if (tur == 2.0) c *= tus * 2.2;
	else if (tur == 3.0) {
		float an = atan(joy.x, joy.z), bur = sin(an * 13.0 + sin(joy.y * 5.0 + xos * 9.0) * 1.2);
		vec3 asl = mix(tus, tus2, smoothstep(0.62, 0.5, c.r));
		if (ts(61.7) < 0.38) asl = mix(asl, mix(tus2, tus.brg, 0.35) * 1.15, smoothstep(-0.25, 0.25, sin(an * 34.0)) * 0.55); // beqasam yo'llari
		c = asl * (0.4 + 0.8 * c.r) * (1.0 + bur * 0.20 * smoothstep(1.15, 0.6, joy.y)); // etak burmalari
	} else if (tur == 7.0) c = tus * (0.62 + 0.42 * c.r); // ro'mol: yupqa silliq mato
	else if (tur == 5.0) c = mix(c * tus, dot(c, vec3(0.333)) * 2.0 * tus2, o.r); // o.r: soch va qirtishlangan soqol
	else if (tur == 8.0) c = mix(c, vec3(0.40, 0.23, 0.155), smoothstep(0.10, 0.03, c.r - c.b)) * tus; // manbadagi qo'lqop bog'ichi teriga aylanadi
	else if (tur >= 4.0) c *= tus;
	if (tur == 6.0 && hayvon.x > 0.5 && hayvon.x < 1.0) { // mahalliy sigirlar: ko'pi yaxlit malla, qo'ng'ir yoki qora
		float oq = smoothstep(0.18, 0.5, min(c.r, min(c.g, c.b)));
		vec3 tn = ts(23.9) < 0.45 ? vec3(0.20, 0.085, 0.04) : ts(23.9) < 0.75 ? vec3(0.29, 0.20, 0.12) : vec3(0.045, 0.035, 0.03);
		if (ts(51.3) < 0.9) c = tn * (0.7 + 1.8 * mix(dot(c, vec3(0.333)), 0.22, oq * 0.92));
		if (ts(51.3) < 0.9) c *= mix(0.45, 1.0, smoothstep(0.05, 0.6, joy.y)) * mix(1.0, 0.35, smoothstep(-1.58, -1.70, joy.z)) * (0.82 + 0.3 * smoothstep(1.35, 0.7, joy.y)); // oyog'i va tumshug'i to'q, qorni ochroq
	} else if (tur == 6.0 && hayvon.x > 0.3 && hayvon.x < 0.35) { // cho'pon iti: och malla yoki oqish
		float l = dot(c, vec3(0.333));
		c = mix(c, (ts(23.9) < 0.5 ? vec3(0.62, 0.53, 0.40) : vec3(0.46, 0.30, 0.16)) * (0.45 + 1.7 * l), 0.8);
	}
	if (tur == 5.0) c *= COLOR.r;
	float silliq = tur == 7.0 ? 0.3 : 1.1;
	float yaqin = smoothstep(9.0, 3.0, -VERTEX.z);
	if ((tur == 6.0 || tur == 1.0) && yaqin > 0.0) { // yung tolalari
		vec2 su = fract(vec2(joy.z * 5.3 + joy.x * 3.7, joy.y * 3.1 + joy.z * 0.9));
		float ip = textureLod(rasm, (vec2(1728.0) + (su * 0.96 + 0.02) * 320.0) / 2048.0, clamp(-VERTEX.z * 0.55 - 0.3, 0.0, 4.0)).r;
		c *= mix(1.0, 0.35 + ip * 1.2, yaqin * (tur == 1.0 ? 0.25 : hayvon.x < 0.45 && hayvon.x > 0.34 ? 0.0 : 0.38));
	}
	c = mix(c, c * 0.1 + jamoa * dot(c, vec3(0.333)) * (temur > 0.5 ? 1.0 : 2.1), o.r * (1.0 - fuqaro) * (tur == 5.0 || tur == 8.0 ? 0.0 : 1.0)) * (0.88 + 0.22 * ts(11.3));
	if (temur > 0.5 && tur == 0.0) c = mix(c, c * vec3(1.5, 1.12, 0.6), smoothstep(0.3, 0.6, o.b) * 0.8);
	float loy = smoothstep(0.8, 0.1, joy.y + sin(joy.z * 31.0) * 0.06 + sin(joy.x * 47.0) * 0.05) * (0.25 + 0.6 * namlik);
	c = mix(c, vec3(0.06, 0.043, 0.03), loy);
	ALBEDO = c * (1.0 - 0.25 * namlik);
	ROUGHNESS = mix(clamp(o.g, 0.25, 1.0), o.g * 0.6 + 0.08, namlik * (1.0 - loy * 0.5));
	METALLIC = o.b * (1.0 - loy) * 0.85;
	SPECULAR = 0.4;
	BACKLIGHT = tur == 5.0 || tur == 8.0 ? vec3(0.20, 0.075, 0.045) * (tur == 8.0 ? 0.6 : 1.0 - o.r) : vec3(0.0); // yorug'lik teridan o'tadi: soya chegarasi yumshoq va iliq
	NORMAL_MAP = texture(qiya, UV).rgb;
	NORMAL_MAP_DEPTH = silliq;
	if (!FRONT_FACING) NORMAL = -NORMAL;
	float qir = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	EMISSION = c * qir * (tur == 6.0 || tur == 3.0 ? 0.55 : 0.25);
}
