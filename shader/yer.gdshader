shader_type spatial;
// COLOR.r botqoq, COLOR.g balandlik
uniform sampler2D sh : repeat_enable, filter_linear_mipmap;
uniform vec3 ot1 : source_color = vec3(0.30, 0.31, 0.15);
uniform vec3 ot2 : source_color = vec3(0.47, 0.41, 0.22);
uniform float namlik = 0.0;
varying vec3 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 a = texture(sh, w.xz * 0.008).rgb, b = texture(sh, w.xz * 0.05).rgb, c = texture(sh, w.xz * 0.31).rgb;
	vec3 o = mix(ot1, ot2, smoothstep(0.3, 0.7, a.r * 0.6 + b.g * 0.4)) * (0.55 + 0.9 * c.b);
	vec3 l = mix(vec3(0.115, 0.078, 0.048), vec3(0.21, 0.148, 0.092), c.g) * (0.7 + 0.6 * b.b);
	float loy = clamp(smoothstep(0.35, 0.65, COLOR.r + (b.r - 0.5) * 0.7) + smoothstep(0.60, 0.72, a.g * 0.5 + b.g * 0.5) * (0.25 + 0.6 * namlik), 0.0, 1.0);
	float kolmak = smoothstep(0.50, 0.40, b.r * 0.65 + c.r * 0.35 + (1.0 - COLOR.r) * 0.22) * loy * step(0.05, namlik + COLOR.r);
	vec3 n = vec3((c.b - 0.5) * 0.9, 1.0, (c.g - 0.5) * 0.9);
	vec2 tq = texture(sh, w.xz * 0.45 + TIME * vec2(0.13, 0.09)).gb - texture(sh, w.xz * 0.4 - TIME * vec2(0.1, 0.12)).gb;
	n = mix(n, vec3(tq.x * 0.22, 1.0, tq.y * 0.22) , kolmak);
	ALBEDO = mix(mix(o, l, loy), vec3(0.035, 0.034, 0.032), kolmak * 0.8);
	ROUGHNESS = mix(mix(0.95, 0.72, loy), 0.06, kolmak);
	SPECULAR = mix(0.25, 0.75, kolmak);
	NORMAL = normalize(mix(NORMAL, normalize((VIEW_MATRIX * vec4(normalize(n), 0.0)).xyz), 0.55 + 0.4 * kolmak));
}
