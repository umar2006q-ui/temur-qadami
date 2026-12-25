// Tuplar kamera atrofidagi maydonda aylanib turadi: har doim zich, lekin soni o'zgarmaydi. TIG: yaqindagi alohida barglar
#include "yer_rang.gdshaderinc"
uniform sampler2D rasm : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D bal : filter_linear, repeat_disable; // r balandlik, g botqoq
uniform vec3 kam;
#ifdef DUNYO
uniform sampler2D rang_d : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2DArray olam_d : filter_linear_mipmap, repeat_disable;
#include "dala.gdshaderinc"
#endif
#include "bulut.gdshaderinc"
#include "shamol.gdshaderinc"
uniform sampler2D iz : filter_nearest, repeat_enable; // bosilgan o't: rg yo'nalish, b bosilgan payti, a kuchi (kod/yer.gd iz_bos)
uniform float iz_v = 0.0; // hozirgi payt, 32 soniyalik doira
uniform vec2 iz_m = vec2(1e6);
uniform vec4 fasl = vec4(0.0); // bahor, kuz, qish, tun
varying float gul; // 0 barg, 1.. gul rangi
uniform float maydon = 70.0;
uniform float yarim = 140.0;
uniform vec2 markaz = vec2(0.0); // balandlik xaritasi markazi (ochiq dunyoda Temur bilan yuradi)
varying vec3 yr; // yer rangi
varying vec3 uch;
varying float bh;
void vertex() {
	vec2 o = MODEL_MATRIX[3].xz;
	vec2 p = mod(o - kam.xz + maydon * 0.5, maydon) - maydon * 0.5 + kam.xz;
	vec4 y = textureLod(bal, (p - markaz + yarim) / (2.0 * yarim), 0.0);
	float u = distance(p, kam.xz) / (maydon * 0.5);
	float ich = step(max(abs(p.x - markaz.x), abs(p.y - markaz.y)), yarim - 4.0) * smoothstep(0.45, 0.2, y.g) * smoothstep(1.0, 0.72, u);
	// Ko'rinmaydigan tup (kadrdan 3 m dan ko'proq tashqarida, doira chetida, yalang joyda) shu yerda to'xtaydi: qolgan hisob faqat ko'rinadiganiga
	vec4 kj = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(p.x, y.r, p.y, 1.0));
	vec2 kc = 3.0 * vec2(length(vec2(PROJECTION_MATRIX[0][0], PROJECTION_MATRIX[2][3])), length(vec2(PROJECTION_MATRIX[1][1], PROJECTION_MATRIX[2][3])));
	float bor = kj.w < -3.0 || abs(kj.x) - kc.x > kj.w || abs(kj.y) - kc.y > kj.w ? 0.0 : ich;
	float yassi = smoothstep(6.0, 13.0, distance(p, CAMERA_POSITION_WORLD.xz)); // yaqinida haqiqiy barglar bor: yassi tup tepadan yulduzga o'xshaydi
	vec3 d1 = vec3(0.0); // yirik dog', p * 0.043
	float n = 0.0;
	if (bor > 0.0) {
		d1 = textureLod(sh, p * 0.043, 0.0).rgb;
		n = clamp((d1.g + textureLod(sh, vec2(p.x * 0.0193 - p.y * 0.0151, p.x * 0.0151 + p.y * 0.0193), 0.0).g - 1.0) * 0.75 + 0.5, 0.0, 1.0); // dog(p, 0.0).g
#ifndef TIG
		if (n <= 0.25 || yassi <= 0.0) bor = 0.0;
#endif
	}
	gul = 0.0;
	yr = uch = vec3(0.0);
	bh = 0.0;
	if (bor > 0.0) {
	float lola = 0.0;
#ifdef DUNYO
	vec2 dp = p * 0.2 + vec2(2496.0, 1878.0), du = dp / vec2(6400.0, 2732.0);
	float dq = step(3200.0, dp.x);
	vec3 C = textureLod(rang_d, du, 0.0).rgb;
	float kk = textureLod(olam_d, vec3((dp.x - dq * 3200.0 + 8.0) / 3216.0, du.y, dq + 2.0), 0.0).b;
	vec4 dlq;
	float ya;
	vec3 dl = dala_ol(p, 1, 0.0, vec2(0.0), vec2(0.0), dlq, ya);
	int et = dl.g > 0.35 ? int(dl.b * 0.5) : -1;
	float kb = bahor_kk(kk, C, fasl.x, p);
	lola = fasl.x * smoothstep(0.05, 0.3, kb - kk); // o'rmonda emas, dashtda
	kk = max(kb, ya * 0.85);
	C = mix(C, vec3(0.20, 0.215, 0.105), max(ya * 0.7, smoothstep(0.30, 0.85, kk) * 0.6));
#else
	float kk = 0.55;
#endif
	// joyiga qarab: yirik dog'larda baland va zich, past, siyrak yoki yalang
	vec3 dg = textureLod(sh, p.yx * 0.0052 + 0.31, 0.0).rgb;
	float serob = clamp(kk * 0.75 + (dg.r - 0.5) * 2.0 + (n - 0.5) * 0.5 + 0.12, 0.0, 1.0);
	float boy = mix(0.42, 1.0, serob) * mix(0.8, 1.45, smoothstep(0.56, 0.74, dg.g) * serob) * (0.75 + 0.5 * fract(o.x * 5.13 + o.y * 1.7));
	float zich = smoothstep(-0.12, 0.12, serob + 0.40 - fract(o.x * 2.71 + o.y * 9.13)); // siyrak joyda tuplarning bir qismigina
#ifdef DUNYO
	zich *= 1.0 - smoothstep(0.15, 0.4, dl.r); // ko'chada o't yo'q
	if (et >= 0) { // ekin: bir tekis va zich, qator oralig'i ochiq
		zich = et == 2 || et == 7 ? 0.0 : 1.0;
		boy = (et == 0 ? 1.55 : et == 1 ? 0.95 : et == 3 ? 1.15 : et == 4 ? 0.42 : et == 6 ? 1.05 : boy * 0.8) * (0.85 + 0.3 * fract(o.x * 5.13 + o.y * 1.7));
		if (et == 0) boy *= 1.0 - 0.75 * max(fasl.y, fasl.z);
		if (et == 3) zich = smoothstep(-0.1, 0.35, cos((fract(dl.b * 0.5) > 0.25 ? dlq.x : dlq.y) * TAU / 1.25 + (d1.r - 0.5) * 1.6));
	}
#endif
#ifdef TIG
	bor = ich * (0.35 + 0.65 * smoothstep(0.2, 0.6, n)) * zich; // ko'paytirish tartibi muhim: yaxlitlash o'zgarsa ingichka barg bir piksel siljiydi
	boy *= 1.0 + 0.35 * kk;
	bor *= 1.0 + 0.55 * kk; // ko'kalamzorda tuplar quyuqroq
	gul = step(0.80 - 0.45 * lola, fract(o.y * 5.37)) * smoothstep(0.50, 0.62, dg.b + serob * 0.12) * (1.0 + 2.99 * fract(dg.r * 9.0 + o.x * 0.7)) * step(fasl.y + fasl.z * 2.0, 0.4 + 0.6 * fasl.x);
	if (gul > 0.5 && gul < 2.0 && fasl.x < 0.3) gul += 1.0; // lola faqat bahorda
	if (UV.x < 1.5) gul = 0.0; // gul modeli alohida (asbob/ot.py): uv.x 2 poya, 3 gulbarg
	else if (gul < 0.5) bor = 0.0;
	else {
		boy = clamp(boy, 0.6, 1.1);
		if (UV.x < 2.5) gul = 0.0;
	}
#else
	bor = ich * smoothstep(0.25, 0.5, n) * zich * yassi;
#endif
	if (bor > 0.0) {
#ifdef DUNYO
	float ar = textureLod(sh, p * 0.008, 0.0).r, qq = clamp(1.0 - kk * 1.15 + (ar - 0.5) * 0.9, 0.0, 1.0);
	yr = mix(textureLod(maysa, p * 0.071, 5.0).rgb, textureLod(quruq, p * 0.057, 5.0).rgb, qq) * tus;
	yr = mix(yr, C * (0.24 + dot(yr, vec3(0.3, 0.55, 0.15)) * 2.5) * mix(vec3(0.98, 0.97, 0.9), vec3(0.70, 0.78, 0.52), kk), 0.62) * (0.72 + 0.56 * d1.r);
	yr = mix(yr, yr * vec3(0.94, 1.05, 0.86), fasl.x * smoothstep(0.1, 0.5, kk));
	yr = tabiiy(mix(yr, yr * vec3(1.12, 0.95, 0.72), fasl.y * smoothstep(0.1, 0.5, kk)));
	if (et >= 0) {
		yr = mix(yr, ekin(et, fasl) * 1.35, 0.85); // yer shaderidagi yorug'lik bilan teng
		qq = et == 0 || et == 4 ? 1.0 - fasl.x : 0.0;
	}
#else
	float qq = quruq_ulush(textureLod(sh, p * 0.008, 0.0).r, n);
	yr = yer_ortacha(p);
#endif
#ifdef TIG
	bh = UV.y;
	float xil = fract(UV.x * 7.3 + o.x * 3.7);
	uch = (0.62 + 1.05 * COLOR.rgb) * mix(yr * vec3(1.24, 1.32, 0.95), mix(vec3(0.42, 0.36, 0.17), vec3(0.52, 0.45, 0.27), xil) * (0.35 + tus.g), clamp(qq * 0.75 + (xil - 0.5) * 0.7 + fasl.y * 0.35 - fasl.x * 0.25, 0.0, 1.0));
#else
	float q = step(1.0 - qq * 0.8, fract(o.x * 7.31 + o.y * 3.17)); // qurigan tuplar
	UV.x = (UV.x * 0.98 + 0.01 + (q > 0.5 ? 3.0 : floor(fract(o.x * 3.7) * 3.0))) / 4.0;
	bh = 1.0 - UV.y;
	uch = vec3(0.9 + 0.35 * n) * (q > 0.5 ? 0.85 : 1.0);
#endif
#ifdef DUNYO
	if (et >= 0 && et != 5) {
		vec3 ec = ekin(et, fasl);
		uch = mix(uch, ec * (1.65 + 0.7 * fract(o.x * 3.1)), 0.8);
		gul = 0.0;
	}
	yr /= 1.0 + 1.9 * max(0.0, dot(yr, vec3(0.33)) - 0.19);
#endif
#ifdef DUNYO
	float xr = mix(1.0, 0.66, max(qq, smoothstep(0.09, 0.21, dot(yr, vec3(0.3, 0.55, 0.15)))));
	if (et >= 0) xr = min(xr, 0.74);
	yr *= xr;
	uch *= xr;
#endif
	float bs = bulut(p);
	yr *= bs;
	uch *= bs;
	float qorli = 0.0;
#ifdef DUNYO
	qorli = fasl.z * smoothstep(0.92, 0.5, du.y);
#endif
	VERTEX *= bor;
	VERTEX.y *= boy * (1.0 - 0.45 * qorli);
	float es = esish(p), xos = fract(o.x * 1.93 + o.y * 4.41) * TAU;
	uch *= 0.92 + 0.30 * es * bh; // esish o'tganda o't yaltirab to'lqinlanadi
	uch = mix(uch, vec3(0.70, 0.74, 0.80), qorli * 0.65 * bh);
	vec2 ol = (SHY * (es * 0.42 + 0.05 * sin(TIME * 1.7 + xos)) + vec2(sin(TIME * 5.3 + xos), cos(TIME * 4.7 + xos)) * 0.05 * es) * bh * bh;
	// tuyoq va oyoq bosgan joy: yotib qoladi, keyin asta turadi
	vec4 b = textureLod(iz, p / 64.0, 0.0);
	float bos = 0.0;
	if (b.a > 0.0 && max(abs(p.x - iz_m.x), abs(p.y - iz_m.y)) < 30.0) bos = b.a * (1.0 - smoothstep(2.0, 15.0, fract(iz_v - b.b + 1.0) * 32.0));
	ol = mix(ol, (b.rg * 2.0 - 1.0) * 0.55 * bh, bos);
	VERTEX.y *= 1.0 - 0.80 * bos;
	mat3 mt = transpose(mat3(MODEL_MATRIX));
	float ko = dot(MODEL_MATRIX[0].xyz, MODEL_MATRIX[0].xyz), uzun = VERTEX.y;
	VERTEX += mt * vec3(ol.x, 0.0, ol.y) * bor * boy / sqrt(ko);
	VERTEX.y -= dot(ol, ol) * uzun * 0.5; // egilgan barg cho'zilmaydi
	VERTEX += mt * vec3(p.x - o.x, y.r - 0.03, p.y - o.y) / ko;
	NORMAL = normalize(vec3(NORMAL.x * 0.45, 1.0, NORMAL.z * 0.45));
	}
	}
	if (bor <= 0.0) VERTEX = vec3(0.0);
}
void fragment() {
#ifdef TIG
	vec3 c = mix(yr * vec3(0.30, 0.33, 0.28), uch, smoothstep(-0.05, 0.75, bh)); // ildizi soyada: o't quyuq ko'rinadi
	c = mix(vec3(dot(c, vec3(0.3, 0.55, 0.15))), c, 0.74) * mix(vec3(1.0), vec3(1.16, 1.05, 0.80), smoothstep(0.55, 1.0, bh)); // zaytunrang, uchi quruqroq
	if (gul > 0.5) c = (gul < 2.0 ? vec3(0.46, 0.035, 0.022) : gul < 3.0 ? vec3(0.50, 0.36, 0.05) : vec3(0.40, 0.35, 0.50)) * (7.0 * bh - 5.7); // lola, momaqaymoq, binafsha
#else
	vec4 t = texture(rasm, UV);
	vec2 mq = fwidth(UV) * vec2(2048.0, 512.0);
	ALPHA = t.a * (1.0 + 0.25 * max(0.0, log2(max(mq.x, mq.y)))); // uzoqda ingichka barg yo'qolib ketmaydi
	ALPHA_SCISSOR_THRESHOLD = 0.35;
	float l = dot(t.rgb, vec3(0.35, 0.5, 0.15));
	vec3 c = mix(t.rgb * tus * 1.5, yr * (0.55 + l * 2.6), 0.75) * uch; // uzoqda qora dog' bo'lmasin
	c = mix(yr * 0.75, c, smoothstep(0.05, 0.6, bh)); // ildizi yer rangida
#endif
	ALBEDO = c;
	ROUGHNESS = 0.85; SPECULAR = 0.12;
	if (!FRONT_FACING) NORMAL = -NORMAL;
	NORMAL = normalize(mix(NORMAL, (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz, 0.62));
	BACKLIGHT = c * vec3(0.95, 0.85, 0.45) * bh; // quyoshga qaraganda barg yorishadi
}
