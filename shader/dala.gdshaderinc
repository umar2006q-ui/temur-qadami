// Aholi yashaydigan joylar atrofi: r tuproq ko'cha, g ekin zichligi, b ekin turi*2 + qator yo'nalishi (asbob/mahalla.py, kod/mahalla.gd)
uniform sampler2DArray dala : filter_linear_mipmap, repeat_disable;
uniform vec4 jo[6]; // markazi, burchak cos va sin; eng yaqini birinchi
uniform vec4 jr[6]; // qavati, yarim o'lchami
vec3 dala_ol(vec2 p, int n, float lod, vec2 px, vec2 py, out vec4 q, out float yash) { // q: joyning o'z o'qidagi nuqta (metr) va burchagi
	yash = 0.0;
	q = vec4(0.0);
	for (int i = 0; i < n; i++) {
		vec2 f = p - jo[i].xy;
		float R = jr[i].y, d2 = dot(f, f);
		if (d2 > R * R) continue;
		bool boshqa = false; // yaqin qo'shnilar yerni teng bo'lishadi
		for (int k = 0; k < n; k++) if (k != i && distance(p, jo[k].xy) < min(sqrt(d2), jr[k].y)) boshqa = true;
		if (boshqa) continue;
		yash = smoothstep(R, R * 0.62, sqrt(d2));
		q = vec4(f.x * jo[i].z - f.y * jo[i].w, f.x * jo[i].w + f.y * jo[i].z, jo[i].zw);
		vec3 u = vec3(q.xy / (2.0 * R) + 0.5, jr[i].x), c = lod < 0.0 ? textureGrad(dala, u, px / (2.0 * R), py / (2.0 * R)).rgb : textureLod(dala, u, lod).rgb;
		ivec2 s = ivec2(u.xy * 256.0);
		c.b = floor(texelFetch(dala, ivec3(s, int(u.z)), 0).b * 255.0 / 16.0); // turi aralashmasin
		return c;
	}
	return vec3(0.0);
}
vec3 ekin(int t, vec4 fasl) { // ekin rangi: bahorda ko'karadi, yozda pishadi
	vec3 c = t == 0 ? mix(vec3(0.40, 0.31, 0.135), vec3(0.12, 0.19, 0.045), fasl.x) : t == 1 ? vec3(0.085, 0.165, 0.04) : t == 2 ? vec3(0.135, 0.088, 0.055) : t == 3 ? vec3(0.09, 0.15, 0.045) : t == 4 ? vec3(0.33, 0.25, 0.12) : t == 5 ? vec3(0.105, 0.14, 0.05) : t == 6 ? vec3(0.13, 0.22, 0.05) : vec3(0.03, 0.045, 0.04);
	return mix(vec3(dot(c, vec3(0.45, 0.45, 0.10))), c, 0.68); // neon yashil emas
}

float bahor_kk(float kk, vec3 C, float bahor, vec2 p) { // bahorda dasht ko'karadi; sahro (xaritada och rang) yalangligicha qoladi
	float ch = mix(0.76, 0.42, smoothstep(0.67, 0.84, p.y * 0.0000732 + 0.6874)); // janubga borgan sari sahro ko'payadi
	return max(kk, bahor * smoothstep(ch, ch - 0.15, C.r) * (0.70 + 0.28 * smoothstep(0.35, 0.60, textureLod(sh, p * 0.0021, 0.0).g)));
}
