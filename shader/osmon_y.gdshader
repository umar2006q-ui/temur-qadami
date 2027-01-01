shader_type sky;
uniform sampler2D rasm : filter_linear, repeat_enable; // bulutli kun, 3.0 ga bo'lib sRGB da saqlangan
uniform float siq = 0.0;
void sky() {
	vec3 c = pow(texture(rasm, vec2(atan(EYEDIR.x, -EYEDIR.z) / TAU + 0.5, acos(clamp(EYEDIR.y, -1.0, 1.0)) / PI)).rgb, vec3(2.2)) * vec3(1.45, 1.55, 1.68);
	COLOR = AT_CUBEMAP_PASS ? c : mix(c, min(c, 0.45) + 0.55 * (1.0 - 1.0 / (1.0 + max(c - 0.45, 0.0) * 1.1)), siq);
}
