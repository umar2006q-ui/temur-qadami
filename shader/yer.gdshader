shader_type spatial;
// COLOR.r botqoq
#include "yer_rang.gdshaderinc"
uniform sampler2D maysa_n : repeat_enable, filter_linear_mipmap;
uniform sampler2D loy_r : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D loy_n : repeat_enable, filter_linear_mipmap;
uniform sampler2D shagal : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform float namlik = 0.0;
uniform float devor = -1e6; // qamal: devor o'qi, undan narisi shahar
varying vec3 w;
varying vec3 wn;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = NORMAL; }
void fragment() {
	vec3 a = texture(sh, w.xz * 0.008).rgb, b = dog(w.xz, clamp(log2(-VERTEX.z * 0.03), 0.0, 4.0));
	float uz = smoothstep(12.0, 70.0, -VERTEX.z);
	// uzoqda yirikroq namuna: takrorlanish ko'rinmaydi
#ifdef YENGIL
	vec3 m = texture(maysa, w.xz * 0.30).rgb, q = texture(quruq, w.xz * 0.25).rgb;
#else
	vec3 m = mix(texture(maysa, w.xz * 0.38).rgb, texture(maysa, w.zx * 0.071).rgb, 0.35 + 0.5 * uz);
	vec3 q = mix(texture(quruq, w.xz * 0.31).rgb, texture(quruq, w.zx * 0.057).rgb, 0.35 + 0.5 * uz);
#endif
	float qt = smoothstep(-0.18, 0.18, a.r * 0.6 + b.g * 0.4 - 1.0 + quruqlik + (m.g - 0.35) * -0.5);
	qt = max(qt, COLOR.g);
	vec3 o = tabiiy(mix(m, q, qt) * tus * (0.72 + 0.56 * b.r));
	float yq = 1.0 - smoothstep(9.0, 30.0, -VERTEX.z); // oyoq ostida mayda barg va kesaklar
	vec2 px = dFdx(w.xz), py = dFdy(w.xz);
	if (yq > 0.0) o *= mix(1.0, clamp(mix(dot(textureGrad(maysa, w.zx * 1.31, px.yx * 1.31, py.yx * 1.31).rgb, vec3(2.3)) - 0.42, dot(textureGrad(quruq, w.xz * 1.17, px * 1.17, py * 1.17).rgb, vec3(0.9)), qt), 0.4, 1.6), yq);
	if (w.z < devor + 14.0) { // shahar ichi: darvoza ko'chasi va maydon yassi tosh, qolgani bosilgan tuproq (shader/dunyo_yer.gdshader dagidek)
		float ich = smoothstep(devor + 9.0, devor - 3.0, w.z + (b.g - 0.5) * 9.0), ch = (b.g - 0.5) * 2.6, k1 = dot(textureGrad(shagal, w.zx * 0.35, px.yx * 0.35, py.yx * 0.35).rgb, vec3(1.15));
		vec3 tp = mix(texture(quruq, w.xz * 0.23).rgb, texture(quruq, w.zx * 0.061).rgb, 0.45) * vec3(0.80, 0.69, 0.57) * (0.66 + 0.5 * b.r) * mix(1.0, clamp(k1, 0.6, 1.4), 0.55 * (1.0 - 0.6 * uz));
		o = mix(o, tp, ich * 0.92);
		vec2 mq = abs(vec2(w.x, w.z - devor + 37.5)) - vec2(33.0, 14.5);
		float yo = max(smoothstep(5.0, 4.2, abs(w.x) + ch) * step(w.z, devor + 6.0), smoothstep(0.8, -0.4, max(mq.x, mq.y) + ch * 1.4)) * ich;
		vec2 u = w.xz / vec2(1.05, 0.68);
		float qr = floor(u.y);
		u.x += fract(sin(qr * 12.9898) * 43758.5);
		vec2 fr = fract(u), c2 = min(fr, 1.0 - fr) * vec2(1.05, 0.68);
		float h = fract(sin(dot(floor(u), vec2(12.9898, 78.233))) * 43758.5), p1 = max(length(px), length(py)), jo = smoothstep(0.012, 0.045 + p1, min(c2.x, c2.y) + (b.r - 0.5) * 0.02);
		vec3 t1 = mix(vec3(0.215, 0.183, 0.142), vec3(0.275, 0.242, 0.195), h) * clamp(k1, 0.55, 1.45) * mix(mix(0.62, 0.92, smoothstep(0.03, 0.3, p1)), 1.0, jo);
		o = mix(o, mix(t1, o, smoothstep(0.42, 0.72, a.g * 0.5 + b.r * 0.5) * 0.7), yo * 0.94);
	}
	o *= 1.0 - 0.30 * namlik; // ho'l yer to'qroq
#ifdef YENGIL
	if (COLOR.r + namlik < 0.02) { // quruq maydonda loy va ko'lmak hisoblanmaydi
		vec2 q1 = -VERTEX.z < 45.0 ? (textureGrad(maysa_n, w.xz * 0.38, px * 0.38, py * 0.38).rg * 2.0 - 1.0) * vec2(1.0, -1.0) * (1.0 - 0.8 * uz) : vec2(0.0);
		ALBEDO = o;
		ROUGHNESS = 0.95;
		SPECULAR = 0.2;
		NORMAL = normalize((VIEW_MATRIX * vec4(normalize(wn + vec3(q1.x, 0.0, q1.y)), 0.0)).xyz);
	} else {
#endif
	vec3 l = mix(texture(loy_r, w.xz * 0.27).rgb, texture(loy_r, w.zx * 0.06).rgb, 0.3 + 0.4 * uz) * vec3(0.82, 0.7, 0.58);
	float loy = clamp(smoothstep(0.38, 0.62, COLOR.r + (b.r - 0.5) * 0.6 + (l.g - 0.2) * 0.5) + smoothstep(0.60, 0.72, a.g * 0.5 + b.g * 0.5) * (0.25 + 0.6 * namlik), 0.0, 1.0);
	float kolmak = smoothstep(0.50, 0.42, b.r * 0.65 + l.g * 1.1 + (1.0 - COLOR.r) * 0.24) * loy * step(0.05, namlik + COLOR.r);
	vec3 n = mix(texture(maysa_n, w.xz * 0.38).rgb, texture(loy_n, w.xz * 0.27).rgb, loy) * 2.0 - 1.0;
	vec2 tq = (texture(sh, w.xz * 0.45 + TIME * vec2(0.13, 0.09)).gb - texture(sh, w.xz * 0.4 - TIME * vec2(0.1, 0.12)).gb) * namlik;
	vec2 qi = mix(n.xy * vec2(1.0, -1.0) * (1.0 - 0.7 * uz), tq * 0.2, kolmak);
	ALBEDO = mix(mix(o, l * (1.0 - 0.35 * namlik), loy), vec3(0.03, 0.028, 0.025), kolmak * 0.85);
	ROUGHNESS = mix(mix(0.95, mix(0.9, 0.5, namlik), loy), 0.05, kolmak) * (1.0 - 0.22 * namlik);
	SPECULAR = mix(0.2, 0.6, max(kolmak, loy * namlik * 0.6));
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(mix(wn, vec3(0.0, 1.0, 0.0), kolmak) + vec3(qi.x, 0.0, qi.y)), 0.0)).xyz);
#ifdef YENGIL
	}
#endif
}
