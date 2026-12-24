shader_type spatial;
render_mode cull_disabled;
#include "bulut.gdshaderinc"
#include "shamol.gdshaderinc"
uniform vec4 fasl = vec4(0.0); // bahor, kuz, qish, tun
uniform float nina = 0.0; // 1: shimol o'rmoni
varying float qorli;
uniform sampler2D rasm : source_color, filter_linear_mipmap, repeat_disable;
varying float soya;
varying vec3 tus;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	float es = esish(o.xz), x0 = o.x * 1.7 + o.z;
	VERTEX.xz += VERTEX.y * VERTEX.y * (SHY * (es * 0.05 + 0.012 * sin(TIME * 1.3 + x0)) + vec2(sin(TIME * 3.7 + VERTEX.x * 9.0 + x0), cos(TIME * 3.1 + VERTEX.z * 9.0 + x0)) * 0.012 * (0.3 + es));
	qorli = fasl.z * smoothstep(3500.0, -300.0, o.z) * smoothstep(0.0, 0.7, NORMAL.y + 0.25);
	soya = COLOR.r * (0.62 + 0.38 * smoothstep(0.25, 0.95, VERTEX.y)) * bulut(o.xz); // toj osti soyada
	float x = fract(o.x * 0.137 + o.z * 0.271);
	tus = mix(vec3(0.56, 0.60, 0.42), vec3(0.80, 0.70, 0.42), x * x) * (0.85 + 0.3 * fract(x * 7.0));
	tus = mix(tus, mix(vec3(1.35, 0.78, 0.28), vec3(1.25, 0.42, 0.20), fract(x * 13.0)), fasl.y * step(0.25, fract(x * 5.0)) * (1.0 - nina));
	tus = mix(tus, vec3(0.86, 0.84, 0.74) * (0.82 + 0.36 * fract(x * 7.0)), nina);
	if (nina > 0.5) soya *= 0.78;
}
void fragment() {
	float yq = length(VERTEX); // kameraga tegay degani va Temurni to'sadigan (ekran o'rtasidagi) shox-barg yo'qoladi, chetdagisi butun turadi
	if (yq < 7.5) {
		float ch = smoothstep(0.16, 0.34, length((SCREEN_UV - vec2(0.45, 0.45)) * vec2(1.5, 1.0)));
		if (fract(52.98 * fract(dot(floor(FRAGCOORD.xy), vec2(0.0671, 0.00584)))) > min((yq - 1.8) * 8.0, (yq - 5.8) * 1.5 + ch * 9.0)) discard;
	}
	if (abs(dot(normalize(cross(dFdx(VERTEX), dFdy(VERTEX))), VERTEX / yq)) < 0.13) discard; // qirrasi bilan qaragan yassi shox ingichka chiziq bo'lib ko'rinmaydi
	if (nina < 0.5 && UV.x > 0.5 && (UV.x < 0.514 || abs(UV.y - 0.505) < 0.005)) discard; // atlasdagi qo'shni po'stloq va tana uzoqdan sizib chiqmaydi
	vec4 t = texture(rasm, UV);
	t.b = max(t.b, t.g * 0.42); // buta neon yashil emas
	t.rgb = mix(vec3(dot(t.rgb, vec3(0.3, 0.6, 0.1))), t.rgb, 0.72); // tiniq yashil emas, tabiiy zaytunrang
	vec2 mq = fwidth(UV) * vec2(2048.0, 1024.0);
	ALPHA = t.a * (1.0 + 0.28 * max(0.0, log2(max(mq.x, mq.y)))); // uzoqlashganda (mip) barglar yo'qolib, tayoq bo'lib qolmaydi
	ALPHA_SCISSOR_THRESHOLD = 0.42;
	t.rgb = mix(t.rgb, vec3(0.62, 0.66, 0.72), qorli * 0.55);
	ALBEDO = t.rgb * mix(tus, vec3(1.0), qorli * 0.55) * soya;
	ROUGHNESS = 0.9;
	SPECULAR = 0.1;
	if (!FRONT_FACING) NORMAL = -NORMAL;
	NORMAL = normalize(mix(NORMAL, (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz, 0.3));
	BACKLIGHT = t.rgb * tus * soya * vec3(0.36, 0.36, 0.15);
}
