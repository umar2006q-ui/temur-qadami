shader_type spatial;
// Blenderda oldindan hisoblangan devor qulashi (asbob/parcha_bl.py): har bo'lakning joyi va burilishi teksturadan olinadi
render_mode cull_back;
uniform sampler2D yol : filter_nearest, repeat_disable; // ustun: bo'lak, juft qator: joy, toq qator: kvaternion
uniform sampler2DArray qat : source_color, filter_linear_mipmap, repeat_enable;
uniform vec4 tus = vec4(1.0, 1.0, 1.0, 0.0);
uniform float vaqt = 0.0;
uniform float kadr = 56.0;
varying vec3 asl;
varying vec3 an;
varying float tash;
vec3 bur(vec4 q, vec3 v) { return v + 2.0 * cross(q.xyz, cross(q.xyz, v) + q.w * v); }
void vertex() {
	float k = clamp(vaqt * 24.0, 0.0, kadr - 1.001);
	float f = fract(k);
	int i = int(UV.x * float(textureSize(yol, 0).x)), r = int(k) * 2;
	vec3 p = mix(texelFetch(yol, ivec2(i, r), 0).xyz, texelFetch(yol, ivec2(i, r + 2), 0).xyz, f);
	vec4 q = normalize(mix(texelFetch(yol, ivec2(i, r + 1), 0), texelFetch(yol, ivec2(i, r + 3), 0), f));
	asl = (COLOR.rgb - 0.5) * 20.0;
	an = abs(NORMAL);
	tash = UV.y;
	VERTEX = bur(q, VERTEX) + p - vec3(0.0, smoothstep(2.6, 4.6, vaqt) * 4.5, 0.0); // oxirida yerga singadi
	NORMAL = bur(q, NORMAL);
}
void fragment() {
	vec2 u = an.y > an.x && an.y > an.z ? asl.xz : an.x > an.z ? asl.zy : asl.xy;
	vec3 c = texture(qat, vec3(u * 0.45, tash > 0.5 ? 1.0 : 0.0)).rgb * (tash > 0.5 ? 0.66 : 0.5);
	c = mix(c, vec3(dot(c, vec3(0.35, 0.5, 0.15))), tus.a) * tus.rgb;
	ALBEDO = c;
	EMISSION = c * vec3(0.55, 0.58, 0.64);
	ROUGHNESS = 0.95;
	SPECULAR = 0.2;
}
