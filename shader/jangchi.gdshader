shader_type spatial;
render_mode cull_disabled;
// INSTANCE_CUSTOM: x qadam fazasi, y tezlik 0..1, z zarba 0..1, w yiqilish 0..1
uniform vec3 jamoa : source_color = vec3(0.1, 0.2, 0.6);
uniform float namlik = 0.0;
uniform float kamonchi = 0.0;
varying vec3 joy;
varying float mat;
void ayl(inout vec3 v, inout vec3 n, float y, float z, float a) {
	float c = cos(a), s = sin(a);
	v.yz -= vec2(y, z);
	v.yz = vec2(v.y * c - v.z * s, v.y * s + v.z * c) + vec2(y, z);
	n.yz = vec2(n.y * c - n.z * s, n.y * s + n.z * c);
}
void vertex() {
	int q = int(round(UV.x));
	mat = round(UV2.x);
	joy = VERTEX;
	if (UV.y > 0.5) COLOR.rgb *= jamoa;
	vec4 k = INSTANCE_CUSTOM;
	float f = k.x * TAU, t = k.y;
	if (q >= 1 && q <= 4) {
		bool old = q < 3;
		float o = f + (q == 1 ? 0.0 : q == 2 ? 0.55 : q == 3 ? 3.0 : 3.5);
		float w = smoothstep(1.3, 0.95, VERTEX.y);
		float py = old ? 1.12 : 1.2, pz = old ? -0.58 : 0.66;
		float tz = smoothstep(0.66, 0.52, VERTEX.y);
		float buk = max(0.0, cos(o)) * 1.5 * t * tz;
		ayl(VERTEX, NORMAL, 0.6, old ? -0.62 : 0.8, old ? -buk : -buk * 0.75);
		ayl(VERTEX, NORMAL, py, pz, sin(o) * 0.75 * t * w);
	} else if (q == 5) {
		float w = smoothstep(1.2, 1.6, VERTEX.y);
		ayl(VERTEX, NORMAL, 1.35, -0.62, (sin(f + 0.8) * 0.13 * t - 0.28 * t + sin(TIME * 0.9 + k.x * 9.0) * 0.05 * (1.0 - t)) * -w);
	} else if (q == 6) {
		float w = clamp((1.45 - VERTEX.y) / 0.9, 0.0, 1.0);
		VERTEX.z += w * t * 0.55; VERTEX.y += w * w * t * 0.4;
		VERTEX.x += sin(TIME * 2.5 + VERTEX.y * 3.0 + k.x * 6.0) * 0.07 * w;
	} else if (q == 7 && kamonchi < 0.5) {
		float a = k.z < 0.4 ? smoothstep(0.0, 0.4, k.z) * 1.7 : mix(1.7, -0.9, smoothstep(0.4, 0.65, k.z)) * (1.0 - smoothstep(0.7, 1.0, k.z));
		ayl(VERTEX, NORMAL, 2.08, 0.0, a + 0.12 * sin(f) * t);
		VERTEX.x -= (k.z > 0.4 && k.z < 0.9 ? 0.18 : 0.0) * smoothstep(2.0, 2.6, VERTEX.y);
	} else if (q == 7 || (q == 8 && kamonchi > 0.5)) {
		float a = smoothstep(0.0, 0.25, k.z) * (1.0 - smoothstep(0.75, 1.0, k.z));
		ayl(VERTEX, NORMAL, 2.08, 0.0, a * 0.75);
		if (q == 7) VERTEX.z += a * 0.3 * smoothstep(0.1, 0.55, k.z) * step(k.z, 0.6);
	} else if (q == 9) {
		float w = clamp(2.2 - VERTEX.y, 0.0, 1.1);
		VERTEX.z += w * w * t * 0.75 + sin(TIME * (3.0 + 5.0 * t) + VERTEX.y * 5.0 + VERTEX.x * 3.0) * 0.07 * w * (0.4 + t);
		VERTEX.y += w * w * t * 0.38;
		NORMAL = normalize(NORMAL + vec3(0.0, 0.45 * t, 0.35 * cos(TIME * (3.0 + 5.0 * t) + VERTEX.y * 5.0 + VERTEX.x * 3.0) * (0.4 + t)));
	}
	float sak = sin(f + 0.6);
	if (q < 1 || q > 4) VERTEX.y += sak * 0.07 * t;
	ayl(VERTEX, NORMAL, 1.0, 0.0, cos(f + 0.6) * 0.045 * t);
	if (k.w > 0.0) {
		float a = k.w * k.w * 1.5, c = cos(a), s = sin(a);
		VERTEX.xy = vec2(VERTEX.x * c - VERTEX.y * s, VERTEX.x * s + VERTEX.y * c);
		NORMAL.xy = vec2(NORMAL.x * c - NORMAL.y * s, NORMAL.x * s + NORMAL.y * c);
		VERTEX.y += k.w * 0.22;
	}
}
void fragment() {
	vec3 c = COLOR.rgb;
	float r = 0.85, m = 0.0;
	if (mat > 0.5 && mat < 1.5) { // sovut plastinkalari
		vec2 p = vec2((abs(joy.x) + joy.z * 0.8) * 19.0, joy.y * 17.0);
		p.x += step(1.0, mod(p.y, 2.0)) * 0.5;
		vec2 g = fract(p);
		float ch = smoothstep(0.0, 0.16, g.x) * smoothstep(1.0, 0.86, g.x) * smoothstep(0.0, 0.22, g.y);
		c *= mix(0.42, 1.12 + 0.25 * g.y, ch); r = 0.45; m = 0.35;
	} else if (mat > 1.5 && mat < 2.5) { r = 0.28; m = 0.75; c *= 1.25; }
	else if (mat > 2.5) { r = 0.6; }
	float loy = smoothstep(0.85, 0.15, joy.y + sin(joy.z * 31.0) * 0.06 + sin(joy.x * 47.0) * 0.05) * (0.35 + 0.6 * namlik);
	c = mix(c, vec3(0.075, 0.052, 0.034), loy);
	ALBEDO = c * (1.0 - 0.2 * namlik);
	ROUGHNESS = mix(r, r * 0.55, namlik);
	METALLIC = m; SPECULAR = 0.5;
	if (!FRONT_FACING) NORMAL = -NORMAL;
	float qir = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = c * qir * 0.35;
}
