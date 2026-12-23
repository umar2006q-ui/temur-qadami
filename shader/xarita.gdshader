shader_type canvas_item;
// Davlatlar rangi: viloyat raqami -> egasining rangi. To'rt qo'shni katak silliq aralashadi, aralashgan joyi chegara chizig'i
uniform sampler2D viloyat : filter_nearest, repeat_disable;
uniform sampler2D rang : filter_nearest, repeat_disable; // har joyga bitta piksel
vec4 e(ivec2 p) { return texelFetch(rang, ivec2(int(texelFetch(viloyat, clamp(p, ivec2(0), textureSize(viloyat, 0) - 1), 0).r * 255.0 + 0.5), 0), 0); }
vec4 s(vec2 p) { // silliq (B-splayn) namuna
	vec2 i = floor(p), f = p - i, a = 0.5 * (1.0 - f) * (1.0 - f), c = 0.5 * f * f, b = 1.0 - a - c;
	vec4 r = vec4(0.0);
	for (int y = 0; y < 3; y++) for (int x = 0; x < 3; x++) r += e(ivec2(i) + ivec2(x - 1, y - 1)) * (x == 0 ? a.x : x == 1 ? b.x : c.x) * (y == 0 ? a.y : y == 1 ? b.y : c.y);
	return r;
}
void fragment() {
	vec3 c = texture(TEXTURE, UV).rgb;
	vec2 p = UV * vec2(textureSize(viloyat, 0));
	vec4 o = s(p);
	float chet = smoothstep(0.03, 0.12, distance(o, s(p + vec2(0.7, 0.0))) + distance(o, s(p + vec2(0.0, 0.7))));
	c = mix(c, c * (0.45 + o.rgb * 1.25), o.a * 0.55);
	COLOR = vec4(mix(c, o.rgb * 0.45, chet * 0.7), 1.0);
}
