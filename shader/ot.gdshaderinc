// Tuplar kamera atrofidagi maydonda aylanib turadi: har doim zich, lekin soni o'zgarmaydi. TIG: yaqindagi alohida barglar
#include "yer_rang.gdshaderinc"
uniform sampler2D rasm : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D bal : filter_linear, repeat_disable; // r balandlik, g botqoq
uniform vec3 kam;
#ifdef DUNYO
uniform sampler2D rang_d : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D tur_d : filter_linear_mipmap, repeat_disable;
#endif
#include "bulut.gdshaderinc"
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
	float n = textureLod(sh, p * 0.043, 0.0).g, u = distance(p, kam.xz) / (maydon * 0.5);
	float ich = step(max(abs(p.x - markaz.x), abs(p.y - markaz.y)), yarim - 4.0) * smoothstep(0.45, 0.2, y.g) * smoothstep(1.0, 0.72, u);
	float qq = quruq_ulush(textureLod(sh, p * 0.008, 0.0).r, n);
	yr = yer_ortacha(p);
#ifdef DUNYO
	vec2 du = (p * 0.2 + vec2(2496.0, 854.0)) / vec2(3776.0, 1708.0);
	vec3 C = textureLod(rang_d, du, 0.0).rgb;
	float kk = textureLod(tur_d, du, 0.0).b;
	qq = clamp(1.0 - kk * 1.15 + (textureLod(sh, p * 0.008, 0.0).r - 0.5) * 0.9, 0.0, 1.0);
	yr = mix(textureLod(maysa, p * 0.071, 5.0).rgb, textureLod(quruq, p * 0.057, 5.0).rgb, qq) * tus;
	yr = mix(yr, C * (0.24 + dot(yr, vec3(0.3, 0.55, 0.15)) * 2.5) * mix(vec3(0.98, 0.97, 0.9), vec3(0.70, 0.78, 0.52), kk), 0.62) * (0.72 + 0.56 * textureLod(sh, p * 0.043, 0.0).r);
#endif
#ifdef TIG
	float bor = ich * (0.35 + 0.65 * smoothstep(0.2, 0.6, n));
	bh = UV.y;
	float xil = fract(UV.x * 7.3 + o.x * 3.7);
	uch = COLOR.rgb * 2.0 * mix(yr * vec3(1.25, 1.4, 0.95), mix(vec3(0.42, 0.36, 0.17), vec3(0.52, 0.45, 0.27), xil) * (0.35 + tus.g), clamp(qq * 0.75 + (xil - 0.5) * 0.7, 0.0, 1.0));
#else
	float bor = ich * smoothstep(0.25, 0.5, n);
	float q = step(1.0 - qq * 0.8, fract(o.x * 7.31 + o.y * 3.17)); // qurigan tuplar
	UV.x = (UV.x * 0.98 + 0.01 + (q > 0.5 ? 3.0 : floor(fract(o.x * 3.7) * 3.0))) / 4.0;
	bh = 1.0 - UV.y;
	uch = vec3(0.9 + 0.35 * n) * (q > 0.5 ? 0.85 : 1.0);
#endif
#ifdef DUNYO
	yr /= 1.0 + 0.9 * max(0.0, dot(yr, vec3(0.33)) - 0.22);
#endif
	yr *= bulut(p);
	uch *= bulut(p);
	VERTEX *= bor;
	float sh1 = sin(TIME * 1.1 + p.x * 0.12 + p.y * 0.09); // shamol to'lqini
	VERTEX.xz += bh * bh * bor * (0.10 + 0.10 * sh1) * vec2(1.0 + 0.5 * sin(TIME * 3.1 + p.x * 1.7), 0.5 * cos(TIME * 2.6 + p.y * 1.9));
	VERTEX += transpose(mat3(MODEL_MATRIX)) * vec3(p.x - o.x, y.r - 0.03, p.y - o.y) / dot(MODEL_MATRIX[0].xyz, MODEL_MATRIX[0].xyz);
	NORMAL = normalize(vec3(NORMAL.x * 0.45, 1.0, NORMAL.z * 0.45));
}
void fragment() {
#ifdef TIG
	vec3 c = mix(yr * 0.8, uch, smoothstep(0.0, 0.9, bh));
#else
	vec4 t = texture(rasm, UV);
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = 0.35;
	float l = dot(t.rgb, vec3(0.35, 0.5, 0.15));
	vec3 c = mix(t.rgb * tus * 1.5, yr * (0.55 + l * 2.6), 0.75) * uch; // uzoqda qora dog' bo'lmasin
	c = mix(yr * 0.75, c, smoothstep(0.05, 0.6, bh)); // ildizi yer rangida
#endif
	ALBEDO = c;
	ROUGHNESS = 0.85; SPECULAR = 0.12;
	if (!FRONT_FACING) NORMAL = -NORMAL;
	NORMAL = normalize(mix(NORMAL, (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz, 0.65));
	BACKLIGHT = c * 0.35 * bh;
}
