shader_type spatial;
// Saroy sirtlari: teksturalar asbob/saroy.py dan. CUSTOM0: sirt eni va bo'yi (burchak soyasi uchun), ochiqlik (1 ko'cha, 0.4 xona), chiroq yorug'i
uniform sampler2D rasm : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D qiya : filter_linear_mipmap, repeat_enable, hint_default_white;
uniform sampler2D sh : filter_linear_mipmap, repeat_enable;
uniform vec3 asos : source_color = vec3(1.0);
uniform float yalt = 1.0; // g'adir-budurlik ko'paytmasi
uniform float metall = 0.0;
uniform float relyef = 1.0;
uniform float chiroq = 1.0; // tunda kuchayadi
varying vec4 xs;
void vertex() { xs = CUSTOM0; }
void fragment() {
	vec4 t = texture(rasm, UV);
	vec3 n = texture(qiya, UV).rgb;
	vec2 e = min(UV2, xs.xy - UV2); // chetga masofa, m
	float ao = (0.55 + 0.45 * smoothstep(0.0, 0.7, e.x)) * (0.55 + 0.45 * smoothstep(0.0, 0.9, e.y));
	float dog = texture(sh, UV * 0.093).r + texture(sh, UV.yx * 0.021 + 0.3).r; // katta dog'lar: takrorlanuvchi naqsh bir tekis ko'rinmaydi
	ALBEDO = t.rgb * COLOR.rgb * asos * mix(ao, 1.0, 0.45) * (0.80 + 0.20 * dog);
	NORMAL_MAP = vec3(n.rg, 1.0);
	NORMAL_MAP_DEPTH = relyef;
	ROUGHNESS = clamp(n.b * yalt * (0.66 + 0.34 * dog), 0.05, 1.0);
	METALLIC = metall;
	SPECULAR = 0.5 * smoothstep(0.2, 0.9, xs.z) + 0.12;
	AO = ao * mix(0.35, 1.0, xs.z);
	EMISSION = ALBEDO * vec3(1.0, 0.72, 0.42) * xs.w * ao * chiroq;
}
