shader_type spatial;
// Shahar, qal'a va qamal qismlari: atlas + tosh donadorligi, yomg'ir izlari, tagidagi namlik va chang
#include "bulut.gdshaderinc"
uniform sampler2D rasm : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D nor : hint_normal, filter_linear_mipmap;
uniform sampler2DArray mayda : filter_linear_mipmap, repeat_enable; // loy, g'isht, yog'och bo'rtmasi (asbob/material.py)
uniform vec4 fasl = vec4(0.0); // bahor, kuz, qish, tun
uniform bool yogoch = false; // shimol atlasi (asbob/shimol.py)
uniform vec3 rang = vec3(0.71, 0.70, 0.68);
uniform vec3 yashir[3]; // Bulg'or va Sibir shaharlarida cherkovlar ko'rinmaydi: x, z, radius
varying vec3 w;
varying float ly;
varying float tik;
void vertex() {
	if (yogoch) for (int i = 0; i < 3; i++) if (distance(VERTEX.xz, yashir[i].xy) < yashir[i].z) VERTEX = vec3(yashir[i].x, -30.0, yashir[i].y);
	w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	ly = VERTEX.y;
	tik = 1.0 - abs(NORMAL.y);
}
void fragment() {
	vec2 y = vec2((w.x + w.z) * 0.7, w.y); // devor bo'ylab
	vec3 a = texture(bsh, y * vec2(0.021, 0.027)).rgb, b = texture(bsh, y * vec2(0.17, 0.011)).rgb, d = texture(bsh, (tik > 0.5 ? y.yx + 0.37 : w.xz) * 0.23).rgb;
	vec3 c = texture(rasm, UV).rgb * COLOR.rgb * rang;
	c *= mix(vec3(0.80, 0.77, 0.74), vec3(1.16, 1.12, 1.04), smoothstep(0.3, 0.7, a.r)); // yirik dog'lar
	c *= 1.0 - 0.38 * tik * smoothstep(0.52, 0.72, b.g) * smoothstep(0.35, 0.65, a.g); // yomg'ir oqqan izlar
	c *= 0.80 + 0.40 * d.b; // mayda don
	// yaqindan: har materialning o'z bo'rtmasi, atlas katagiga mos
	vec3 n = texture(nor, UV).rgb;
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
			c *= 1.0 + yq * (q == 0 ? 0.35 : 0.75) * (m.z - 0.5);
		}
	}
	if (yq > 0.0) { // oftobda qurigan loy: yoriqlar va somon izlari
		vec2 ny = tik > 0.5 ? y : w.xz;
		float g1 = texture(bsh, ny * vec2(0.9, 1.3)).g, g2 = texture(bsh, ny * vec2(0.33, 0.41) + 0.2).r;
		c *= 1.0 + yq * ((g1 - 0.5) * 0.7 - mix(0.30, 0.12, yq2) * smoothstep(0.035, 0.0, abs(g2 - 0.5)) * tik);
		if (yq2 * loyli > 0.0) { // qo'l yetar masofa: suvoqning donasi, somon tolalari va ingichka yoriqlar
			vec3 m2 = texture(mayda, vec3(ny * 0.85, 0.0)).rgb;
			float som = texture(bsh, ny * vec2(2.3, 9.0)).r, yor = texture(bsh, ny * vec2(1.05, 0.9) + 0.6).b;
			n.xy = clamp(n.xy + (m2.xy - 0.5) * 0.9 * yq2, 0.0, 1.0);
			c *= 1.0 + yq2 * ((m2.z - 0.5) * 0.9 + 0.22 * smoothstep(0.60, 0.72, som) - 0.35 * smoothstep(0.018, 0.0, abs(yor - 0.5)));
		}
	}
	float past = tik * smoothstep(2.6, 0.0, ly + (a.b - 0.5) * 3.0 + (d.g - 0.5) * 1.2);
	c = mix(c, c * vec3(0.52, 0.47, 0.40), past * 0.85);
	c = mix(c, vec3(0.70, 0.74, 0.80), fasl.z * smoothstep(3500.0, -300.0, w.z) * smoothstep(0.55, 0.2, tik + (d.r - 0.5) * 0.6) * 0.9); // tomda qor
	ALBEDO = c * bulut(w.xz);
	EMISSION = c * 0.15 * (1.0 - fasl.w); // yerdan qaytgan yorug': soyadagi devor qorayib ketmasin
	NORMAL_MAP = n;
	NORMAL_MAP_DEPTH = 1.35;
	ROUGHNESS = 0.93;
	SPECULAR = 0.25;
}
