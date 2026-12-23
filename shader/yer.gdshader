shader_type spatial;
// COLOR.r botqoq, COLOR.g tog' (qoya teksturasi)
uniform sampler2D sh : repeat_enable, filter_linear_mipmap;
uniform sampler2D maysa : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D maysa_n : repeat_enable, filter_linear_mipmap;
uniform sampler2D quruq : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D loy_r : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D loy_n : repeat_enable, filter_linear_mipmap;
uniform sampler2D qoya : source_color, repeat_enable, filter_linear_mipmap;
uniform vec3 tus = vec3(1.0);
uniform float quruqlik = 0.5;
uniform float namlik = 0.0;
varying vec3 w;
varying vec3 wn;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = NORMAL; }
void fragment() {
	vec3 a = texture(sh, w.xz * 0.008).rgb, b = texture(sh, w.xz * 0.043).rgb;
	float uz = smoothstep(12.0, 70.0, -VERTEX.z);
	// uzoqda yirikroq namuna: takrorlanish ko'rinmaydi
	vec3 m = mix(texture(maysa, w.xz * 0.38).rgb, texture(maysa, w.zx * 0.071).rgb, 0.35 + 0.5 * uz);
	vec3 q = mix(texture(quruq, w.xz * 0.31).rgb, texture(quruq, w.zx * 0.057).rgb, 0.35 + 0.5 * uz);
	float qt = smoothstep(-0.18, 0.18, a.r * 0.6 + b.g * 0.4 - 1.0 + quruqlik + (m.g - 0.35) * -0.5);
	vec3 o = mix(m, q, qt) * tus * (0.72 + 0.56 * b.r);
	vec3 l = mix(texture(loy_r, w.xz * 0.27).rgb, texture(loy_r, w.zx * 0.06).rgb, 0.3 + 0.4 * uz) * vec3(0.82, 0.7, 0.58);
	float loy = clamp(smoothstep(0.38, 0.62, COLOR.r + (b.r - 0.5) * 0.6 + (l.g - 0.2) * 0.5) + smoothstep(0.60, 0.72, a.g * 0.5 + b.g * 0.5) * (0.25 + 0.6 * namlik), 0.0, 1.0) * (1.0 - COLOR.g);
	float kolmak = smoothstep(0.50, 0.42, b.r * 0.65 + l.g * 1.1 + (1.0 - COLOR.r) * 0.24) * loy * step(0.05, namlik + COLOR.r);
	vec3 r = mix(texture(qoya, w.xz * 0.03).rgb, texture(qoya, vec2(w.x + w.z, w.y * 1.4) * 0.025).rgb, smoothstep(0.9, 0.6, wn.y));
	o = mix(o, mix(r * vec3(0.52, 0.49, 0.46), o * 0.7, smoothstep(0.72, 0.9, wn.y) * 0.65), COLOR.g);
	vec3 n = mix(texture(maysa_n, w.xz * 0.38).rgb, texture(loy_n, w.xz * 0.27).rgb, loy) * 2.0 - 1.0;
	vec2 tq = (texture(sh, w.xz * 0.45 + TIME * vec2(0.13, 0.09)).gb - texture(sh, w.xz * 0.4 - TIME * vec2(0.1, 0.12)).gb) * namlik;
	vec2 qi = mix(n.xy * vec2(1.0, -1.0) * (1.0 - 0.7 * uz) * (1.0 - COLOR.g), tq * 0.2, kolmak);
	ALBEDO = mix(mix(o, l * (1.0 - 0.35 * namlik), loy), vec3(0.03, 0.028, 0.025), kolmak * 0.85);
	ROUGHNESS = mix(mix(0.95, mix(0.9, 0.5, namlik), loy), 0.05, kolmak);
	SPECULAR = mix(0.2, 0.6, max(kolmak, loy * namlik * 0.6));
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(mix(wn, vec3(0.0, 1.0, 0.0), kolmak) + vec3(qi.x, 0.0, qi.y)), 0.0)).xyz);
}
