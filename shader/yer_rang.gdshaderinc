// Yer, tog' va o't bir xil rang oladi: shunda o't ildizi yerga qo'shilib ketadi
uniform sampler2D sh : repeat_enable, filter_linear_mipmap;
uniform sampler2D maysa : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D quruq : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 tus = vec3(1.0);
uniform float quruqlik = 0.5;
float quruq_ulush(float ar, float bg) { return smoothstep(-0.18, 0.18, ar * 0.6 + bg * 0.4 - 1.0 + quruqlik); }
vec3 yer_ortacha(vec2 p) { // uch nuqtali shader uchun: mayda naqshsiz o'rtacha rang
	vec3 a = textureLod(sh, p * 0.008, 0.0).rgb, b = textureLod(sh, p * 0.043, 0.0).rgb;
	return mix(textureLod(maysa, p * 0.071, 5.0).rgb, textureLod(quruq, p * 0.057, 5.0).rgb, quruq_ulush(a.r, b.g)) * tus * (0.72 + 0.56 * b.r);
}
