shader_type spatial;
// Ochiq dunyo yeri (CDLOD): har bo'lak 16x16 katak, INSTANCE_CUSTOM.x shu daraja tugaydigan masofa
#include "yer_rang.gdshaderinc"
#include "dunyo_bal.gdshaderinc"
#include "bulut.gdshaderinc"
uniform sampler2DArray qiya_d : filter_linear_mipmap_anisotropic, repeat_disable; // rg qiyalik, b suv yo'li
uniform sampler2DArray tur_d : filter_linear_mipmap, repeat_disable; // r suv, g yo'l, b ko'kat
uniform sampler2D rang_d : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D qoya : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D maysa_n : repeat_enable, filter_linear_mipmap;
uniform vec3 kam;
uniform vec4 fasl = vec4(0.0); // bahor, kuz, qish, tun (kod/yer.gd fasl_qoy)
varying vec3 w;
void vertex() {
	float s = MODEL_MATRIX[0].x;
	vec2 g = VERTEX.xz, p = MODEL_MATRIX[3].xz + g * s;
	float k = clamp((distance(p, kam.xz) / INSTANCE_CUSTOM.x - 0.66) * 3.4, 0.0, 1.0);
	g -= fract(g * 0.5) * 2.0 * k; // chetida yirik katakka silliq o'tadi: yoriq bo'lmaydi
	p = MODEL_MATRIX[3].xz + g * s;
	float y = dbal(p).x;
	VERTEX = vec3(g.x, y / MODEL_MATRIX[1].y, g.y);
	w = vec3(p.x, y, p.y);
	NORMAL = vec3(0.0, 1.0, 0.0);
}
void fragment() {
	vec2 px = w.xz * 0.2 + ORTA, uv = px / OLCHAM, ux = dFdx(px) / vec2(3216.0, 1708.0), uy = dFdy(px) / vec2(3216.0, 1708.0);
	vec3 uq = qatlam(px);
	float d = length(w - CAMERA_POSITION_WORLD), uz = smoothstep(12.0, 70.0, d), olis = smoothstep(60.0, 420.0, d);
	vec3 t = textureGrad(qiya_d, uq, ux, uy).rgb, m = textureGrad(tur_d, uq, ux, uy).rgb, C = texture(rang_d, uv).rgb;
	vec3 n = vec3(t.r * 2.0 - 1.0, 0.0, t.g * 2.0 - 1.0);
	n.y = sqrt(max(0.02, 1.0 - dot(n.xz, n.xz)));
	vec3 a = texture(sh, w.xz * 0.008).rgb, b = texture(sh, w.xz * 0.043).rgb, kt = texture(sh, w.xz * 0.0011).rgb;
	vec3 g1 = mix(texture(maysa, w.xz * 0.38).rgb, texture(maysa, w.zx * 0.071).rgb, 0.35 + 0.5 * uz);
	vec3 g2 = mix(texture(quruq, w.xz * 0.31).rgb, texture(quruq, w.zx * 0.057).rgb, 0.35 + 0.5 * uz);
	float qt = clamp(1.0 - m.b * 1.15 + (a.r - 0.5) * 0.9 + (b.g - 0.5) * 0.5 - (g1.g - 0.35) * 0.4, 0.0, 1.0);
	vec3 o = mix(g1, g2, qt) * tus * (0.72 + 0.56 * b.r);
	// sun'iy yo'ldosh rangi: cho'l sariq, voha yashil, tog' kulrang
	float l = dot(o, vec3(0.3, 0.55, 0.15));
	o = mix(o, C * (0.24 + l * 2.5) * mix(vec3(0.98, 0.97, 0.9), vec3(0.70, 0.78, 0.52), m.b), 0.62);
	o *= 0.86 + 0.28 * kt.g;
	o = mix(o, o * vec3(0.94, 1.05, 0.86), fasl.x * smoothstep(0.1, 0.5, m.b + (a.g - 0.5) * 0.5)); // bahorda ko'karadi, kuzda sarg'ayadi
	o = mix(o, o * vec3(1.12, 0.95, 0.72), fasl.y * smoothstep(0.1, 0.5, m.b));
	vec3 e = texture(sh, w.zx * 0.13).rgb; // butazor va siyrak joylar: yalang tekis ko'rinmaydi
	o = mix(o, o * mix(vec3(0.52, 0.60, 0.50), vec3(1.30, 1.18, 1.02), smoothstep(0.34, 0.66, e.g * 0.55 + b.b * 0.45)), 0.35 + 0.45 * uz);
	o = tabiiy(o);
	o /= 1.0 + 0.9 * max(0.0, dot(o, vec3(0.33)) - 0.22); // cho'l qumi oqarib ketmasin
	// yo'l: tuyoqlar yalang'ochlagan tuproq, ikki iz
	o *= mix(1.0, smoothstep(0.02, 0.30, dot(g1, vec3(0.4))) * 0.55 + 0.62, 1.0 - olis); // o't orasidagi soya
	float yl = smoothstep(0.30, 0.62, m.g + (b.r - 0.5) * 0.6 + (g1.g - 0.3) * 0.5 * (1.0 - uz)) * (1.0 - smoothstep(0.05, 0.3, m.r));
	o = mix(o, mix(g2 * tus, C, 0.35) * vec3(1.0, 0.93, 0.84) * (0.62 + 0.75 * b.b) * (1.0 - 0.22 * smoothstep(0.75, 0.95, m.g) * a.b), yl * 0.88);
	// qoya (faqat tik joyda o'qiladi)
	vec2 yon = abs(n.x) > abs(n.z) ? w.zy : w.xy, y1 = dFdx(yon), y2 = dFdy(yon), x1 = dFdx(w.xz), x2 = dFdy(w.xz);
	float ny = n.y + (b.g - 0.5) * 0.2 - max(0.0, w.y - 55.0) * 0.0016;
	vec3 c = o, r = vec3(0.25);
	if (ny < 0.90 || w.y > 85.0) {
		r = mix(textureGrad(qoya, yon * 0.035, y1 * 0.035, y2 * 0.035).rgb, textureGrad(qoya, w.xz * 0.05, x1 * 0.05, x2 * 0.05).rgb, smoothstep(0.55, 0.85, n.y));
		r = mix(r, textureGrad(qoya, yon * 0.009, y1 * 0.009, y2 * 0.009).rgb, 0.3 + 0.4 * olis);
		r = mix(vec3(dot(r, vec3(0.33))), r, 0.55) * vec3(0.66, 0.62, 0.58) * (0.8 + 0.35 * a.b);
		r = mix(r, C * dot(r, vec3(1.3)), 0.35);
		r *= 0.86 + 0.28 * smoothstep(0.35, 0.65, textureLod(sh, vec2(w.x * 0.004, w.y * 0.05), 1.0).r);
		c = mix(r, o, smoothstep(0.74, 0.90, ny));
	}
	c *= 1.0 - smoothstep(0.35, 0.85, t.b) * 0.32; // jarlik va soylar to'qroq
	float qor = smoothstep(-9.0, 9.0, w.y - qor_y(w.xz) + fasl.z * mix(135.0, 20.0, smoothstep(0.50, 0.92, uv.y)) + uv.y * 22.0 - 11.0 + (b.r - 0.5) * 34.0) * smoothstep(0.55, 0.76, n.y + (r.g - 0.25) * 0.4);
	qor *= 1.0 - 0.75 * yl * fasl.z;
	c = mix(c, vec3(0.72, 0.76, 0.82), qor);
	// suv
	float sv = smoothstep(0.42, 0.56, m.r + (b.r - 0.5) * 0.12), qirg = smoothstep(0.12, 0.45, m.r) * (1.0 - qor);
	c = mix(c, c * 0.5, qirg);
	vec2 tq = vec2(0.0);
	if (sv > 0.0) tq = (textureGrad(sh, w.xz * 0.09 + TIME * vec2(0.021, 0.013), x1 * 0.09, x2 * 0.09).gb - textureGrad(sh, w.xz * 0.07 - TIME * vec2(0.017, 0.02), x1 * 0.07, x2 * 0.07).gb) * (1.0 - 0.75 * olis);
	float chuq = smoothstep(0.62, 1.0, m.r); // qirg'oqda och, ichkarida to'q
	c = mix(c, mix(vec3(0.085, 0.125, 0.10), vec3(0.012, 0.055, 0.080), chuq), sv);
	float kopik = smoothstep(0.40, 0.50, m.r) * smoothstep(0.66, 0.54, m.r + 0.05 * sin(TIME * 0.7 + a.r * 20.0)) * smoothstep(0.46, 0.60, b.b + tq.x * 0.6) * (1.0 - olis);
	c = mix(c, vec3(0.55, 0.58, 0.56), kopik * 0.6);
	ALBEDO = c * mix(bulut(w.xz), 1.0, sv * 0.6);
	ROUGHNESS = mix(mix(0.95, 0.6, qor * 0.5), 0.07, sv);
	SPECULAR = mix(0.2, 0.55, sv);
	vec2 mk = uz > 0.99 ? vec2(0.0) : (textureGrad(maysa_n, w.xz * 0.38, x1 * 0.38, x2 * 0.38).rg * 2.0 - 1.0) * vec2(1.0, -1.0) * (1.0 - uz) * 0.8;
	vec2 mo = (textureGrad(maysa_n, w.zx * 0.045, x1.yx * 0.045, x2.yx * 0.045).rg * 2.0 - 1.0) * vec2(-1.0, 1.0) * uz * (1.0 - olis * 0.7) * 0.55; // o'rta masofada ham yer g'adir-budur
	mk += mo.yx;
	n = normalize(mix(n + vec3(mk.x, 0.0, mk.y), vec3(tq.x * 0.35, 1.0, tq.y * 0.35), sv));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
