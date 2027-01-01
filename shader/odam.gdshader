shader_type spatial;
render_mode cull_disabled;
// Odam va ot: 28 suyakkacha, harakatlar teksturadan (asbob/odam/). INSTANCE_CUSTOM: x qadam fazasi 0..1, y tezlik, z zarba turi (0, 1, 2) + fazasi, w yiqilish 0..1
// Burilish -1..1 (+ chapga): otda z ning o'zi, chavandozda zarba yo'q paytda z = burilish / 2 - 1
// COLOR: r harakat raqami + 1 (0 yo'q), g uning fazasi, b jamoa + 4 qurol ko'rinmaydi + 8 otda + harakat kuchi (kasr qismi), a har kimga xos son
#ifdef YENGIL
uniform sampler2D rasm : source_color, filter_linear_mipmap;
#else
uniform sampler2D rasm : source_color, filter_linear_mipmap_anisotropic;
#endif
uniform sampler2D qiya : hint_normal, filter_linear_mipmap;
uniform sampler2D orm : filter_linear_mipmap; // r: odamda jamoa rangi niqobi, otda yung; g g'adir-budir, b metall
uniform sampler2D suyak : filter_linear, repeat_disable; // qator: suyak x 2 (burilish, joy); ustun: harakat x 33 faza
uniform vec3 asos[32]; // suyaklarning tinch holatdagi bo'g'imi
uniform int klip[28]; // umumiy harakat raqami -> shu modeldagi ustun
uniform vec2 olch = vec2(627.0, 56.0);
uniform float ot = 0.0;
uniform float fuqaro = 0.0;
uniform float temur = 0.0;
uniform float olka = 0.0; // 0 Turon, 1 dasht, 2 janub, 3 Xitoy: kiyim bo'yoqlari
uniform float namlik = 0.0;
uniform float yuzlar = 0.0; // 1: har kimning yuz tuzilishi, soqoli va soch rangi o'ziga xos (kod/jangchilar.gd)
uniform vec3 plash[56]; // Temurning plashi: 7 x 8 nuqta, kod/mato.gd fizikasidan
uniform float mato_bor = 0.0; // 1: plash shakli fizikadan
uniform float tin_ = -1.0; // turgandagi nafas fazasi (Temurda kod/mato.gd bilan bir xil)
uniform sampler2D mim : filter_nearest, repeat_disable; // mimika: 28 kanal x nuqtaning siljishi, keyin normal o'zgarishi (asbob/odam/mimika.py, rig.py)
uniform sampler2D latta : filter_nearest, repeat_disable; // yiqilganlarning suyaklari (kod/latta.gd): ustun - o'rin, qator - suyak x 2
uniform float bosh_k = 0.0; // 1: model/odam/zirh.res ning o'zi (dubulg'a)
uniform float dubulga = 0.0; // toj nuqtalarida bosh suyagi ikki marta yozilgan: dubulg'a kiyilganda yashiriladi (asbob/temur_bl/oyin2.py)
uniform float kozy = 1.6; // ko'z balandligi
uniform ivec2 mn = ivec2(0); // mimikali nuqtalar soni, shulardan normali o'zgaradiganlari
uniform int mc = 28; // kanallar soni: uniform bo'lgani uchun drayver tsiklni yoyib yubormaydi (aks holda shader o'nlab soniya yig'iladi)
uniform vec2 mk[28]; // kanal o'lchovi: siljish, normal
uniform vec4 mv[28]; // kanalning to'rtta suhbatdagi yuzdagi kuchi (kod/yuz.gd)
uniform vec4 mx = vec4(-1.0); // shu to'rt odamning o'z soni (xos)
uniform vec3 mb[4]; // boshini burishi, radian: tepaga, yon (+ chapga), qiyshaytirish
uniform sampler2D yuz_r : source_color, filter_linear_mipmap_anisotropic; // Temurning yuzi (UV.x 1 dan katta): rang, alfa - ajin balandligi
uniform sampler2D yuz_n : filter_linear_mipmap_anisotropic; // normal x, y; b g'adir-budirlik
varying float ajin; // terining shu joyi yig'ilgan: ajinlar chuqurlashadi
varying float xos;
varying vec3 joy;
varying flat vec3 tus;
varying flat float jam;
varying flat float otli; // otda: saf rangi o'zgarmaydi
varying flat float qinda; // tig' ustidagi charm qin
varying float orqa; // otning old va orqaga qaragan terisi: yon rasm bu yerda cho'zilib ketadi
float ts(float k) { return fract(xos * k); }
float oz(int c, float tin, vec4 k) { // hech kim boshqarmayotgan yuz: ko'z qisadi, ko'zini yuritadi, nafas oladi, jangda zo'riqadi
	float f = fract(TIME * (0.17 + 0.09 * ts(5.3)) + xos * 7.0), zor = k.w > 0.0 ? 1.0 - smoothstep(0.7, 1.0, k.w) : k.z > 0.0 ? smoothstep(0.0, 0.2, fract(k.z)) * smoothstep(1.0, 0.7, fract(k.z)) : 0.0;
	if (c < 2) return max(smoothstep(0.0, 0.012, f) * smoothstep(0.045, 0.02, f), k.w > 0.6 ? smoothstep(0.6, 0.9, k.w) : 0.0);
	if (c == 22 || c == 23) {
		float t = TIME * 0.45 + xos * (c == 22 ? 31.0 : 57.0);
		return (fract(sin(floor(t) * 12.9898) * 43758.5453) - 0.5) * (c == 22 ? 0.5 : 0.2) * step(k.z, 0.0);
	}
	return c == 24 ? 0.5 + 0.5 * sin(tin * 6.2832) : c == 3 || c == 4 || c == 7 ? 0.8 * zor : c == 17 ? 0.7 * zor : c == 11 ? 0.35 * zor : 0.0;
}
void ol(int b, int c, float f, float w, inout vec4 q, inout vec3 t) {
	vec2 u = vec2((float(klip[c] * 33) + 0.5 + f * 32.0) / olch.x, (float(b * 2) + 0.5) / olch.y);
	vec4 a = textureLod(suyak, u, 0.0);
	q += dot(a, q) < 0.0 ? -a * w : a * w;
	t += textureLod(suyak, u + vec2(0.0, 1.0 / olch.y), 0.0).xyz * w;
}
vec3 bur(vec4 q, vec3 v) { return v + 2.0 * cross(q.xyz, cross(q.xyz, v) + q.w * v); }
vec3 ayn(vec3 v, float a) { // tik o'q atrofida, + chapga
	float c = cos(a), s = sin(a);
	return vec3(v.x * c + v.z * s, v.y, v.z * c - v.x * s);
}
vec4 egri(float u) { // Catmull-Rom vaznlari
	float a = u * u, b = a * u;
	return vec4(-0.5 * b + a - 0.5 * u, 1.5 * b - 2.5 * a + 1.0, -1.5 * b + 2.0 * a + 0.5 * u, 0.5 * b - 0.5 * a);
}
vec3 plash0(vec2 k) { // plashning tinch shakli: k = (yon -1..1, pastga 0..1). kod/mato.gd tinch() bilan bir xil
	float zc = 0.09 + 0.168 * pow(max(k.y, 1e-4), 0.62);
	return vec3(k.x * (0.25 + 0.075 * smoothstep(0.0, 0.3, k.y) + 0.045 * smoothstep(0.5, 1.0, k.y)), 1.42 - 1.27 * k.y, zc - (zc - 0.015 - 0.125 * k.y) * pow(abs(k.x) + 1e-4, 2.2));
}
vec3 plash1(vec2 k) { // hisoblangan nuqtalar orasidagi silliq mato
	vec2 p = clamp(vec2(k.x * 3.0 + 3.0, k.y * 7.0), vec2(0.0), vec2(6.0, 7.0));
	ivec2 i = min(ivec2(p), ivec2(5, 6));
	vec4 a = egri(p.x - float(i.x)), b = egri(p.y - float(i.y));
	vec3 r = vec3(0.0);
	for (int y = 0; y < 4; y++) for (int x = 0; x < 4; x++) r += a[x] * b[y] * plash[clamp(i.y + y - 1, 0, 7) * 7 + clamp(i.x + x - 1, 0, 6)];
	return r;
}
mat3 ram(vec3 a, vec3 b) { // yon va past yo'nalishdan mato sirtining sanog'i
	vec3 n = normalize(cross(b, a));
	a = normalize(a);
	return mat3(a, cross(n, a), n);
}
void vertex() {
	xos = COLOR.a;
	joy = VERTEX;
	orqa = ot * smoothstep(0.55, 0.85, abs(NORMAL.z)) * smoothstep(0.35, 0.6, VERTEX.y) * step(-0.4, VERTEX.z);
	vec4 k = INSTANCE_CUSTOM;
	int bl = int(COLOR.b);
	float kuch = min(fract(COLOR.b) * 1.02, 1.0);
	otli = float((bl & 8) >> 3);
	bool otda = (bl & 8) != 0, yashir = (bl & 4) != 0;
	jam = float(bl & 3);
	float tin = tin_ >= 0.0 ? tin_ : fract(TIME * (0.13 + 0.05 * ts(3.7)) + xos * 13.0), y = k.y, og = ot > 0.5 ? k.z : k.z < 0.0 ? k.z * 2.0 + 2.0 : 0.0; // og: burilish
	int a, b, h = -1;
	float m, fa = k.x, fb = k.x, hf = 0.0, hw = 0.0;
	if (ot > 0.5 || otda) { // qadam -> yo'rtish -> chopish
		int o = otda ? 8 : 0;
		if (y < 0.38) { a = o; b = o + 1; fa = tin; m = smoothstep(0.0, 0.05, y) * min(0.71 + 1.86 * y, 1.0); }
		else if (y < 0.8) { a = o + 1; b = o + 2; m = smoothstep(0.38, 0.47, y); }
		else if (y < 1.3) { a = o + 2; b = o + 3; m = smoothstep(1.0, 1.1, y); }
		else { a = o + 3; b = otda ? 21 : 8; m = smoothstep(1.3, 1.9, y); } // yeldirish
	} else if (y < 0.4) { a = 0; b = 1; fa = tin; m = smoothstep(0.0, 0.16, y) * min(0.8 + 0.9 * y, 1.0); }
	else { a = 1; b = 2; m = smoothstep(0.45, 0.70, y); }
	bool ustki = false; // faqat gavda va qo'llar: oyoqlar yurishda davom etadi
	if (COLOR.r > 0.5) {
		h = int(COLOR.r + 0.5) - 1;
		hf = COLOR.g;
		hw = kuch;
		ustki = ot < 0.5 && ((h >= 5 && h <= 7) || h == 12 || h == 17 || h == 19);
	}
	if (k.z > 0.0 && ot < 0.5) {
		int tur = int(k.z);
		h = otda ? (tur == 0 ? 12 : 21 + tur) : (tur == 1) == (ts(37.0) < 0.5) ? 6 : 5;
		hf = fract(k.z);
		hw = smoothstep(0.0, 0.12, hf) * smoothstep(1.0, 0.85, hf);
		ustki = true;
	}
	bool lat = k.w > 1.5 && ot < 0.5; // gavdasi fizikadan
	if (k.w > 0.0 && !lat) {
		h = ot > 0.5 ? 5 : otda ? 15 : 4;
		hf = min(k.w, 1.0);
		hw = smoothstep(0.0, 0.10, k.w);
		ustki = false;
	}
	if (lat) hw = 0.0;
	float past = ustki ? hw * (otda ? 0.0 : 1.0 - smoothstep(0.02, 0.12, y)) : hw;
	vec3 sur = vec3(0.0); // gavda harakati oyoqlar bilan birga yurgan tosga ulanadi
	if (ustki && past < hw) {
		vec4 q0 = vec4(0.0, 0.0, 0.0, 1e-4), q1 = q0;
		vec3 t0 = vec3(0.0), t1 = t0;
		ol(1, a, fa, 1.0 - m, q0, t0);
		ol(1, b, fb, m, q0, t0);
		ol(1, h, hf, 1.0, q1, t1);
		sur = t0 - t1;
	}
	qinda = 0.0;
	ivec4 ib = ivec4(CUSTOM0 * 255.0 + 0.5);
	vec3 vj = VERTEX, nj = NORMAL;
	vec4 bq = vec4(0.0, 0.0, 0.0, 1.0);
	int sl = -1;
	for (int i = 0; i < 4; i++) if (abs(mx[i] - xos) < 6e-4) sl = i;
	ajin = 0.0;
	if (sl >= 0) {
		vec3 c = cos(mb[sl] * 0.5), s = sin(mb[sl] * 0.5);
		bq = normalize(vec4(c.x * s.y * c.z + s.x * c.y * s.z, s.x * c.y * c.z - c.x * s.y * s.z, c.x * c.y * s.z - s.x * s.y * c.z, c.x * c.y * c.z + s.x * s.y * s.z));
	}
	if (ib.x > 127) {
		ib.x -= 128;
#ifdef YENGIL
		if (sl >= 0) // o'zicha turganlar yuzini qimirlatmaydi: har nuqtada 28 kanal yuk
#endif
		for (int c = 0; c < mc; c++) {
			float w = sl >= 0 ? mv[c][sl] : oz(c, tin, k);
			if (abs(w) < 0.004) continue;
			int j = c * mn.x + VERTEX_ID;
			vj += (texelFetch(mim, ivec2(j & 1023, j >> 10), 0).xyz * 255.0 - 128.0) / 127.0 * mk[c].x * w;
			if (VERTEX_ID < mn.y) {
				j = 28 * mn.x + c * mn.y + VERTEX_ID;
				nj += (texelFetch(mim, ivec2(j & 1023, j >> 10), 0).xyz * 255.0 - 128.0) / 127.0 * mk[c].y * w;
			}
			float pe = smoothstep(0.044, 0.052, VERTEX.y - kozy), yo = smoothstep(0.036, 0.046, abs(VERTEX.x)); // peshona, ko'z burchagi; qolgani qosh orasi
			ajin += c == 5 || c == 6 ? w * pe : c == 4 ? w * (1.0 - pe) * (1.0 - yo) : c == 3 || c == 8 || c == 9 ? 0.6 * w * yo * (1.0 - pe) : 0.0;
		}
	}
	if (temur > 0.5 && ot < 0.5 && ib.x == 2) { // toj va dubulg'a boshga o'tiradi: yonlari va ensasi torroq, orqasi pastroq
		float w = bosh_k > 0.5 ? smoothstep(1.50, 1.62, VERTEX.y) * 0.75 : float(ib.y == 2);
		vj.x *= 1.0 - 0.10 * w;
		vj.z -= w * 0.15 * max(0.0, VERTEX.z + 0.147);
		vj.y -= w * (0.009 + 0.11 * max(0.0, VERTEX.z + 0.05));
	}
	if (ot > 0.5 && ib.x == 3) { // dum: uchi ildizidan kechikadi, chopganda yoy bo'lib hilpiraydi
		float l = clamp((1.43 - VERTEX.y) / 1.23, 0.0, 1.0), te = smoothstep(0.5, 1.9, y), tq = TIME * (1.6 + 5.0 * te) + xos * 9.0;
		float g1 = l * (0.25 * te + (0.05 + 0.13 * te) * sin(tq * 1.7 - l * 3.5)), g2 = l * ((0.10 + 0.10 * te) * sin(tq - l * 2.6) - 0.5 * og);
		vec3 o1 = vec3(0.0, 1.43, 0.86);
		vj -= o1;
		vj = vec3(vj.x, vj.y * cos(g1) - vj.z * sin(g1), vj.z * cos(g1) + vj.y * sin(g1));
		vj = vec3(vj.x * cos(g2) - vj.y * sin(g2), vj.y * cos(g2) + vj.x * sin(g2), vj.z) + o1;
	}
	if (dubulga > 0.5 && ib.x == 2 && ib.y == 2) vj = asos[2];
	if (yuzlar > 0.5 && (ib.x == 2 || ib.x == 1) && abs(VERTEX.x) < 0.12) { // bosh: kengligi, jag'i, burni, qoshi, soqoli
		float yk = VERTEX.y - kozy, old = smoothstep(-0.02, -0.09, VERTEX.z), past = smoothstep(-0.015, -0.085, yk) * smoothstep(-0.30, -0.16, yk), w = float(ib.x == 2);
		vj.x *= 1.0 + w * ((ts(3.1) - 0.5) * 0.18 * smoothstep(0.09, 0.03, yk) + (ts(5.7) - 0.5) * 0.34 * past);
		vj.z -= w * (ts(7.9) - 0.35) * 0.024 * smoothstep(0.021, 0.006, abs(VERTEX.x)) * smoothstep(-0.062, -0.040, yk) * smoothstep(0.012, -0.012, yk) * smoothstep(-0.10, -0.12, VERTEX.z); // burun
		vj.y -= w * old * (ts(13.7) - 0.45) * 0.055 * smoothstep(-0.075, -0.15, yk); // iyak va soqol uzunligi
		vj.z -= w * old * (ts(19.3) - 0.5) * 0.012 * smoothstep(0.045, 0.022, yk) * smoothstep(0.004, 0.018, yk); // qosh usti
	}
	vec3 p = vec3(0.0), n = vec3(0.0), tg = vec3(0.0), mp = vec3(0.0);
	mat3 mr = mat3(1.0);
	bool mato = mato_bor > 0.0 && ot < 0.5 && (ib.x == 17 || ib.x == 18 || ib.y == 17 || ib.y == 18 || ib.z == 17 || ib.z == 18);
	if (mato) { // qalinligi va hoshiyasi saqlanadi: tinch shakldan farqi yangi shaklga ko'chadi
		vec2 u = vec2(0.0, clamp((1.42 - VERTEX.y) / 1.27, 0.0, 1.0));
		u.x = clamp(VERTEX.x / plash0(vec2(1.0, u.y)).x, -1.0, 1.0);
		vec2 dx = vec2(0.08, 0.0), dy = vec2(0.0, 0.05);
		mat3 r0 = ram(plash0(u + dx) - plash0(u - dx), plash0(u + dy) - plash0(max(u - dy, vec2(-2.0, 0.0))));
		mr = ram(plash1(min(u + dx, vec2(1.0))) - plash1(max(u - dx, vec2(-1.0))), plash1(min(u + dy, vec2(1.0))) - plash1(max(u - dy, vec2(-1.0, 0.0)))) * transpose(r0);
		mp = plash1(u) + mr * (VERTEX - plash0(u));
	}
	for (int i = 0; i < 5; i++) {
		float w = i < 4 ? CUSTOM1[i] : 0.0;
		if (w < 0.004 && (i < 4 || !otda || ot > 0.5)) continue;
		int s = i < 4 ? ib[i] : 28, s0 = s; // 28: ostidagi otning tanasi
		if (temur > 0.5 && ot < 0.5 && yashir && s == 15) s = 27; // qilich qinda: tos bilan yuradi
		bool ust = (s >= 1 && s <= 8) || (s >= 15 && s <= 18);
		float g = ust ? hw : past;
		vec4 q = vec4(0.0, 0.0, 0.0, 1e-4);
		vec3 t = vec3(0.0);
		if (lat) {
			ivec2 u = ivec2(int(k.w - 1.5), s * 2);
			q = texelFetch(latta, u, 0);
			t = texelFetch(latta, u + ivec2(0, 1), 0).xyz;
		} else if (g < 0.99) {
			if (m < 0.99) ol(s, a, fa, (1.0 - m) * (1.0 - g), q, t);
			if (m > 0.01) ol(s, b, fb, m * (1.0 - g), q, t);
			if (m >= 0.99) t /= m; // tashlab ketilgan kichik ulush o'rni
			else if (m <= 0.01) t /= 1.0 - m;
		}
		if (g > 0.01) {
			vec3 th = vec3(0.0);
			ol(s, h, hf, g, q, th);
			t += th + (ust && ustki ? sur * (g - past) : vec3(0.0));
			if (g >= 0.99) t /= g;
		} else if (g > 0.0 && !lat) t /= 1.0 - g;
		q = normalize(q);
		if (i == 4) { // kiyim va plash ot tanasiga (ellips) kirmaydi, ustida yotadi; ichki qavat ichkarida qoladi
			vec3 l = bur(vec4(-q.xyz, q.w), p - t) + asos[28];
			float ch = clamp(l.z > 0.62 ? (l.z - 0.62) / 0.42 : (-0.2 - l.z) / 0.5, 0.0, 1.0);
			vec2 e = vec2(0.36, 0.575 + 0.13 * exp(-pow((l.z - 0.42) / 0.12, 2.0))) * sqrt(1.0 - ch * ch) + 1e-3, u = (l.xy - vec2(0.0, 1.02)) / e;
			float r = max(length(u), 1e-3), y1 = mix(max(r, 1.0 + 0.07 * r), r, smoothstep(0.9, 1.0, ch));
			l.xy = vec2(0.0, 1.02) + u / r * y1 * e;
			p = bur(q, l - asos[28]) + t;
			break;
		}
		if (og != 0.0) { // burilishda ot bo'ynini, chavandoz gavda va boshini ichkariga buradi
			if (ot > 0.5) {
				if (s >= 1 && s <= 4) {
					float g1 = s < 3 ? og * 0.40 : og * -0.30;
					vec3 o1 = vec3(0.0, 0.0, asos[s < 3 ? 1 : 3].z);
					t = s == 2 || s == 4 ? ayn(t - o1, g1) + o1 : t;
					g1 *= s == 2 ? 1.6 : 1.0;
					q = vec4(q.xyz * cos(g1 * 0.5) + vec3(0.0, sin(g1 * 0.5), 0.0) * q.w + cross(vec3(0.0, sin(g1 * 0.5), 0.0), q.xyz), q.w * cos(g1 * 0.5) - q.y * sin(g1 * 0.5));
				}
			} else if (ust) {
				float g1 = og * 0.18;
				t = ayn(t - vec3(0.0, 0.0, 0.18), g1) + vec3(0.0, 0.0, 0.18);
				g1 *= s == 2 ? 2.6 : 1.0;
				q = vec4(q.xyz * cos(g1 * 0.5) + vec3(0.0, sin(g1 * 0.5), 0.0) * q.w + cross(vec3(0.0, sin(g1 * 0.5), 0.0), q.xyz), q.w * cos(g1 * 0.5) - q.y * sin(g1 * 0.5));
			}
		}
		vec3 v = vj - asos[s], nv = nj;
		if (s == 2) {
			v = bur(bq, v);
			nv = bur(bq, nv);
		}
		if (s != s0 && length(v) > 0.13) {
			v += NORMAL * 0.009;
			qinda = 1.0;
		}
		if (ot < 0.5) {
			if (yashir && (s == 15 || s == 16)) v *= 0.0;
			if (!lat && (s == 17 || s == 18)) { // plash shabadada
				float d = smoothstep(0.0, 0.9, 1.45 - VERTEX.y), e = (0.45 + 0.55 * sin(TIME * 0.9 + xos * 9.0)) * (0.5 + min(y, 1.4)) * d;
				v += vec3(sin(TIME * 2.6 + VERTEX.y * 4.0 + xos * 20.0) * 0.045, 0.0, 0.03 + sin(TIME * 3.7 + VERTEX.x * 9.0 + VERTEX.y * 5.0) * 0.045) * e;
				float tz = smoothstep(0.7, 1.7, y); // tezlikda to'lqin yelkadan etakka yuguradi, mato yig'iladi
				v.z += tz * d * (0.10 * sin(TIME * 11.0 + VERTEX.y * 7.5 + VERTEX.x * 3.0 + xos * 20.0) + 0.045 * sin(TIME * 17.0 + VERTEX.y * 12.0 - VERTEX.x * 8.0));
				v.x *= 1.0 - 0.30 * tz * d + 0.10 * tz * d * sin(TIME * 7.0 + VERTEX.y * 5.0);
			}
		} 
		float mw = mato && (s == 17 || s == 18) ? mato_bor : 0.0;
		p += w * mix(bur(q, v) + t, mp, mw);
		n += w * mix(bur(q, nv), mr * NORMAL, mw);
		tg += w * bur(q, TANGENT);
	}
	if (ot < 0.5 && !otda && !lat) p.y = max(p.y, 0.02); // yotganda va o'tirganda kiyim yerga botmaydi
	VERTEX = p;
	NORMAL = normalize(n);
	TANGENT = normalize(tg);
	COLOR = vec4(1.0);
	if (ot > 0.5) { // to'riq, saman, jiyron, qora, bo'z
		float z = ts(71.3);
		tus = temur > 0.5 || z < 0.38 ? vec3(-1.0) : z < 0.58 ? vec3(0.42, 0.20, 0.085) : z < 0.74 ? vec3(0.075, 0.055, 0.045) : z < 0.88 ? vec3(0.50, 0.36, 0.19) : vec3(0.52, 0.51, 0.49);
	} else tus = jam < 0.5 ? vec3(0.58, 0.97, 1.94) : jam < 1.5 ? vec3(2.3, 0.47, 0.37) : vec3(0.54, 1.3, 0.72); // yorqinligi 1: mato o'z soyasi va naqshini saqlaydi
}
void fragment() {
	vec3 c, o, nm;
	bool yz = UV.x > 1.0;
	if (yz) {
		vec2 u = vec2(UV.x - 1.0, UV.y);
		vec4 a = texture(yuz_r, u);
		c = a.rgb;
		a.a = max(a.a * 2.0 - 1.0, 0.0);
		nm = texture(yuz_n, u).rgb;
		o = vec3(0.0, nm.b, 0.0);
		if (ajin > 0.02) { // yig'ilgan teri: ajin chuqurlashadi
			vec2 g = vec2(texture(yuz_r, u + vec2(0.0008, 0.0)).a, texture(yuz_r, u + vec2(0.0, 0.0008)).a) * 2.0 - 1.0 - a.a;
			nm.xy += vec2(g.x, -g.y) * 1.2 * ajin;
			c *= 1.0 - 0.35 * a.a * ajin;
		}
		nm.z = 1.0;
	} else {
		c = texture(rasm, UV).rgb;
		o = texture(orm, UV).rgb;
		nm = texture(qiya, UV).rgb;
	}
	float l = dot(c, vec3(0.3, 0.55, 0.15)), teri = yz ? smoothstep(0.02, 0.08, c.r) : 0.0;
	if (ot > 0.5) {
		if (UV.x > 0.594 && UV.y > 0.406) c *= 0.62; // yol va dum: qorasi kulrang ko'rinmasin
		if (o.r > 0.7) c = mix(c, min(textureLod(rasm, UV, 5.0).rgb, vec3(0.12, 0.048, 0.022)), orqa);
		if (tus.x >= 0.0) c = mix(c, tus * clamp(0.25 + l * 7.0, 0.3, 2.2), o.r * 0.92 * smoothstep(0.30, 0.16, l));
	} else if (temur < 0.5) {
		float mt = step(UV.x, 0.625); // kiyim bo'lagi; o'ngda yuz, soch va qo'l
		teri = (1.0 - mt) * step(0.127, UV.y);
		if (fuqaro > 0.5) {
			float kt = max(c.r, max(c.g, c.b)), b = fract(ts(17.3) + olka * 0.17) * 6.0, tilla = smoothstep(0.50, 0.62, c.g / (c.r + 0.001)) * step(c.b, c.g * 0.8) * step(c.g, c.r);
			vec3 y = b < 1.0 ? vec3(0.55, 0.95, 1.95) : b < 2.0 ? vec3(2.25, 0.50, 0.36) : b < 3.0 ? vec3(1.55, 0.83, 0.50) : b < 4.0 ? vec3(1.50, 0.92, 0.28) : b < 5.0 ? vec3(0.75, 1.22, 0.70) : c / (l + 0.001); // o'sha davr bo'yoqlari: nil, ro'yan, yong'oq, isparak, zangori yoki o'z rangi
			c = mix(c, y * l * (0.80 + 0.45 * ts(29.1)), mt * (1.0 - tilla) * smoothstep(0.25, 0.50, (kt - min(c.r, min(c.g, c.b))) / (kt + 0.001)) * 0.85); // oq salla, ro'mol va zar naqsh o'zicha qoladi
		} else c = mix(c, tus * l, o.r * mt * 0.85);
		if (yuzlar > 0.5) {
			float oq = smoothstep(0.45, 0.80, ts(23.9)), so = (1.0 - mt) * step(0.004, UV.y) * smoothstep(0.24, 0.34, o.g) * smoothstep(0.075, 0.022, l); // ko'z silliq: u oqarmaydi
			c = mix(c, vec3(0.44, 0.42, 0.39) * (0.55 + 9.0 * l), so * oq);
			c *= mix(vec3(1.0), mix(vec3(0.74, 0.70, 0.68), vec3(1.16, 1.13, 1.10), ts(31.7)), (1.0 - mt) * (1.0 - so)); // bug'doyrang va oqish teri
		}
		c *= 0.86 + 0.24 * ts(11.3);
	}
	if (qinda > 0.5) {
		c = vec3(0.045, 0.02, 0.012);
		o = vec3(0.0, 0.55, 0.0);
	}
	float loy = smoothstep(0.55, 0.05, joy.y + sin(joy.z * 31.0) * 0.05 + sin(joy.x * 47.0) * 0.04) * (0.22 + 0.6 * namlik);
	c = mix(c, vec3(0.06, 0.043, 0.03), loy);
	ALBEDO = c * (1.0 - 0.25 * namlik);
	ROUGHNESS = mix(clamp(o.g, yz ? 0.14 : 0.22, 1.0), o.g * 0.6 + 0.08, namlik * (1.0 - loy * 0.5));
	METALLIC = o.b * (1.0 - loy) * 0.85;
	SPECULAR = 0.4;
	BACKLIGHT = vec3(0.07, 0.025, 0.014) * teri; // yorug'lik teridan o'tadi
	NORMAL_MAP = nm;
	NORMAL_MAP_DEPTH = 1.0;
	if (!FRONT_FACING) NORMAL = -NORMAL;
	EMISSION = c * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0) * mix(0.22, 0.06, teri);
}
