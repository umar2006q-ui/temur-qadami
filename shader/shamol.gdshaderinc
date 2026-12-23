// Shamol: katta va kichik esishlar yer ustidan to'lqin bo'lib o'tadi. shamol 0..1 (kod/yer.gd o'zgartiradi)
uniform sampler2D shsh : repeat_enable, filter_linear_mipmap;
uniform float shamol = 0.4;
const vec2 SHY = vec2(0.82, 0.57); // yo'nalishi
float esish(vec2 p) { // 0..1: shu joydagi kuchi
	float a = textureLod(shsh, (p - SHY * TIME * 9.0) * 0.0062, 0.0).r, b = textureLod(shsh, (p - SHY * TIME * 5.5) * 0.024, 0.0).g;
	return clamp((a * 0.7 + b * 0.3 - 0.36) * 2.6, 0.0, 1.0) * (0.25 + 0.75 * shamol) + 0.12 * shamol;
}
