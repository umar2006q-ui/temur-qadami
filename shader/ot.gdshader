shader_type spatial;
render_mode cull_disabled;
uniform vec3 rang1 : source_color = vec3(0.2, 0.2, 0.1);
uniform vec3 rang2 : source_color = vec3(0.5, 0.46, 0.25);
varying float h;
void vertex() {
	h = UV.y;
	vec3 w = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	VERTEX.x += h * h * 0.2 * sin(TIME * 2.2 + w.x * 0.35 + w.z * 0.2);
	NORMAL = vec3(0.0, 1.0, 0.0);
}
void fragment() { ALBEDO = mix(rang1, rang2, h) * COLOR.rgb; ROUGHNESS = 0.9; SPECULAR = 0.05; NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.15, 0.0)).xyz); }
