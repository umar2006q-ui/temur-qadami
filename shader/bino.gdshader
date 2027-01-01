shader_type spatial;
// Shahar, qal'a va qamal qismlari: atlas + tosh donadorligi, yomg'ir izlari, tagidagi namlik va chang
#include "bulut.gdshaderinc"
#ifdef YENGIL
uniform sampler2D rasm : source_color, filter_linear_mipmap;
uniform sampler2DArray qat : source_color, filter_linear_mipmap, repeat_enable;
#else
uniform sampler2D rasm : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2DArray qat : source_color, filter_linear_mipmap_anisotropic, repeat_enable; // 24 material, UV metrda (asbob/qatlam.py, asbob/usta.py)
#endif
uniform sampler2D nor : hint_normal, filter_linear_mipmap;
uniform sampler2DArray qat_n : filter_linear_mipmap, repeat_enable; // r,g bo'rtma, b g'adirlik
uniform sampler2DArray mayda : filter_linear_mipmap, repeat_enable; // loy, g'isht, yog'och bo'rtmasi (asbob/material.py)
uniform vec4 fasl = vec4(0.0); // bahor, kuz, qish, tun
uniform bool yogoch = false; // shimol atlasi (asbob/shimol.py)
uniform vec3 rang = vec3(0.71, 0.70, 0.68);
uniform vec4 tus = vec4(1.0, 1.0, 1.0, 0.0); // o'lka devorining rangi; a: kulranglik
uniform vec3 yashir[3]; // joyiga boshqa bino qo'yilgan: kod/dunyo.gd _obida. Bulg'or va Sibir shaharlarida cherkovlar ko'rinmaydi: x, z, radius
varying vec3 w;
varying float ly;
#ifdef YENGIL
varying float blt; // bulut soyasi yirik: nuqtada hisoblansa yetadi
#endif
varying float tik;
varying float tekis;
varying float hovuz; // rangi (0,0,1): suv yuzasi (asbob/ichkari.py)
varying float fonus; // rangi (1,0,0): fonus oynasi (asbob/tabiat.py)
varying flat int qv; // nuqta alfasidagi qatlam raqami, 32: eski atlas
void vertex() {
	qv = int(COLOR.a * 32.0 + 0.5);
	if (yashir[0].z > 0.0) for (int i = 0; i < 3; i++) if (distance(VERTEX.xz, yashir[i].xy) < yashir[i].z) VERTEX = vec3(yashir[i].x, -30.0, yashir[i].y);
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	ly = VERTEX.y;
#ifdef YENGIL
	blt = bulut(w.xz);
#endif
	tik = 1.0 - abs(NORMAL.y);
	tekis = 1.0 - tik;
	fonus = qv < 32 ? 0.0 : step(0.5, COLOR.r - COLOR.b);
	hovuz = qv < 32 ? 0.0 : step(0.5, COLOR.b - COLOR.r);
	COLOR.rgb = qv < 32 ? COLOR.rgb * 2.0 : mix(COLOR.rgb, vec3(1.0), max(fonus, hovuz));
	if (VERTEX.y < (qv < 32 ? -0.2 : 0.02) && tik > 0.9 && dot(VERTEX.xz, VERTEX.xz) > 130.0) VERTEX.y -= 1.3; // qiya yerda uy va devor havoda qolmaydi
}
#ifdef YENGIL
void fragment() { // Tejamkor va O'rta: bitta shovqin, bitta material, bo'rtmasi faqat yaqinda
	float uz = -VERTEX.z;
	vec3 a = texture(bsh, vec2((w.x + w.z) * 0.7, w.y) * vec2(0.021, 0.027)).rgb, c, n = vec3(0.5, 0.5, 0.93);
	if (qv < 32) {
		vec2 g1 = dFdx(UV), g2 = dFdy(UV);
		c = texture(qat, vec3(UV, float(qv))).rgb * COLOR.rgb;
		if (uz < 30.0) n = mix(textureGrad(qat_n, vec3(UV, float(qv)), g1, g2).rgb, n, smoothstep(18.0, 30.0, uz));
		c *= mix(vec3(1.0), mix(vec3(0.80, 0.77, 0.74), vec3(1.12, 1.09, 1.03), smoothstep(0.3, 0.7, a.r)), qv < 4 || qv == 7 || qv == 9 || qv == 12 || qv == 21 || qv == 23 ? 1.0 : 0.35);
		if (qv < 4 || qv == 7 || qv == 23) c = mix(c, vec3(dot(c, vec3(0.35, 0.5, 0.15))), tus.a) * tus.rgb;
	} else {
		c = texture(rasm, UV).rgb * COLOR.rgb * rang * mix(vec3(0.80, 0.77, 0.74), vec3(1.16, 1.12, 1.04), smoothstep(0.3, 0.7, a.r));
		if (!yogoch && ivec2(floor(UV * 8.0)) == ivec2(4, 3)) c = mix(vec3(dot(c, vec3(0.35, 0.5, 0.15))), c, 0.6) * vec3(0.93, 0.84, 0.73);
	}
	c = mix(c, c * vec3(0.52, 0.47, 0.40), tik * smoothstep(2.6, 0.0, ly + (a.b - 0.5) * 3.0) * 0.6);
	c = mix(c, vec3(0.70, 0.74, 0.80), fasl.z * smoothstep(3500.0, -300.0, w.z) * smoothstep(0.55, 0.2, tik) * 0.9);
	ALBEDO = c * blt;
	EMISSION = c * vec3(0.72, 0.76, 0.84) * (1.0 - fasl.w) + vec3(3.2, 1.55, 0.45) * fonus * fasl.w;
	NORMAL_MAP = vec3(n.xy, 1.0);
	ROUGHNESS = n.b;
	SPECULAR = qv < 32 ? mix(0.7, 0.35, smoothstep(0.2, 0.5, n.b)) : 0.25;
	if (hovuz > 0.5) {
		NORMAL_MAP = vec3(0.5 + (a.rg - 0.5) * 0.10, 1.0);
		ALBEDO = vec3(0.020, 0.075, 0.070) * blt;
		EMISSION = vec3(0.0);
		ROUGHNESS = 0.06;
		SPECULAR = 0.6;
	}
}
#else
void fragment() {
	vec2 y = vec2((w.x + w.z) * 0.7, w.y); // devor bo'ylab
	vec3 a = texture(bsh, y * vec2(0.021, 0.027)).rgb, b = texture(bsh, y * vec2(0.17, 0.011)).rgb, d = texture(bsh, (tik > 0.5 ? y.yx + 0.37 : w.xz) * 0.23).rgb;
	vec3 c, n;
	float g = 0.93;
	if (qv < 32) { // yangi modellar: suratdan olingan material, soya burchaklari nuqta rangida
		c = texture(qat, vec3(UV, float(qv))).rgb * COLOR.rgb;
		n = texture(qat_n, vec3(UV, float(qv))).rgb;
		g = n.b;
		float devor = qv < 4 || qv == 7 || qv == 9 || qv == 12 || qv == 21 || qv == 23 ? 1.0 : 0.35; // devorda dog' va yomg'ir izi ko'proq
		c *= mix(vec3(1.0), mix(vec3(0.80, 0.77, 0.74), vec3(1.12, 1.09, 1.03), smoothstep(0.3, 0.7, a.r)), devor);
		if (qv < 4 || qv == 7 || qv == 23) c = mix(c, vec3(dot(c, vec3(0.35, 0.5, 0.15))), tus.a) * tus.rgb;
		c *= 1.0 - 0.30 * devor * tik * smoothstep(0.52, 0.72, b.g) * smoothstep(0.35, 0.65, a.g);
		c *= 1.0 + (d.b - 0.5) * 0.24;
	} else {
	c = texture(rasm, UV).rgb * COLOR.rgb * rang;
	ivec2 yk = ivec2(floor(UV * 8.0));
	bool mato = !yogoch && yk == ivec2(4, 3); // rasta soyaboni va gilam: rangi oftobda o'ngan, har biri boshqacha, matosi to'lqinli
	if (mato) {
		float h = fract(sin(dot(floor(w.xz * 0.16), vec2(12.99, 78.23))) * 43758.5);
		c = mix(vec3(dot(c, vec3(0.35, 0.5, 0.15))), c, 0.50 + 0.25 * h) * mix(vec3(1.0, 0.90, 0.76), vec3(0.86, 0.78, 0.70), h);
		c *= 0.80 + 0.30 * smoothstep(0.25, 0.75, texture(bsh, w.xz * vec2(0.31, 0.055)).r) + 0.10 * sin((w.x + w.z) * 5.0 + a.g * 9.0) * tekis;
		float tq = smoothstep(9.0, 2.0, -VERTEX.z);
		c *= 1.0 + tq * 0.16 * (step(0.5, fract(UV.x * 1600.0)) + step(0.5, fract(UV.y * 1600.0)) - 1.0);
	}
	c *= mix(vec3(0.80, 0.77, 0.74), vec3(1.16, 1.12, 1.04), smoothstep(0.3, 0.7, a.r)); // yirik dog'lar
	c *= 1.0 - 0.38 * tik * smoothstep(0.52, 0.72, b.g) * smoothstep(0.35, 0.65, a.g); // yomg'ir oqqan izlar
	c *= 0.80 + 0.40 * d.b; // mayda don
	// yaqindan: har materialning o'z bo'rtmasi, atlas katagiga mos
	n = texture(nor, UV).rgb;
	float yq = smoothstep(26.0, 7.0, -VERTEX.z), yq2 = smoothstep(11.0, 3.0, -VERTEX.z), loyli = 0.0;
	vec2 u = UV * 4.0, gx = dFdx(u), gy = dFdy(u);
	if (yq > 0.0) {
		ivec2 kt = ivec2(floor(u));
		int i = kt.x + kt.y * 4, q = -1;
		float k = 1.0;
		if (yogoch) { if (i < 6) { q = 2; k = 2.0; } else if (i == 7) { q = 0; k = 3.0; } }
		else if (i == 0 || i == 3 || i >= 8 && i <= 11) { q = 0; k = 3.0; }
		else if (i == 1) q = 1;
		else if (i == 5) { q = 2; k = 2.0; }
		else if (i == 15) { // xitoycha to'rt chorak: tom, g'isht, panjara, qizil devor
			ivec2 c4 = ivec2(floor(fract(u) * 2.0));
			q = c4.x + c4.y * 2 == 1 ? 1 : c4.y == 1 ? 2 : -1;
			k = 2.0;
		}
		loyli = q == 0 ? 1.0 : 0.0;
		if (q >= 0) {
			vec3 m = textureGrad(mayda, vec3(u * k, float(q)), gx * k, gy * k).rgb;
			n.xy = mix(n.xy, q == 1 ? m.xy : clamp(n.xy + (m.xy - 0.5) * (q == 0 ? 0.6 : 1.0), 0.0, 1.0), yq);
			c *= 1.0 + yq * (q == 0 ? 0.20 : 0.60) * (m.z - 0.5);
		}
	}
	if (yq > 0.0) { // oftobda qurigan loy: yoriqlar va somon izlari
		vec2 ny = tik > 0.5 ? y : w.xz;
		float g1 = texture(bsh, ny * vec2(0.9, 1.3)).g, g2 = texture(bsh, ny * vec2(0.33, 0.41) + 0.2).r;
		c *= 1.0 + yq * ((g1 - 0.5) * 0.45 - mix(0.16, 0.08, yq2) * smoothstep(0.018, 0.0, abs(g2 - 0.5)) * smoothstep(0.48, 0.62, a.b) * tik);
		if (yq2 * loyli > 0.0) { // qo'l yetar masofa: suvoqning donasi, somon tolalari va ingichka yoriqlar
			vec3 m2 = texture(mayda, vec3(ny * 0.85, 0.0)).rgb;
			float som = texture(bsh, ny * vec2(2.3, 9.0)).r, yor = texture(bsh, ny * vec2(1.05, 0.9) + 0.6).b;
			n.xy = clamp(n.xy + (m2.xy - 0.5) * 0.55 * yq2, 0.0, 1.0);
			c *= 1.0 + yq2 * ((m2.z - 0.5) * 0.45 + 0.22 * smoothstep(0.60, 0.72, som) - 0.22 * smoothstep(0.014, 0.0, abs(yor - 0.5)) * smoothstep(0.45, 0.6, d.r));
		}
	}
	}
	float past = tik * smoothstep(2.6, 0.0, ly + (a.b - 0.5) * 3.0 + (d.g - 0.5) * 1.2);
	c = mix(c, c * vec3(0.52, 0.47, 0.40), past * 0.6);
	c = mix(c, vec3(0.70, 0.74, 0.80), fasl.z * smoothstep(3500.0, -300.0, w.z) * smoothstep(0.55, 0.2, tik + (d.r - 0.5) * 0.6) * 0.9); // tomda qor
	ALBEDO = c * bulut(w.xz);
	EMISSION = c * vec3(0.72, 0.76, 0.84) * (1.0 - fasl.w) + vec3(3.2, 1.55, 0.45) * fonus * fasl.w; // yerdan qaytgan yorug': soyadagi devor qorayib ketmasin
	NORMAL_MAP = vec3(n.xy, 1.0);
	NORMAL_MAP_DEPTH = 1.0;
	ROUGHNESS = g;
	SPECULAR = qv < 32 ? mix(0.7, 0.35, smoothstep(0.2, 0.5, g)) : 0.25; // sirlangan koshin yaltiraydi
	if (hovuz > 0.5) { // hovuz suvi
		vec2 t1 = texture(bsh, w.xz * 0.16 + TIME * vec2(0.012, 0.009)).rg + texture(bsh, w.xz * 0.27 - TIME * vec2(0.010, 0.014)).gb - 1.0;
		NORMAL_MAP = vec3(0.5 + t1 * 0.10, 1.0);
		ALBEDO = vec3(0.020, 0.075, 0.070) * bulut(w.xz);
		EMISSION = vec3(0.0);
		ROUGHNESS = 0.06;
		SPECULAR = 0.6;
	}
}
#endif
