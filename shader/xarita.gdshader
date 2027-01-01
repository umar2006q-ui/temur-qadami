shader_type canvas_item;
// Davlatlar rangi: viloyat raqami -> egasining rangi. To'rt qo'shni katak silliq aralashadi, aralashgan joyi chegara chizig'i
uniform sampler2D viloyat : filter_nearest, repeat_disable;
uniform sampler2D rang : filter_nearest, repeat_disable; // har joyga bitta piksel
uniform float yaqin = 1.0; // necha marta kattalashtirilgan
float t1(vec2 p) { p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }
float t2(vec2 p) { vec2 i = floor(p), f = p - i; f = f * f * (3.0 - 2.0 * f); return mix(mix(t1(i), t1(i + vec2(1.0, 0.0)), f.x), mix(t1(i + vec2(0.0, 1.0)), t1(i + vec2(1.0)), f.x), f.y); }
vec4 e(ivec2 p) { return texelFetch(rang, ivec2(int(dot(texelFetch(viloyat, clamp(p, ivec2(0), textureSize(viloyat, 0) - 1), 0).rg, vec2(255.0, 65280.0)) + 0.5), 0), 0); }
vec4 s(vec2 p) { // silliq (B-splayn) namuna
	vec2 i = floor(p), f = p - i, a = 0.5 * (1.0 - f) * (1.0 - f), c = 0.5 * f * f, b = 1.0 - a - c;
	vec4 r = vec4(0.0);
	for (int y = 0; y < 3; y++) for (int x = 0; x < 3; x++) r += e(ivec2(i) + ivec2(x - 1, y - 1)) * (x == 0 ? a.x : x == 1 ? b.x : c.x) * (y == 0 ? a.y : y == 1 ? b.y : c.y);
	return r;
}
void fragment() {
	vec3 c = texture(TEXTURE, UV).rgb;
	vec2 q = TEXTURE_PIXEL_SIZE * 1.4;
	float yq = smoothstep(2.0, 9.0, yaqin);
	vec3 a = (texture(TEXTURE, UV + vec2(q.x, 0.0)).rgb + texture(TEXTURE, UV - vec2(q.x, 0.0)).rgb + texture(TEXTURE, UV + vec2(0.0, q.y)).rgb + texture(TEXTURE, UV - vec2(0.0, q.y)).rgb) * 0.25;
	c = clamp(c + (c - a) * (0.5 + 0.2 * yq), 0.0, 1.0); // yaqinda xiralashgan tog' va daryo qirralari tiklanadi
	vec2 p = UV * vec2(textureSize(viloyat, 0));
	c *= 1.0 + ((t2(p * 5.0) + t2(p * 13.0)) * 0.5 - 0.5) * 0.16 * yq; // qog'oz tolasi
	p += (vec2(t2(p * 0.55), t2(p * 0.55 + 71.0)) - 0.5) * 3.2; // zinapoyasimon chegara qo'lda chizilgandek bo'ladi
	vec4 o = s(p);
	float chet = smoothstep(0.03, 0.12, distance(o, s(p + vec2(0.7, 0.0))) + distance(o, s(p + vec2(0.0, 0.7))));
	c = mix(c, c * (0.4 + o.rgb * 1.35), o.a * 0.74); // davlat rangi aniq ajralsin
	c = mix(c, o.rgb * 0.3, chet * 0.88);
	vec2 w = abs(SCREEN_UV - 0.5) * 2.0; // eski qog'ozga chizilgandek: chetlari jigarrang tus oladi
	float ch = smoothstep(0.62, 1.15, length(w * vec2(0.92, 0.88)) + (t2(SCREEN_UV * vec2(18.0, 8.0)) - 0.5) * 0.12);
	COLOR = vec4(mix(c, c * vec3(0.62, 0.47, 0.30), ch), 1.0);
}
