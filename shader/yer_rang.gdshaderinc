// Yer, tog' va o't bir xil rang oladi: shunda o't ildizi yerga qo'shilib ketadi
uniform sampler2D sh : repeat_enable, filter_linear_mipmap;
#ifndef QATLAM
#ifdef YENGIL
uniform sampler2D maysa : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D quruq : source_color, repeat_enable, filter_linear_mipmap;
#else
uniform sampler2D maysa : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D quruq : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
#endif
#endif
uniform vec3 tus = vec3(1.0);
uniform float quruqlik = 0.5;
// ikki o'lcham va burchakdagi shovqin qo'shiladi: tepadan qaraganda takror katak ko'rinmaydi
vec3 dog(vec2 p, float l) { return clamp((textureLod(sh, p * 0.043, l).rgb + textureLod(sh, vec2(p.x * 0.0193 - p.y * 0.0151, p.x * 0.0151 + p.y * 0.0193), l).rgb - 1.0) * 0.75 + 0.5, 0.0, 1.0); }
vec3 tabiiy(vec3 c) { return mix(vec3(dot(c, vec3(0.3, 0.55, 0.15))), c, 0.80) * vec3(1.0, 0.975, 0.95); } // maysa neon yashil emas, zaytunrang
float quruq_ulush(float ar, float bg) { return smoothstep(-0.18, 0.18, ar * 0.6 + bg * 0.4 - 1.0 + quruqlik); }
#ifndef QATLAM
vec3 yer_ortacha(vec2 p) { // uch nuqtali shader uchun: mayda naqshsiz o'rtacha rang
	vec3 a = textureLod(sh, p * 0.008, 0.0).rgb, b = dog(p, 0.0);
	return tabiiy(mix(textureLod(maysa, p * 0.071, 5.0).rgb, textureLod(quruq, p * 0.057, 5.0).rgb, quruq_ulush(a.r, b.g)) * tus * (0.72 + 0.56 * b.r));
}
#endif
