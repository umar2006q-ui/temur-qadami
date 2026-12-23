shader_type spatial;
render_mode cull_disabled;
#include "bulut.gdshaderinc"
uniform sampler2D rasm : source_color, filter_linear_mipmap, repeat_disable;
varying float soya;
varying vec3 tus;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	float t = sin(TIME * 1.3 + o.x * 0.12 + o.z * 0.09) + 0.4 * sin(TIME * 3.7 + VERTEX.x * 9.0 + o.x);
	VERTEX.xz += VERTEX.y * VERTEX.y * t * 0.014;
	soya = COLOR.r * bulut(o.xz);
	float x = fract(o.x * 0.137 + o.z * 0.271);
	tus = mix(vec3(0.56, 0.60, 0.42), vec3(0.80, 0.70, 0.42), x * x) * (0.85 + 0.3 * fract(x * 7.0));
}
void fragment() {
	float yq = length(VERTEX); // kameraga yaqin shox-barg ko'rinishni to'smaydi
	if (yq < 7.5 && fract(52.98 * fract(dot(floor(FRAGCOORD.xy), vec2(0.0671, 0.00584)))) > (yq - 4.5) / 3.0) discard;
	vec4 t = texture(rasm, UV);
	t.rgb = mix(vec3(dot(t.rgb, vec3(0.3, 0.6, 0.1))), t.rgb, 0.72); // tiniq yashil emas, tabiiy zaytunrang
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = 0.42;
	ALBEDO = t.rgb * tus * soya;
	ROUGHNESS = 0.9;
	SPECULAR = 0.1;
	if (!FRONT_FACING) NORMAL = -NORMAL;
	NORMAL = normalize(mix(NORMAL, (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz, 0.3));
	BACKLIGHT = t.rgb * tus * soya * vec3(0.55, 0.50, 0.22);
}
