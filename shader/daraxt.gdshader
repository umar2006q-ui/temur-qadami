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
varying float kuzgi;
varying vec3 kuz_r;
varying float yassi; // uzoq surat
varying float gulli; // bahorda gullagan mevali daraxt
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	yassi = step(0.5, UV2.x);
	if (UV2.x > 0.5) { // uzoq surat: bitta tekislik kameraga qaraydi, normali shar kabi, shuning uchun hajmli ko'rinadi (asbob/daraxt.py)
		vec3 k = vec3(CAMERA_POSITION_WORLD.x - o.x, 0.0, CAMERA_POSITION_WORLD.z - o.z);
		k = normalize(k + vec3(1e-4, 0.0, 0.0));
		vec3 yn = vec3(k.z, 0.0, -k.x) * (fract(o.x * 0.731 + o.z * 0.417) > 0.5 ? 1.0 : -1.0);
		vec3 bx = MODEL_MATRIX[0].xyz, bz = MODEL_MATRIX[2].xyz, n = yn * sign(VERTEX.x) * 0.95 + k * 0.55 + vec3(0.0, 0.15 + VERTEX.y * 0.8, 0.0);
		float e = 1.0 / sqrt(dot(bx, bx));
		mat2 q = mat2(vec2(bx.x, bz.x) * e, vec2(bx.z, bz.z) * e); // dunyo -> daraxt burilishi
		VERTEX.xz = q * yn.xz * VERTEX.x;
		NORMAL = normalize(vec3(q * n.xz, n.y));
		if (nina > 0.5 && fract(o.z * 0.613) > 0.5) UV.x += 342.0 / 2048.0; // ikkinchi yon surati
	}
	float es = esish(o.xz), x0 = o.x * 1.7 + o.z;
	VERTEX.xz += VERTEX.y * VERTEX.y * (SHY * (es * 0.05 + 0.012 * sin(TIME * 1.3 + x0)) + vec2(sin(TIME * 3.7 + VERTEX.x * 9.0 + x0), cos(TIME * 3.1 + VERTEX.z * 9.0 + x0)) * 0.012 * (0.3 + es));
	qorli = fasl.z * smoothstep(3500.0, -300.0, o.z) * smoothstep(0.0, 0.7, NORMAL.y + 0.25);
	soya = COLOR.r * (0.62 + 0.38 * smoothstep(0.25, 0.95, VERTEX.y)) * bulut(o.xz); // toj osti soyada
	float x = fract(o.x * 0.137 + o.z * 0.271);
	tus = mix(vec3(0.56, 0.60, 0.42), vec3(0.80, 0.70, 0.42), x * x) * (0.85 + 0.3 * fract(x * 7.0));
	kuzgi = fasl.y * step(0.25, fract(x * 5.0)) * (1.0 - nina) * step(2.2, MODEL_MATRIX[1].y) * (0.55 + 0.45 * fract(x * 31.0));
	kuz_r = mix(vec3(0.50, 0.38, 0.13), vec3(0.36, 0.21, 0.10), pow(fract(x * 13.0), 1.6)); // sarg'ish oltin, ba'zisi mis rang
	if (MODEL_MATRIX[1].y < 2.2) tus = mix(tus * vec3(0.82, 0.80, 0.86), vec3(0.92, 0.74, 0.62), 0.25 + 0.6 * fract(x * 17.0)); // dasht butasi: kulrang-yashildan qurigan jigargacha
	tus = mix(tus, vec3(0.86, 0.84, 0.74) * (0.82 + 0.36 * fract(x * 7.0)), nina);
	gulli = fasl.x * (1.0 - nina) * step(0.86, fract(x * 23.0)) * step(0.5, length(MODEL_MATRIX[0].xyz) / MODEL_MATRIX[1].y) * step(3.0, MODEL_MATRIX[1].y); // terak va buta gullamaydi
}
void fragment() {
	float yq = length(VERTEX); // kameraga tegay degani va Temurni to'sadigan (ekran o'rtasidagi) shox-barg yo'qoladi, chetdagisi butun turadi
	if (yq < 7.5) {
		float ch = smoothstep(0.16, 0.34, length((SCREEN_UV - vec2(0.45, 0.45)) * vec2(1.5, 1.0)));
		if (fract(52.98 * fract(dot(floor(FRAGCOORD.xy), vec2(0.0671, 0.00584)))) > min((yq - 3.0) * 8.0, (yq - 5.8) * 1.5 + ch * 9.0)) discard;
	}
#ifndef YENGIL
	if (abs(dot(normalize(cross(dFdx(VERTEX), dFdy(VERTEX))), VERTEX / yq)) < 0.13) discard; // qirrasi bilan qaragan yassi shox ingichka chiziq bo'lib ko'rinmaydi
#endif
	if (nina < 0.5 && UV.x > 0.5 && (UV.x < 0.514 || abs(UV.y - 0.505) < 0.005)) discard; // atlasdagi qo'shni po'stloq va tana uzoqdan sizib chiqmaydi
	vec4 t = texture(rasm, UV);
	float barg = smoothstep(0.0, 0.05, t.g - max(t.r, t.b)); // po'stloq emas
	t.b = max(t.b, t.g * 0.42); // buta neon yashil emas
	t.rgb = mix(vec3(dot(t.rgb, vec3(0.3, 0.6, 0.1))), t.rgb, 0.72); // tiniq yashil emas, tabiiy zaytunrang
	vec2 mq = fwidth(UV) * vec2(2048.0, 1024.0);
	ALPHA = t.a * (1.0 + 0.28 * max(0.0, log2(max(mq.x, mq.y)))); // uzoqlashganda (mip) barglar yo'qolib, tayoq bo'lib qolmaydi
	ALPHA_SCISSOR_THRESHOLD = 0.42;
	t.rgb = mix(t.rgb, kuz_r * (0.25 + 2.6 * t.g), kuzgi * barg);
	t.rgb = mix(t.rgb, vec3(0.80, 0.52, 0.58) * (0.22 + 2.2 * t.g), gulli * barg * 0.75);
	t.rgb = mix(t.rgb, vec3(0.62, 0.66, 0.72), qorli * 0.55);
	vec3 ts = mix(tus, vec3(1.0), max(qorli * 0.55, gulli * barg * 0.7));
	t.rgb *= mix(vec3(1.0), vec3(0.74, 0.76, 0.80), yassi * barg); // uzoqdagisi yaqindagidan och va sariq bo'lib ajralib turmaydi
	ALBEDO = t.rgb * ts * soya;
	ROUGHNESS = 0.9;
	SPECULAR = 0.1;
	if (!FRONT_FACING) NORMAL = -NORMAL;
	NORMAL = normalize(mix(NORMAL, (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz, 0.3));
	EMISSION = ALBEDO * 0.13 * barg * (1.0 - fasl.w); // toj ichida qaytgan yorug': kamera yonidagi shox qop-qora emas
	BACKLIGHT = t.rgb * ts * soya * vec3(0.62, 0.62, 0.24) * barg; // quyosh barg orasidan o'tadi
}
