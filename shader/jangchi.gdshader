shader_type spatial;
render_mode cull_disabled;
#include "yurish.gdshaderinc"
// INSTANCE_CUSTOM: x qadam fazasi, y tezlik 0..1, z zarba 0..1, w yiqilish 0..1 (manfiy: egasiz ot). COLOR.a: har askarga xos son
uniform sampler2D rasm : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D qiya : hint_normal, filter_linear_mipmap;
uniform sampler2D orm : filter_linear_mipmap; // r jamoa rangi niqobi, g g'adir-budir, b metall
uniform vec3 jamoa : source_color = vec3(0.1, 0.2, 0.6);
uniform float namlik = 0.0;
uniform float kamonchi = 0.0;
uniform float temur = 0.0;
uniform float piyoda = 0.0;
varying vec3 joy;
varying float ot;
varying float xos;
varying float teri;
void ayl(inout vec3 v, inout vec3 n, inout vec3 t, float y, float z, float a) {
	float c = cos(a), s = sin(a);
	v.yz = vec2((v.y - y) * c - (v.z - z) * s + y, (v.y - y) * s + (v.z - z) * c + z);
	n.yz = vec2(n.y * c - n.z * s, n.y * s + n.z * c);
	t.yz = vec2(t.y * c - t.z * s, t.y * s + t.z * c);
}
void vertex() {
	int q = int(UV2.x + 0.5);
	ot = q >= 16 ? 1.0 : 0.0;
	if (q >= 16) q -= 16;
	teri = q == 10 ? 1.0 : 0.0;
	joy = VERTEX;
	xos = COLOR.a;
	vec3 w = COLOR.rgb;
	vec4 k = INSTANCE_CUSTOM;
	float f = k.x * TAU, t = k.y, kuch = pow(t, 0.75);
	vec2 el = vec2(0.7165, 0.22) * piyoda; // piyodaning yelkasi egardagidan past
	if (piyoda > 0.5 && q >= 1 && q <= 2) { // odam qadami: ot fazasidan ikki barobar tez
		float u = f * 2.0 + (q == 1 ? 0.0 : PI);
		ayl(VERTEX, NORMAL, TANGENT, 0.495, 0.02, -w.y * t * (0.35 + 0.75 * max(0.0, cos(u))));
		ayl(VERTEX, NORMAL, TANGENT, 0.885, 0.02, w.x * t * (0.12 + 0.62 * sin(u)));
	} else if (q >= 1 && q <= 4) {
		float u = f - FAZA[q - 1];
		vec4 c1 = vec4(1.0, cos(u), sin(u), cos(2.0 * u));
		vec3 c2 = vec3(sin(2.0 * u), cos(3.0 * u), sin(3.0 * u));
		if (q <= 2) {
			ayl(VERTEX, NORMAL, TANGENT, 0.19, -0.19, w.z * kuch * (dot(O3a, c1) + dot(O3b, c2)));
			ayl(VERTEX, NORMAL, TANGENT, 0.52, -0.20, w.y * kuch * (dot(O2a, c1) + dot(O2b, c2)));
			ayl(VERTEX, NORMAL, TANGENT, 1.02, -0.20, w.x * kuch * (dot(O1a, c1) + dot(O1b, c2) - 0.15) * 1.15);
		} else {
			float son = (dot(R2a, c1) + dot(R2b, c2) + 0.08) * kuch, tovon = (dot(R3a, c1) + dot(R3b, c2)) * kuch;
			ayl(VERTEX, NORMAL, TANGENT, 0.19, 0.99, -UV2.y * max(tovon, 0.0) * 0.9);
			ayl(VERTEX, NORMAL, TANGENT, 0.58, 1.01, w.z * tovon);
			ayl(VERTEX, NORMAL, TANGENT, 0.90, 0.72, w.y * son * 0.55);
			ayl(VERTEX, NORMAL, TANGENT, 1.24, 0.74, w.x * son * 0.85);
		}
	} else if (q == 5) {
		ayl(VERTEX, NORMAL, TANGENT, 1.32, -0.45, w.x * (0.22 * t - sin(f + 0.8) * 0.13 * t + sin(TIME * 0.7 + xos * 40.0) * 0.06 * (1.0 - t)));
	} else if (q == 6) {
		ayl(VERTEX, NORMAL, TANGENT, 1.42, 1.08, -w.x * (0.75 * t + 0.12 * sin(f * 2.0) * t));
		VERTEX.x += sin(TIME * 2.5 + VERTEX.y * 3.0 + xos * 30.0) * 0.06 * w.x;
	} else if (q == 7 && kamonchi < 0.5) {
		float a = k.z < 0.4 ? smoothstep(0.0, 0.4, k.z) * 1.5 : mix(1.5, -0.95, smoothstep(0.4, 0.62, k.z)) * (1.0 - smoothstep(0.7, 1.0, k.z));
		ayl(VERTEX, NORMAL, TANGENT, 1.88 - el.x, 0.23 - el.y, w.y * (a > 0.0 ? 0.3 : 0.9) * a);
		ayl(VERTEX, NORMAL, TANGENT, 2.13 - el.x, 0.25 - el.y, w.x * (a + 0.09 * sin(f) * t));
	} else if (q == 7 || (q == 8 && kamonchi > 0.5)) {
		float a = smoothstep(0.0, 0.25, k.z) * (1.0 - smoothstep(0.75, 1.0, k.z));
		if (q == 7) ayl(VERTEX, NORMAL, TANGENT, 1.88 - el.x, 0.23 - el.y, w.y * a * -0.7 * step(k.z, 0.6));
		ayl(VERTEX, NORMAL, TANGENT, 2.13 - el.x, 0.25 - el.y, w.x * a * 1.1);
	} else if (q == 9) {
		float p = clamp((2.12 - VERTEX.y) / 0.8, 0.0, 1.0), b = TIME * (2.5 + 5.0 * t) + VERTEX.y * 5.0 + VERTEX.x * 3.0;
		VERTEX.z += p * p * t * 0.42 + sin(b) * 0.06 * p * (0.3 + t);
		VERTEX.y += p * p * t * 0.24;
		NORMAL = normalize(NORMAL + vec3(0.0, 0.4 * t, 0.35 * cos(b) * p * (0.3 + t)));
	}
	VERTEX.y += (sin(f + 0.6) * 0.07 + 0.02) * t;
	ayl(VERTEX, NORMAL, TANGENT, 1.0, 0.2, cos(f + 0.6) * 0.055 * t);
	// egasiz ot: chavandoz yig'ib qo'yiladi (egar atlasning o'z kataklarida turadi)
	if (k.w < 0.0 && ot < 0.5 && q != 5 && q != 6 && !(UV.x > 0.3334 && UV.x < 0.6666 && UV.y < 0.3333) && !(UV.x > 0.6667 && UV.y > 0.3333 && UV.y < 0.5)) VERTEX = vec3(0.0, 1.0, 0.0);
	if (k.w > 0.0) {
		float a = k.w * k.w * 1.5, c = cos(a), s = sin(a);
		mat2 m = mat2(vec2(c, s), vec2(-s, c));
		VERTEX.xy = m * VERTEX.xy; NORMAL.xy = m * NORMAL.xy; TANGENT.xy = m * TANGENT.xy;
		VERTEX.y += k.w * 0.22;
	}
}
void fragment() {
	vec3 c = texture(rasm, UV).rgb, o = texture(orm, UV).rgb;
	if (ot > 0.5 && o.r < 0.1) { // otlar har xil tusda: to'riq, saman, qora, bo'z
		float h = fract(xos * 37.7), l = dot(c, vec3(0.35, 0.5, 0.15));
		c = temur > 0.5 ? c * vec3(0.5, 0.42, 0.38) : h < 0.4 ? c * vec3(0.72, 0.68, 0.72) : h < 0.52 ? c * vec3(0.33, 0.29, 0.3) : h < 0.66 ? vec3(l) * vec3(1.7, 1.62, 1.5) : h < 0.9 ? c * vec3(1.1, 1.25, 1.35) : c * vec3(0.5, 0.42, 0.4);
	}
	c = mix(c, c * 0.35 + jamoa * dot(c, vec3(0.333)) * 1.5, o.r) * (0.85 + 0.25 * fract(xos * 11.3));
	if (temur > 0.5) c = mix(c, c * vec3(1.5, 1.12, 0.6), smoothstep(0.3, 0.6, o.b) * 0.8);
	if (teri > 0.5) c = pow(c, vec3(0.92)) * mix(vec3(1.0), mix(vec3(0.78, 0.7, 0.64), vec3(1.18, 1.12, 1.05), fract(xos * 23.1)), 1.0 - temur);
	float loy = smoothstep(0.8, 0.1, joy.y + sin(joy.z * 31.0) * 0.06 + sin(joy.x * 47.0) * 0.05) * (0.25 + 0.6 * namlik);
	c = mix(c, vec3(0.06, 0.043, 0.03), loy);
	ALBEDO = c * (1.0 - 0.25 * namlik);
	ROUGHNESS = mix(clamp(o.g, 0.25, 1.0), o.g * 0.6 + 0.08, namlik * (1.0 - loy * 0.5));
	METALLIC = o.b * (1.0 - loy) * 0.85;
	SPECULAR = 0.4;
	NORMAL_MAP = texture(qiya, UV).rgb;
	NORMAL_MAP_DEPTH = 1.1;
	if (!FRONT_FACING) NORMAL = -NORMAL;
	float qir = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	EMISSION = c * qir * 0.25;
}
